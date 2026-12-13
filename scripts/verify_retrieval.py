"""Offline retrieval quality evaluation across 20 realistic Korean sample diaries.

Verifies:
1. Top-3 thematic hit rate >= 85% across 20 diverse Korean diary scenarios.
2. 14-day duplicate penalty (-0.15) promotes a distinct relevant verse when
   similar consecutive-day diaries are evaluated.
"""

from __future__ import annotations

import argparse
import json
import sqlite3
import sys
from pathlib import Path
from typing import Dict, List, Set, Tuple

from ko_hash_embedder import (
    cosine_similarity,
    embed_to_float32_tuple,
    unpack_float32_blob,
)

SAMPLE_DIARIES: List[Dict[str, object]] = [
    {
        "title": "야근 후 극심한 피로와 무기력",
        "mood_tags": ["피로", "번뇌"],
        "diary": "며칠째 이어진 야근으로 몸도 마음도 완전히 방전되었다. 밤이 유난히 길고 버겁게 느껴진다.",
        "expected_themes": {"피로", "고독", "번뇌"},
    },
    {
        "title": "타인의 성취와 비교하며 초라함",
        "mood_tags": ["번뇌", "집착"],
        "diary": "남들은 앞서가는 것 같은데 나만 뒤처지는 기분이다. SNS를 볼수록 자존감이 낮아지고 비교하게 된다.",
        "expected_themes": {"비교", "평온", "번뇌"},
    },
    {
        "title": "대화 중 욱한 분노와 후회",
        "mood_tags": ["번뇌"],
        "diary": "사소한 말 한마디에 화가 치밀어 올라 날 선 말을 내뱉고 말았다. 다투고 나니 원망과 후회가 남는다.",
        "expected_themes": {"분노", "말", "자비"},
    },
    {
        "title": "늦은 밤 홀로 남은 고독감",
        "mood_tags": ["고독"],
        "diary": "불 꺼진 방에 혼자 앉아 있으니 문득 아무도 내 마음을 모른다는 쓸쓸함이 밀려온다.",
        "expected_themes": {"고독", "자유", "평온"},
    },
    {
        "title": "고요한 아침 산책과 차 한 잔",
        "mood_tags": ["평온", "감사"],
        "diary": "아침 공기를 마시며 천천히 산책하고 따뜻한 차를 마셨다. 숨을 고르니 마음이 잔잔한 호수 같다.",
        "expected_themes": {"평온", "감사", "고요"},
    },
    {
        "title": "작은 배려에 느낀 따뜻한 감사",
        "mood_tags": ["감사"],
        "diary": "동료가 건넨 따뜻한 말과 작은 선물 덕분에 하루 종일 마음이 포근했다. 소소한 일상에 고마움이 크다.",
        "expected_themes": {"감사", "자비", "평온"},
    },
    {
        "title": "정든 공간과의 이별과 무상감",
        "mood_tags": ["무상", "고독"],
        "diary": "오래 일하던 팀이 해체되고 계절도 바뀌어 간다. 영원할 것 같던 인연이 변하는 모습에 마음이 허전하다.",
        "expected_themes": {"무상", "슬픔", "변화"},
    },
    {
        "title": "지나간 선택에 대한 미련과 집착",
        "mood_tags": ["집착", "번뇌"],
        "diary": "이미 지나간 일인데도 자꾸 그때 다른 선택을 했더라면 어땠을까 미련이 남아 놓지 못하고 있다.",
        "expected_themes": {"집착", "자유", "마음챙김"},
    },
    {
        "title": "새로운 습관과 꾸준함의 다짐",
        "mood_tags": ["다짐"],
        "diary": "오늘부터는 흔들리지 않고 매일 조금씩 나를 가꾸는 공부를 꾸준히 실천해 보려 한다.",
        "expected_themes": {"다짐", "수행", "시작"},
    },
    {
        "title": "미래에 대한 막연한 불안과 초조",
        "mood_tags": ["번뇌"],
        "diary": "아직 일어나지도 않은 일들 때문에 밤새 걱정이 꼬리를 문다. 두려움과 초조함이 가슴을 조인다.",
        "expected_themes": {"불안", "번뇌", "마음챙김"},
    },
    {
        "title": "직장 내 비난과 평가 앞의 흔들림",
        "mood_tags": ["피로", "번뇌"],
        "diary": "회사에서 실수 하나로 크게 비난을 들었다. 남들의 시선과 평판에 휘둘리지 않고 중심을 잡고 싶다.",
        "expected_themes": {"일터", "비교", "안정", "평온"},
    },
    {
        "title": "화해하고 용서하고 싶은 마음",
        "mood_tags": ["다짐", "평온"],
        "diary": "오래 미워하던 사람에 대한 원망을 이제는 내려놓고 싶다. 자비와 부드러운 마음으로 용서하고 싶다.",
        "expected_themes": {"분노", "자비", "용서"},
    },
    {
        "title": "상실의 슬픔과 눈물",
        "mood_tags": ["무상", "고독"],
        "diary": "소중한 것을 잃은 상실감에 오늘도 눈물이 났다. 이 아픔과 슬픔이 언제쯤 가라앉을지 막막하다.",
        "expected_themes": {"슬픔", "무상", "위로"},
    },
    {
        "title": "게으름을 이기고 다시 시작하는 마음",
        "mood_tags": ["다짐", "집착"],
        "diary": "며칠 나태하게 보낸 지난날을 후회하기보다, 두터운 구름을 벗어난 달처럼 오늘 다시 새롭게 시작한다.",
        "expected_themes": {"다짐", "시작", "희망"},
    },
    {
        "title": "복잡한 관계에서 한 걸음 물러남",
        "mood_tags": ["고독", "평온"],
        "diary": "모임에서 사람들의 말에 휩쓸리기보다 혼자 조용히 침묵을 지키며 내 길을 걸어가고 싶다.",
        "expected_themes": {"고독", "자유", "일터"},
    },
    {
        "title": "완벽주의 압박에서 벗어나기",
        "mood_tags": ["피로", "집착"],
        "diary": "모든 일을 완벽하게 해내야 한다는 압박감에 숨이 막힌다. 이제는 마음을 비우고 가벼워지고 싶다.",
        "expected_themes": {"자유", "피로", "집착"},
    },
    {
        "title": "평범한 계절의 선물 같은 하루",
        "mood_tags": ["감사", "평온"],
        "diary": "창밖의 가을 바람과 하늘빛이 유난히 맑다. 쓸데없는 걱정 없이 그저 오늘 계절을 느끼는 것만으로 행복하다.",
        "expected_themes": {"감사", "평온", "무상"},
    },
    {
        "title": "말수를 줄이고 경청한 하루",
        "mood_tags": ["평온", "다짐"],
        "diary": "오늘은 험담이나 빈 말을 줄이고 진실한 태도로 상대의 이야기를 고요히 경청하려 노력했다.",
        "expected_themes": {"말", "평온", "마음챙김"},
    },
    {
        "title": "건강과 일상의 소중함 재발견",
        "mood_tags": ["감사", "피로"],
        "diary": "잠시 아팠다가 회복하고 나니 그저 무탈히 숨 쉬고 걸을 수 있는 일상이 얼마나 값진 재산인지 깨닫는다.",
        "expected_themes": {"감사", "평온", "안정"},
    },
    {
        "title": "호불호를 내려놓고 있는 그대로 보기",
        "mood_tags": ["집착", "번뇌"],
        "diary": "이것저것 좋고 싫음을 따지며 재느라 머리가 복잡하다. 시비 분별을 멈추고 단순하게 바라보고 싶다.",
        "expected_themes": {"분노", "집착", "비교", "평온"},
    },
]


