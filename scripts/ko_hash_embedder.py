"""Bit-exact cross-language 768-dimensional Korean-aware hash embedder.

This module intentionally uses only Python standard library primitives so
the offline DB builder and Dart's `KoHashEmbedder` produce identical Float32
vectors without requiring external ML runtimes when seeding `ko-hash-768-v1`.
"""

from __future__ import annotations

import math
import re
import struct
from typing import Iterable, List, Tuple

MODEL_ID = "ko-hash-768-v1"
EMBEDDING_DIM = 768

_PUNCT_CHARS = ".,!?;:\"'()[]{}《》「」<>·…~-"

_SUFFIXES: Tuple[str, ...] = (
    "에서",
    "으로",
    "에게",
    "부터",
    "까지",
    "처럼",
    "보다",
    "하고",
    "에는",
    "에도",
    "은",
    "는",
    "이",
    "가",
    "을",
    "를",
    "에",
    "의",
    "도",
    "로",
    "만",
    "과",
    "와",
)

CONCEPT_CLUSTERS: Tuple[Tuple[str, Tuple[str, ...]], ...] = (
    (
        "affliction",
        ("번뇌", "고민", "걱정", "불안", "혼란", "복잡", "어지럽", "막막", "초조", "두렵", "두려움", "스트레스", "답답"),
    ),
    (
        "peace",
        ("평온", "고요", "차분", "안정", "평화", "잔잔", "편안", "숨", "호흡", "산책", "차 한 잔", "맑은"),
    ),
    (
        "solitude",
        ("고독", "외로", "혼자", "쓸쓸", "침묵", "홀로", "조용히", "밤길", "고립", "적막"),
    ),
    (
        "gratitude",
        ("감사", "고마", "다행", "기쁨", "기쁘", "따뜻", "은혜", "행복", "소중", "축복", "배려", "선물"),
    ),
    (
        "impermanence",
        ("무상", "변화", "흘러", "지나가", "계절", "덧없", "이별", "끝", "사라", "영원", "늙", "떠나", "무너"),
    ),
    (
        "attachment",
        ("집착", "욕심", "미련", "후회", "놓지 못", "매달", "소유", "잃을까", "아깝", "구속", "집념"),
    ),
    (
        "resolve",
        ("다짐", "시작", "노력", "수행", "결심", "꾸준", "정진", "실천", "습관", "내일", "다시", "단단", "흔들리지"),
    ),
    (
        "fatigue",
        ("피로", "지쳤", "지친", "지침", "힘들", "힘듦", "무기력", "번아웃", "야근", "고단", "잠", "쉬고 싶", "버겁", "방전"),
    ),
    (
        "anger",
        ("분노", "화가", "화나", "짜증", "억울", "미움", "원망", "다툼", "싸우", "비난", "모욕", "상처"),
    ),
    (
        "comparison",
        ("비교", "질투", "부럽", "부러움", "뒤처", "열등", "남들", "인정받", "평판", "자존감", "초라"),
    ),
    (
        "mindfulness",
        ("마음챙김", "알아차림", "지금 이 순간", "현재", "깨어", "관찰", "바라보", "생각"),
    ),
    (
        "compassion",
        ("자비", "용서", "자애", "이해", "품어", "다정", "보듬", "위로", "연민"),
    ),
    (
        "speech",
        ("말실수", "말 한마디", "험담", "진실", "침묵", "경청", "대화"),
    ),
    (
        "work_duty",
        ("일터", "회사", "업무", "책임", "성과", "실패", "실수", "마감"),
    ),
    (
        "grief_loss",
        ("슬픔", "슬프", "눈물", "상실", "아픔", "고통", "괴로", "비통"),
    ),
    (
        "freedom",
        ("자유", "해탈", "비움", "내려놓", "가벼", "무소유", "여유", "집착 없"),
    ),
)

_WHITESPACE_RE = re.compile(r"\s+")


def normalize_text(text: str) -> str:
    """Normalize whitespace and lowercase without decomposing Hangul."""
    return _WHITESPACE_RE.sub(" ", text.strip().lower())


