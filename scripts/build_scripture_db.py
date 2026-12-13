"""Build the pre-embedded SQLite scripture seed database (`assets/db/scriptures_seed.db`).

Supports three embedding backends:
1. `ko-hash` (default): Zero-dependency, bit-exact match with Dart `KoHashEmbedder` (`ko-hash-768-v1`).
2. `litert`: Runs a local `.tflite` model + `sentencepiece.model` (e.g., EmbeddingGemma-300M).
3. `sentence-transformers`: Runs a HuggingFace SentenceTransformer model (e.g., `litert-community/embeddinggemma-300m`).
"""

from __future__ import annotations

import argparse
import json
import math
import os
import sqlite3
import struct
from pathlib import Path
from typing import Callable, List

from ko_hash_embedder import (
    EMBEDDING_DIM,
    MODEL_ID as KO_HASH_MODEL_ID,
    embed_to_bytes,
    format_scripture_document,
)

DEFAULT_INPUT = Path("scripts/data/scriptures.json")
DEFAULT_OUTPUT = Path("assets/db/scriptures_seed.db")


def _l2_pack_float32(values: List[float]) -> bytes:
    norm = math.sqrt(sum(v * v for v in values))
    if norm > 1e-12:
        values = [v / norm for v in values]
    return struct.pack(f"<{len(values)}f", *values)


def _create_litert_embedder(model_path: str, tokenizer_path: str) -> tuple[str, int, Callable[[str], bytes]]:
    try:
        import numpy as np  # type: ignore
        import sentencepiece as spm  # type: ignore
        try:
            from ai_edge_litert.interpreter import Interpreter  # type: ignore
        except ImportError:
            from tflite_runtime.interpreter import Interpreter  # type: ignore
    except ImportError as exc:  # pragma: no cover
        raise RuntimeError(
            "litert backend requires ai-edge-litert (or tflite-runtime), sentencepiece, and numpy."
        ) from exc

    sp = spm.SentencePieceProcessor(model_file=tokenizer_path)
    interpreter = Interpreter(model_path=model_path)
    interpreter.allocate_tensors()
    input_details = interpreter.get_input_details()
    output_details = interpreter.get_output_details()
    seq_len = int(input_details[0]["shape"][1])
    out_dim = int(output_details[0]["shape"][-1])
    pad_id = sp.pad_id() if sp.pad_id() >= 0 else 0
    bos_id = sp.bos_id() if sp.bos_id() >= 0 else None
    eos_id = sp.eos_id() if sp.eos_id() >= 0 else None

    def encode(text: str) -> bytes:
        ids = sp.encode(f"title: none | text: {text}", out_type=int)
        if bos_id is not None:
            ids = [bos_id] + ids
        if eos_id is not None:
            ids = ids + [eos_id]
        ids = ids[:seq_len]
        mask = [1] * len(ids) + [0] * (seq_len - len(ids))
        ids = ids + [pad_id] * (seq_len - len(ids))

        arr_ids = np.array([ids], dtype=input_details[0]["dtype"])
        interpreter.set_tensor(input_details[0]["index"], arr_ids)
        if len(input_details) > 1:
            arr_mask = np.array([mask], dtype=input_details[1]["dtype"])
            interpreter.set_tensor(input_details[1]["index"], arr_mask)
        interpreter.invoke()
        out = interpreter.get_tensor(output_details[0]["index"])
        if out.ndim == 3:
            vec = out[0].mean(axis=0).tolist()
        else:
            vec = out[0].tolist()
        return _l2_pack_float32([float(v) for v in vec])

    model_id = Path(model_path).stem
    return model_id, out_dim, encode


def _create_st_embedder(hf_model: str) -> tuple[str, int, Callable[[str], bytes]]:
    try:
        from sentence_transformers import SentenceTransformer  # type: ignore
    except ImportError as exc:  # pragma: no cover
        raise RuntimeError(
            "sentence-transformers backend requires `pip install sentence-transformers`."
        ) from exc

    model = SentenceTransformer(hf_model)
    dim = int(model.get_sentence_embedding_dimension())

    def encode(text: str) -> bytes:
        vec = model.encode(text, normalize_embeddings=True)
        return struct.pack(f"<{len(vec)}f", *[float(v) for v in vec])

    return hf_model, dim, encode