def load_seed_db(db_path: Path) -> Tuple[Dict[str, str], List[dict]]:
    conn = sqlite3.connect(str(db_path))
    try:
        cur = conn.cursor()
        meta = dict(cur.execute("SELECT key, value FROM seed_metadata").fetchall())
        rows = cur.execute(
            "SELECT id, source, chapter, text_ko, themes_json, embedding FROM scriptures"
        ).fetchall()
    finally:
        conn.close()

    scriptures = []
    for sid, source, chapter, text_ko, themes_json, emb_blob in rows:
        scriptures.append(
            {
                "id": sid,
                "source": source,
                "chapter": chapter,
                "text_ko": text_ko,
                "themes": set(json.loads(themes_json)),
                "embedding": unpack_float32_blob(emb_blob),
            }
        )
    return meta, scriptures


def rank_candidates(
    query_text: str,
    scriptures: List[dict],
    recent_ids: Set[str] | None = None,
    penalty: float = 0.15,
) -> List[Tuple[dict, float, float]]:
    q_vec = embed_to_float32_tuple(query_text)
    recent_ids = recent_ids or set()
    scored = []
    for s in scriptures:
        raw = cosine_similarity(q_vec, s["embedding"])
        adj = raw - (penalty if s["id"] in recent_ids else 0.0)
        scored.append((s, adj, raw))
    scored.sort(key=lambda x: x[1], reverse=True)
    return scored