def extract_features(text: str) -> List[Tuple[str, float]]:
    """Extract weighted word, stem, character n-gram, and semantic cluster features."""
    cleaned = normalize_text(text)
    if not cleaned:
        return []

    features: List[Tuple[str, float]] = []

    for raw_token in cleaned.split(" "):
        token = raw_token.strip(_PUNCT_CHARS)
        if not token:
            continue
        features.append((f"w:{token}", 2.0))
        for sfx in _SUFFIXES:
            if len(token) - len(sfx) >= 2 and token.endswith(sfx):
                features.append((f"s:{token[:-len(sfx)]}", 2.2))
                break

    padded = f" {cleaned} "
    padded_len = len(padded)
    for i in range(padded_len - 1):
        features.append((f"c2:{padded[i:i + 2]}", 0.8))
    for i in range(padded_len - 2):
        features.append((f"c3:{padded[i:i + 3]}", 1.1))

    for cluster_id, keywords in CONCEPT_CLUSTERS:
        matches = 0
        for kw in keywords:
            if kw in cleaned:
                matches += 1
        if matches > 0:
            weight = 4.5 + min(matches - 1, 2) * 1.5
            features.append((f"__concept_{cluster_id}__", weight))

    return features


def fnv1a_32(data: bytes) -> int:
    """Compute unsigned 32-bit FNV-1a hash."""
    h = 0x811C9DC5
    for b in data:
        h = ((h ^ b) * 0x01000193) & 0xFFFFFFFF
    return h


def embed_to_bytes(text: str) -> bytes:
    """Embed text and pack as little-endian IEEE-754 Float32 bytes (3072 bytes)."""
    vec = [0.0] * EMBEDDING_DIM
    for feat, weight in extract_features(text):
        h = fnv1a_32(feat.encode("utf-8"))
        idx1 = h % EMBEDDING_DIM
        sign1 = 1.0 if ((h >> 31) & 1) == 0 else -1.0
        vec[idx1] += sign1 * weight

        h2 = (((h ^ 0x9E3779B9) & 0xFFFFFFFF) * 0x85EBCA6B) & 0xFFFFFFFF
        idx2 = h2 % EMBEDDING_DIM
        sign2 = 1.0 if ((h2 >> 31) & 1) == 0 else -1.0
        vec[idx2] += sign2 * (0.5 * weight)

    norm_sq = sum(x * x for x in vec)
    norm = math.sqrt(norm_sq)
    if norm > 1e-12:
        inv_norm = 1.0 / norm
        vec = [x * inv_norm for x in vec]

    return struct.pack(f"<{EMBEDDING_DIM}f", *vec)


def embed_to_float32_tuple(text: str) -> Tuple[float, ...]:
    """Return Float32-rounded values matching the packed SQLite BLOB representation."""
    blob = embed_to_bytes(text)
    return struct.unpack(f"<{EMBEDDING_DIM}f", blob)


def unpack_float32_blob(blob: bytes) -> Tuple[float, ...]:
    """Unpack IEEE-754 little-endian Float32 vector blob."""
    count = len(blob) // 4
    return struct.unpack(f"<{count}f", blob)


def cosine_similarity(a: Iterable[float], b: Iterable[float]) -> float:
    """Compute cosine similarity between two equal-length vectors."""
    dot = 0.0
    norm_a = 0.0
    norm_b = 0.0
    for x, y in zip(a, b):
        dot += x * y
        norm_a += x * x
        norm_b += y * y
    denom = math.sqrt(norm_a) * math.sqrt(norm_b)
    if denom <= 1e-12:
        return 0.0
    return dot / denom


def format_scripture_document(item: dict) -> str:
    """Format a scripture record into its semantic retrieval document string."""
    themes = ", ".join(item.get("themes", []))
    situations = ", ".join(item.get("situations", []))
    return (
        f"{item['source']} {item['chapter']}\n"
        f"{item['text_ko']}\n"
        f"주제: {themes}\n"
        f"상황: {situations}\n"
        f"뜻: {item['reflection_hint']}"
    )