def build_database(
    input_path: Path,
    output_path: Path,
    backend: str,
    model_path: str | None = None,
    tokenizer_path: str | None = None,
    hf_model: str = "litert-community/embeddinggemma-300m",
) -> None:
    if not input_path.exists():
        raise FileNotFoundError(f"Scripture corpus JSON not found: {input_path}")

    with input_path.open("r", encoding="utf-8") as f:
        scriptures = json.load(f)

    if not isinstance(scriptures, list) or not scriptures:
        raise ValueError("Scripture corpus JSON must be a non-empty JSON array.")

    if backend == "ko-hash":
        model_id = KO_HASH_MODEL_ID
        embedding_dim = EMBEDDING_DIM
        encode_fn = embed_to_bytes
    elif backend == "litert":
        if not model_path or not tokenizer_path:
            raise ValueError("--model-path and --tokenizer-path are required for litert backend.")
        model_id, embedding_dim, encode_fn = _create_litert_embedder(model_path, tokenizer_path)
    elif backend == "sentence-transformers":
        model_id, embedding_dim, encode_fn = _create_st_embedder(hf_model)
    else:
        raise ValueError(f"Unsupported backend: {backend}")

    output_path.parent.mkdir(parents=True, exist_ok=True)
    tmp_path = output_path.with_suffix(".db.tmp")
    if tmp_path.exists():
        tmp_path.unlink()

    conn = sqlite3.connect(str(tmp_path))
    try:
        cur = conn.cursor()
        cur.execute(
            """
            CREATE TABLE seed_metadata (
              key TEXT PRIMARY KEY,
              value TEXT NOT NULL
            )
            """
        )
        cur.execute(
            """
            CREATE TABLE scriptures (
              id TEXT PRIMARY KEY,
              source TEXT NOT NULL,
              chapter TEXT NOT NULL,
              verse_number TEXT,
              text_ko TEXT NOT NULL,
              text_original TEXT,
              themes_json TEXT NOT NULL,
              reflection_hint TEXT NOT NULL,
              static_commentary TEXT NOT NULL,
              embedding BLOB NOT NULL
            )
            """
        )

        rows = []
        seen_ids = set()
        for item in scriptures:
            sid = item["id"]
            if sid in seen_ids:
                raise ValueError(f"Duplicate scripture id: {sid}")
            seen_ids.add(sid)

            doc = format_scripture_document(item)
            emb_blob = encode_fn(doc)
            expected_bytes = embedding_dim * 4
            if len(emb_blob) != expected_bytes:
                raise ValueError(
                    f"Unexpected embedding byte size for {sid}: {len(emb_blob)} != {expected_bytes}"
                )

            rows.append(
                (
                    sid,
                    item["source"],
                    item["chapter"],
                    item.get("verse_number"),
                    item["text_ko"],
                    item.get("text_original"),
                    json.dumps(item.get("themes", []), ensure_ascii=False),
                    item["reflection_hint"],
                    item["static_commentary"],
                    sqlite3.Binary(emb_blob),
                )
            )

        cur.executemany(
            """
            INSERT INTO scriptures (
              id, source, chapter, verse_number, text_ko, text_original,
              themes_json, reflection_hint, static_commentary, embedding
            ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
            """,
            rows,
        )

        metadata = [
            ("embedding_model_id", model_id),
            ("embedding_dim", str(embedding_dim)),
            ("verse_count", str(len(rows))),
            ("schema_version", "1"),
        ]
        cur.executemany("INSERT INTO seed_metadata (key, value) VALUES (?, ?)", metadata)
        conn.commit()
    finally:
        conn.close()

    os.replace(tmp_path, output_path)
    print(
        f"Built {output_path} ({len(scriptures)} verses, model={model_id}, dim={embedding_dim}, "
        f"size={output_path.stat().st_size} bytes)"
    )


def main() -> None:
    parser = argparse.ArgumentParser(description="Build OMSEO pre-embedded scripture seed SQLite DB.")
    parser.add_argument("--input", type=Path, default=DEFAULT_INPUT, help="Input scriptures JSON path")
    parser.add_argument("--output", type=Path, default=DEFAULT_OUTPUT, help="Output SQLite DB path")
    parser.add_argument(
        "--backend",
        choices=("ko-hash", "litert", "sentence-transformers"),
        default="ko-hash",
        help="Embedding backend to generate vector blobs",
    )
    parser.add_argument("--model-path", type=str, default=None, help="Path to .tflite model (litert backend)")
    parser.add_argument("--tokenizer-path", type=str, default=None, help="Path to sentencepiece.model (litert backend)")
    parser.add_argument(
        "--hf-model",
        type=str,
        default="litert-community/embeddinggemma-300m",
        help="HuggingFace model ID (sentence-transformers backend)",
    )
    args = parser.parse_args()

    build_database(
        input_path=args.input,
        output_path=args.output,
        backend=args.backend,
        model_path=args.model_path,
        tokenizer_path=args.tokenizer_path,
        hf_model=args.hf_model,
    )


if __name__ == "__main__":
    main()