def evaluate(db_path: Path, min_hit_rate: float = 0.85) -> int:
    if not db_path.exists():
        print(f"ERROR: Seed database not found at {db_path}", file=sys.stderr)
        return 1

    meta, scriptures = load_seed_db(db_path)
    print(f"Loaded seed DB: verses={len(scriptures)}, metadata={meta}")

    top1_hits = 0
    top3_hits = 0

    for idx, case in enumerate(SAMPLE_DIARIES, start=1):
        moods = " ".join(case["mood_tags"])  # type: ignore[arg-type]
        query = f"{moods} {case['diary']}"
        ranked = rank_candidates(query, scriptures)
        top3 = ranked[:3]
        expected: Set[str] = case["expected_themes"]  # type: ignore[assignment]

        hit1 = bool(top3[0][0]["themes"] & expected)
        hit3 = any(bool(item[0]["themes"] & expected) for item in top3)
        if hit1:
            top1_hits += 1
        if hit3:
            top3_hits += 1

        status = "PASS" if hit3 else "MISS"
        top_summary = ", ".join(
            f"{item[0]['id']}({item[0]['source']}:{item[1]:.3f})" for item in top3
        )
        print(f"[{idx:02d}] {status} | {case['title']} -> {top_summary}")

    total = len(SAMPLE_DIARIES)
    hit_rate = top3_hits / total
    print(
        f"\nSummary: Top-1 thematic hit = {top1_hits}/{total} ({top1_hits / total:.1%}), "
        f"Top-3 thematic hit = {top3_hits}/{total} ({hit_rate:.1%})"
    )

    # Verify 14-day duplicate penalty behavior
    sample = SAMPLE_DIARIES[0]
    q = f"{' '.join(sample['mood_tags'])} {sample['diary']}"  # type: ignore[arg-type]
    day1_top = rank_candidates(q, scriptures)[0][0]["id"]
    day2_top = rank_candidates(q, scriptures, recent_ids={day1_top}, penalty=0.15)[0][0]["id"]
    print(f"Duplicate-penalty test: day1={day1_top} -> day2(with -0.15 penalty)={day2_top}")
    if day1_top == day2_top:
        print("ERROR: 14-day duplicate penalty failed to promote a distinct scripture.", file=sys.stderr)
        return 1

    if hit_rate < min_hit_rate:
        print(
            f"ERROR: Top-3 hit rate {hit_rate:.1%} is below minimum threshold {min_hit_rate:.1%}.",
            file=sys.stderr,
        )
        return 1

    return 0


def main() -> None:
    parser = argparse.ArgumentParser(description="Evaluate OMSEO scripture retrieval quality.")
    parser.add_argument("--db", type=Path, default=Path("assets/db/scriptures_seed.db"))
    parser.add_argument("--min-hit-rate", type=float, default=0.85)
    args = parser.parse_args()
    sys.exit(evaluate(args.db, args.min_hit_rate))


if __name__ == "__main__":
    main()
