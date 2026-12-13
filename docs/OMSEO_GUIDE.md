# 옴서 (OMSEO · ॐ書) — 기획 및 개발 마스터 가이드

> **"강물의 모든 소리가 하나로 녹아들어 '옴(Om)'으로 울려 퍼지듯, 하루의 모든 번뇌와 감정을 기록하면 한 구절의 경전이 고요히 화답한다."**

---

## 1. 프로젝트 개요

### 1.1 서비스 정체성
* **서비스명**: **옴서 (OMSEO / ॐ書)**
  * **옴(ॐ)**: 만물의 근원적 울림이자 《싯다르타》에서 모든 삶과 강물의 소리가 도달하는 완성의 소리
  * **서(書)**: 나의 하루를 적는 일기이자, 지혜가 담긴 한 권의 경전
* **한 줄 정의**: 매일 하루를 기록하면, 기기 안에서 온전히 동작하는 AI가 오늘의 마음과 맞닿는 불교 경전 한 구절과 짧은 법담(회답)을 건네주는 **프라이버시 우선 온디바이스 경전 일기장**
* **핵심 플랫폼**: Flutter 기반 모바일 앱 (Android / iOS)
* **핵심 기술 목표**: 경전 벡터 저장소와 소형 LLM을 **100% 온디바이스(Google AI Edge LiteRT / LiteRT-LM)**로 서빙·추론하는 실전 경험 확보

### 1.2 핵심 가치 제안 (Value Proposition)
1. **완전한 사생활 보호 (Zero Cloud Privacy)**
   * 가장 사적인 기록인 일기가 외부 서버로 전송되지 않습니다.
   * 네트워크가 끊긴 산사, 비행기, 깊은 밤에도 동일하게 동작합니다.
2. **삶에 스며드는 경전 한마디**
   * 단순 명언 랜덤 뽑기가 아니라, 내가 쓴 일기의 맥락과 감정에 맞춰 경전 구절을 찾아주고 짧은 연결 회답을 건넵니다.
3. **압박 없는 고요한 수행**
   * 연속 출석(스트릭) 실패 페널티나 과한 알림 대신, 하루를 돌아볼 때마다 경전 구절이 조용히 쌓이는 서고(도감)와 염주 경험을 제공합니다.

---

## 2. 브랜드 톤앤매너 & UX 원칙

### 2.1 톤앤매너
* **종교적 정체성**: 불교와 구도적 색채를 뚜렷하게 유지합니다. (경전 출처 표기, 법구/서고/염주/회답 등의 어휘, 《싯다르타》의 강물과 뱃사공 정서)
* **말투(Voice)**: 훈계하거나 가르치려 들지 않는 **고요한 동반자·뱃사공의 시선**. 과한 이모지나 가벼운 감탄사를 배제하고, 담백하고 단정한 경어체를 사용합니다.
* **비주얼 방향**:
  * **라이트 모드**: 따뜻한 한지 미색(`#F6F3EC`), 먹색 텍스트(`#1F1E1C`), 은은한 황토·금박 포인트(`#9A7B4F`)
  * **다크 모드**: 깊은 사찰의 밤 먹색(`#141413`), 부드러운 회백색 텍스트(`#E8E3D9`), 잔잔한 연등빛 포인트(`#C8A96E`)
  * **타이포그래피**: 일기 본문은 가독성 높은 산세리프(Pretendard 등), **경전 구절은 명조/세리프 계열(Noto Serif KR, 바탕체 등)**로 시각적 위엄과 구분감을 줍니다.

### 2.2 핵심 UX 원칙 (온디바이스 제약을 감성으로 전환)
* **추론 대기 시간의 명상화**: 온디바이스 모델 추론에는 기기에 따라 2~8초가 걸립니다. 기계적인 로딩 스피너 대신 *"강물에 하루를 띄워 보내는 중..."*, *"오늘의 경전을 펼치는 중..."* 같은 느린 호흡 애니메이션을 배치해 기다림 자체를 명상 경험으로 만듭니다.
* **할루시네이션 원천 차단**: AI가 가짜 경전 문구를 지어내지 않도록, **경전 원문·출처는 반드시 검증된 로컬 DB에서 검색(RAG)해 직접 렌더링**합니다. 온디바이스 LLM은 오직 *"내 일기와 이 경전 구절을 잇는 2~3문장의 짧은 회답"*만 생성합니다.
* **기기 사양·용량 존중 (2가지 실행 모드)**:
  * **완전 모드 (임베딩 + 온디바이스 LLM)**: 경전 추천 + 맞춤형 짧은 회답 생성 (~1.0~1.8GB)
  * **경량 모드 (임베딩 전용)**: 경전 추천 + 사전 큐레이션된 정적 해설 표시 (~250~350MB) — 저장공간이 부족하거나 저사양 기기에서도 핵심 기능을 쾌적하게 사용 가능

---

## 3. 기능 명세 (PRD)

### 3.1 MVP 범위 (v0.1)

| 영역 | 기능 | 상세 내용 |
| :--- | :--- | :--- |
| **온보딩 & 모델 관리** | 초기 모델 다운로드 | 앱 설치 후 최초 1회 모델 다운로드 (Wi-Fi 권장 안내, 용량 명시, 진행률/중단/재개, 체크섬 검증). 완전 모드 / 경량 모드 선택 가능 |
| **일기 작성** | 오늘의 기록 | 날짜 표시, 마음 상태 태그 선택(선택 항목: `번뇌`, `평온`, `고독`, `감사`, `무상`, `집착`, `다짐`, `피로`), 자유 텍스트 일기 작성, 자동 임시 저장 |
| **경전 추천 & 회답** | 온디바이스 매칭 | 일기 저장 → 온디바이스 임베딩 검색으로 최적의 경전 1구절 선정 → (완전 모드 시) 온디바이스 LLM이 일기와 연결한 짧은 회답을 스트리밍 출력 |
| **경전 카드** | 결과 확인 및 저장 | 경전 구절(명조체), 경전 출처(예: 《법구경》 제1품 쌍요품), AI 회답(또는 정적 해설), 책갈피(간직하기) 토글 |
| **기록 보관함** | 지난 일기 열람 | 월별 달력 뷰 / 타임라인 리스트 뷰. 날짜별 일기와 그날 받은 경전 구절 함께 열람, 일기 수정/삭제 |
| **가벼운 게이미피케이션** | 경전 서고(도감) & 108 염주 | 한 번이라도 만난 경전 구절은 자동으로 '서고'에 해금됨(경전별 수집 현황 표시). 기록이 쌓일수록 108 염주 알이 하나씩 채워지는 은은한 시각화 (스트릭 페널티 없음) |
| **설정** | 모델 & 데이터 관리 | 실행 모드 전환(완전/경량), 모델 삭제/재다운로드, 테마 설정(한지/밤), 로컬 JSON 내보내기 |

### 3.2 Phase 2 확장 후보 (MVP 이후)
* **사경(필사) 모드**: 추천받은 경전 한 구절을 직접 따라 입력하며 마음을 가라앉히는 미니 기능
* **주간/월간 마음 회고**: 최근 일기들을 온디바이스 LLM으로 묶어 흐름을 돌아보는 회고 카드
* **앱 잠금**: Face ID / Touch ID / 생체인증 잠금
* **경전 카드 공유**: 사적인 일기 내용은 제외하고, 경전 구절과 깔끔한 배경만 이미지로 저장/공유

---

## 4. 유저 플로우 & 화면 구조

```mermaid
flowchart TD
    A["앱 최초 실행"] --> B{"온디바이스 모델 설치 여부"}
    B -- 미설치 --> C["온보딩: 철학 소개 & 모드 선택<br/>(완전 모드 / 경량 모드)"]
    C --> D["모델 다운로드 및 무결성 검증"]
    D --> E["홈: 오늘의 기록"]
    B -- 설치 완료 --> E

    E --> F["일기 작성 & 마음 태그 선택"]
    F --> G["저장 및 화답 요청"]
    G --> H["명상적 대기 화면<br/>(1단계: 임베딩 검색 → 2단계: LLM 회답)"]
    H --> I["경전 화답 카드<br/>(경전 원문 + 출처 + AI 회답)"]
    I --> J["자동 저장 & 서고 해금 / 염주 알 적립"]

    E --> K["보관함 (달력 / 타임라인)"]
    E --> L["경전 서고 (도감 / 책갈피 / 108 염주)"]
    E --> M["설정 (모델·용량 관리 / 테마)"]
```

### 하단 네비게이션 (3탭 심플 구조)
1. **기록 (오늘)**: 오늘의 일기 작성 또는 이미 작성했다면 오늘의 경전 화답 카드 표시
2. **보관함**: 달력/타임라인으로 과거 기록과 추천 구절 탐색
3. **서고**: 수집한 경전 도감, 책갈피한 구절, 108 염주 현황 + 우측 상단 설정 아이콘

---

## 5. 경전 데이터 전략 (Corpus & Schema)

### 5.1 저작권 및 데이터 구축 원칙 (필수 체크)
* 현대 출판사 번역본(법구경/금강경 단행본 등)의 무단 크롤링·복제는 저작권 침해 소지가 있습니다.
* **권장 구축 방식**:
  1. **퍼블릭 도메인 원문/고전 번역** (팔리어 원전, 한역 대장경 원문, 퍼블릭 도메인 영문 번역 예: Max Müller의 Dhammapada 등)을 기준으로 삼고,
  2. 서비스 톤에 맞게 **직접 현대 한국어로 다듬고 윤문**하여 고유한 큐레이션 데이터를 구축합니다.
* **MVP 초기 규모**: 양보다 질이 중요합니다.
  * 우선 **150~300구절**의 밀도 높은 코퍼스로 시작해 추천 품질을 검증한 뒤, 점진적으로 1,000구절 이상으로 확장합니다.
  * **1차 수록 경전**: 《법구경(담마파다)》 60%, 《숫타니파타》 25%, 《금강경》·《반야심경》·선어록 핵심 15%

### 5.2 경전 원본 JSON 스키마 (`data/scriptures.json`)
```json
{
  "id": "dhp_001",
  "source": "법구경",
  "chapter": "제1품 쌍요품",
  "verse_number": "1",
  "text_ko": "모든 일은 마음이 앞장서고 마음이 주인이 되어 이루어진다. 맑은 마음으로 말하고 행동하면, 그림자가 몸을 따르듯 즐거움이 그를 따른다.",
  "text_original": "Manopubbaṅgamā dhammā, manoseṭṭhā manomayā...",
  "themes": ["마음챙김", "평온", "태도", "시작"],
  "situations": ["하루를 다잡고 싶을 때", "마음이 흔들릴 때", "좋은 의도로 노력한 날"],
  "reflection_hint": "외부 상황보다 그것을 대하는 마음의 방향이 삶의 결을 결정한다는 가르침.",
  "static_commentary": "오늘의 크고 작은 일들 속에서 내 마음이 어디를 향했는지 가만히 돌아보아도 충분합니다. 맑은 마음 한 조각이 이미 조용한 울림을 만들고 있습니다."
}
```
* `themes` / `situations`: 임베딩 생성 시 `text_ko`와 함께 결합해 넣으면("구절 + 상황 맥락") 일상적인 일기 문장과 고전적인 경전 문체 사이의 **의미적 간극(Semantic Gap)**을 크게 줄일 수 있습니다.
* `reflection_hint`: 온디바이스 LLM 프롬프트에 함께 넘겨주어, 소형 모델이 경전의 뜻을 오역하지 않고 정확하게 해설하도록 돕는 닻(Anchor) 역할을 합니다.
* `static_commentary`: 경량 모드(LLM 미사용) 또는 LLM 추론 실패 시 안전하게 보여줄 폴백 해설입니다.

### 5.3 빌드 타임 사전 임베딩 파이프라인
경전 구절 벡터는 앱에서 계산하지 않고 **배포 전 로컬 Python 스크립트로 미리 생성**해 SQLite 시드 DB(`assets/db/scriptures_seed.db`)로 패키징합니다.
* **장점**: 앱 설치 용량 최소화 (500구절 × 768차원 Float32 기준 약 **1.5~3MB**), 런타임 연산 절약.
* **주의**: 사전 임베딩 스크립트에서 사용하는 모델과 앱 내 온디바이스 임베딩 모델은 **반드시 동일한 모델·버전·전처리(토크나이저)**를 사용해야 합니다.

---

## 6. 기술 아키텍처 & 온디바이스 AI 설계

### 6.1 기술 스택

| 계층 | 선택 기술 | 선정 이유 |
| :--- | :--- | :--- |
| **앱 프레임워크** | Flutter (Dart 3.x) | Android / iOS 단일 코드베이스, 커스텀 애니메이션·타이포 구현 용이 |
| **최소 지원 OS** | Android `minSdk 30+` (64-bit ARM), iOS `16.0+` | LiteRT-LM 네이티브 가속(OpenCL/Metal/NPU) 및 RAM 요구사항 고려 |
| **상태 관리 & 라우팅** | `flutter_riverpod`, `go_router` | 비동기 스트림(LLM 토큰 스트리밍) 및 AI 엔진 리소스 생명주기 관리에 적합 |
| **로컬 데이터베이스** | `drift` (SQLite) | 타입 안전한 SQL, 일기·수집 상태·경전 시드 DB 통합 관리 |
| **온디바이스 AI 런타임** | **Google AI Edge LiteRT / LiteRT-LM** | `.litertlm` / `.tflite` 기반 고성능 온디바이스 추론, GPU/NPU 하드웨어 가속 |
| **Flutter AI 바인딩** | `flutter_edge_ai` (또는 `flutter_litert` / `flutter_gemma` LiteRT-LM 엔진) | `dart:ffi` 기반 C API 직접 호출로 브릿지 오버헤드 최소화. 학습 목적에 따라 직접 FFI 바인딩 가능 |
| **벡터 유사도 검색** | Dart `Isolate` + Float32 코사인 유사도 | 경전 수백~수천 구절 규모에서는 별도 네이티브 벡터DB 없이도 **10ms 이내** 고속 검색 가능, 빌드 복잡도 최소화 |

### 6.2 추천 모델 조합 & 저장공간 예산

| 컴포넌트 | 추천 모델 예시 (LiteRT 호환) | 예상 용량 | 비고 |
| :--- | :--- | :--- | :--- |
| **경전 시드 DB** | SQLite (300~1,000구절 + Float32 벡터) | ~2 ~ 6 MB | 앱 에셋 번들 포함 가능 |
| **임베딩 모델** | EmbeddingGemma 계열 (INT8/INT4 양자화, 다국어 지원) | ~200 ~ 350 MB | 포스트-인스톨 다운로드 (경량/완전 공통) |
| **온디바이스 LLM** | Gemma 3 1B IT / Gemma 4 E2B IT (`.litertlm`, INT4 양자화) | ~600 MB ~ 1.5 GB | 포스트-인스톨 다운로드 (완전 모드 전용) |

> **모델 선정 검증 포인트 (Milestone 1에서 실측 필수)**: 한국어 일기 문맥 이해력과 자연스러운 한국어 경어체 생성 품질을 실기기에서 직접 비교해 최종 모델 아티팩트를 확정합니다.

### 6.3 온디바이스 RAG & 순차 추론 파이프라인

모바일 기기(특히 iOS Jetsam)에서 **임베딩 모델과 LLM을 동시에 RAM에 올려두면 OOM(강제 종료)** 위험이 매우 높습니다. 따라서 반드시 **순차 로드 → 추론 → 해제(Sequential Load-Infer-Dispose)** 파이프라인으로 설계합니다.

```mermaid
sequenceDiagram
    actor User as 사용자
    participant UI as Flutter UI
    participant Engine as AiOrchestrator
    participant Emb as LiteRT 임베딩 모델
    participant DB as SQLite (경전 DB)
    participant LLM as LiteRT-LM (소형 LLM)

    User->>UI: 일기 저장 및 화답 요청
    UI->>UI: 명상 대기 화면 전환 ("강물에 하루를 띄우는 중...")
    UI->>Engine: recommendAndReflect(diaryText, moodTags)

    Note over Engine,Emb: Phase 1. 경전 검색 (RAG)
    Engine->>Emb: 임베딩 모델 로드
    Emb-->>Engine: 일기 텍스트 벡터 (Float32List)
    Engine->>Emb: 임베딩 모델 즉시 언로드 (RAM 확보)
    Engine->>DB: 전체 경전 벡터 로드 & Isolate 코사인 유사도 계산
    DB-->>Engine: Top-5 후보 → 최근 14일 중복 패널티 적용 → Top-1 경전 확정

    Note over Engine,LLM: Phase 2. 맞춤형 회답 생성 (완전 모드 시)
    Engine->>UI: 확정된 경전 구절 우선 표시
    Engine->>LLM: LiteRT-LM 세션 로드
    Engine->>LLM: 프롬프트 전달 (일기 + 경전 + reflection_hint)
    loop 토큰 스트리밍
        LLM-->>UI: 회답 텍스트 실시간 출력
    end
    Engine->>DB: 일기 + 매칭 경전 + 회답 저장 & 서고 해금
    Note over Engine,LLM: 유휴 타임아웃(예: 60초) 또는 앱 백그라운드 시 LLM 언로드
```

### 6.4 모바일 온디바이스 서빙 필수 방어 전략
1. **생명주기 기반 메모리 해제 (`WidgetsBindingObserver`)**
   * 앱이 `AppLifecycleState.paused` / `inactive` 상태로 전환되면 즉시 LLM 세션과 KV 캐시를 해제해 OS의 강제 종료(iOS Jetsam / Android LMK)를 방지합니다.
2. **모델 다운로드 매니저**
   * 앱 스토어 바이너리에 모델을 포함하지 않고, 정적 스토리지(Hugging Face Hub / Cloudflare R2 등)에서 다운로드합니다.
   * 필수 구현 항목: **HTTP Range 이어받기**, **다운로드 전 남은 디스크 용량 검사(모델 크기의 최소 1.5배 여유 확인)**, **SHA-256 해시 무결성 검증**, **손상 파일 자동 정리**.
3. **기기 사양 자동 감지 & 안전한 폴백**
   * 저사양 기기(물리 RAM 4GB 이하 등)에서는 온보딩 시 자동으로 **경량 모드**를 기본 추천합니다.
   * LLM 추론이 타임아웃되거나 예외가 발생하면 에러 화면 대신 경전의 `static_commentary`를 자연스럽게 표시해 사용자 경험을 깨지 않습니다.
4. **추천 다양성 보정 (중복 방지)**
   * 비슷한 감정의 일기를 며칠 연속 쓰면 같은 경전 구절만 계속 나올 수 있습니다.
   * 최근 14일 이내 추천된 구절은 유사도 점수에 감점(예: `-0.15`)을 적용하고, Top-3 내에서 소폭의 온도 샘플링을 적용해 자연스러운 다양성을 유지합니다.

---

## 7. 온디바이스 소형 LLM 프롬프트 설계 가이드

1B~2B급 소형 모델은 지시사항이 길거나 조건이 많으면 출력이 무너지기 쉽습니다. **역할·입력·출력 형식을 극도로 간결하게 유지**하세요.

### 7.1 시스템 프롬프트 템플릿 (초안)
```text
당신은 불교 경전 일기장 '옴서'의 고요한 안내자입니다.
사용자의 일기와 오늘 선정된 경전 구절을 읽고, 두 내용을 자연스럽게 이어주는 짧은 회답을 작성하세요.

규칙:
- 한국어 경어체로 2~3문장(120자 내외)만 작성합니다.
- 훈계하거나 설교하지 말고, 담백하고 따뜻하게 공감합니다.
- 경전 문구를 그대로 반복하거나 새로운 경전 문구를 지어내지 마세요.
- 이모지, 마크다운 기호, 불릿을 사용하지 마세요.
```

### 7.2 유저 프롬프트 템플릿 (초안)
```text
[오늘의 마음] {moodTags}
[오늘의 일기] {diaryText (최대 500자 트렁케이션)}
[선정된 경전] ({source}) {scripture.text_ko}
[경전의 핵심 뜻] {scripture.reflection_hint}

위 일기에 건네는 짧은 회답:
```

### 7.3 권장 추론 파라미터
* `temperature`: `0.5 ~ 0.6` (너무 높으면 헛소리, 너무 낮으면 기계적 반복)
* `topK`: `40`, `topP`: `0.9`
* `maxTokens`: `160` (한국어 2~3문장 충분 + 추론 시간/발열 제어)

---

## 8. 로컬 데이터베이스 스키마 (Drift / SQLite)

```sql
-- 1. 경전 마스터 테이블 (시드 DB에서 초기 적재)
CREATE TABLE scriptures (
  id TEXT PRIMARY KEY,
  source TEXT NOT NULL,            -- 예: '법구경'
  chapter TEXT NOT NULL,           -- 예: '제1품 쌍요품'
  verse_number TEXT,
  text_ko TEXT NOT NULL,
  text_original TEXT,
  themes_json TEXT NOT NULL,       -- JSON 배열
  reflection_hint TEXT NOT NULL,
  static_commentary TEXT NOT NULL,
  embedding BLOB NOT NULL          -- Float32List 바이트 배열
);

-- 2. 일기 기록 테이블
CREATE TABLE diary_entries (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  entry_date TEXT NOT NULL UNIQUE, -- 'YYYY-MM-DD'
  content TEXT NOT NULL,
  mood_tags_json TEXT NOT NULL,    -- JSON 배열
  scripture_id TEXT NOT NULL REFERENCES scriptures(id),
  ai_reflection TEXT NOT NULL,     -- LLM 생성 회답 또는 정적 해설
  is_llm_generated INTEGER NOT NULL DEFAULT 0,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL
);

-- 3. 서고 수집 & 책갈피 상태 테이블
CREATE TABLE collected_scriptures (
  scripture_id TEXT PRIMARY KEY REFERENCES scriptures(id),
  first_met_at INTEGER NOT NULL,
  met_count INTEGER NOT NULL DEFAULT 1,
  is_bookmarked INTEGER NOT NULL DEFAULT 0
);
```

---

## 9. 권장 프로젝트 디렉토리 구조 (`omseo/`)

Feature-first 클린 아키텍처로 UI, 도메인, 온디바이스 AI 엔진을 명확히 분리합니다.

```text
omseo/
├── docs/
│   └── OMSEO_GUIDE.md              # 본 마스터 가이드
├── scripts/                        # 오프라인 데이터/모델 유틸리티 (Python)
│   ├── data/
│   │   └── scriptures.json         # 정제된 경전 원본 JSON
│   ├── build_scripture_db.py       # 경전 임베딩 추출 → scriptures_seed.db 생성
│   └── verify_retrieval.py         # 샘플 일기로 경전 추천 품질 오프라인 평가
├── assets/
│   ├── db/
│   │   └── scriptures_seed.db      # 사전 임베딩 완료된 경전 시드 DB
│   └── fonts/                      # 명조체(경전) + 산세리프(본문)
├── lib/
│   ├── main.dart
│   ├── app.dart                    # 테마, GoRouter, WidgetsBindingObserver
│   ├── core/
│   │   ├── theme/                  # 한지/밤 컬러 시스템 & 타이포그래피
│   │   ├── database/               # Drift DB 정의, 시드 복사 로직
│   │   └── utils/                  # 코사인 유사도(Isolate), SHA-256 검증
│   └── features/
│       ├── ai_engine/              # 온디바이스 AI 핵심 계층
│       │   ├── domain/             # EmbeddingService, LlmService 인터페이스
│       │   ├── data/               # LiteRT 임베딩 / LiteRT-LM 실제 구현체
│       │   ├── model_manager/      # 모델 다운로드, 이어받기, 저장공간 관리
│       │   └── orchestrator/       # 순차 RAG + LLM 파이프라인 오케스트레이터
│       ├── onboarding/             # 최초 실행 철학 소개 & 모드/모델 다운로드 UI
│       ├── diary/                  # 일기 작성, 명상 대기 화면, 화답 카드 UI
│       ├── archive/                # 달력 / 타임라인 보관함 UI
│       ├── collection/             # 경전 서고(도감), 책갈피, 108 염주 UI
│       └── settings/               # 모드 전환, 모델 관리, 데이터 내보내기
└── test/
    ├── core/cosine_similarity_test.dart
    └── features/ai_engine/orchestrator_test.dart
```

---

## 10. 단계별 개발 로드맵 (Milestones)

모델 서빙이 처음이라면 **UI보다 온디바이스 추론 기술 검증(PoC)을 먼저 끝내는 것**이 가장 중요합니다.

### Milestone 0: 기반 세팅 & 경전 코퍼스 준비 (1주차)
* [ ] 새 디렉토리 `omseo` 생성 및 Flutter 프로젝트 초기화 (Android `minSdk 30`, iOS `16.0` 설정)
* [ ] 경전 초기 샘플 **50~100구절** JSON 구축 (`scripts/data/scriptures.json`)
* [ ] Python으로 임베딩 추출 스크립트(`build_scripture_db.py`) 및 샘플 일기 20개 대상 추천 품질 테스트(`verify_retrieval.py`) 작성

### Milestone 1: LiteRT 온디바이스 AI 스파이크 (PoC) (2주차) — *핵심 리스크 제거*
* [ ] Flutter 앱에 LiteRT / LiteRT-LM 패키지 연동 (Android 실기기 & iOS 실기기 테스트 필수 — 시뮬레이터 성능은 참고 불가)
* [ ] 로컬 파일에서 임베딩 모델 로드 → 한국어 문장 임베딩 → 시드 DB Top-3 경전 검색 검증
* [ ] `.litertlm` 소형 LLM 모델 로드 → 프롬프트 입력 → 한국어 토큰 스트리밍 출력 검증
* [ ] **순차 로드/언로드** 시 피크 RAM, 추론 속도(TTFT / tokens per sec), 발열 측정 → 최적 모델 확정

### Milestone 2: MVP 핵심 루프 구현 (3~4주차)
* [ ] Drift 로컬 DB 연동 및 시드 DB 최초 복사 로직 구현
* [ ] 한지/밤 테마 시스템 및 명조·산세리프 타이포그래피 적용
* [ ] 일기 작성 화면 + 명상적 대기 전환 애니메이션 + 경전 화답 카드(스트리밍) 구현
* [ ] 지난 일기 보관함(달력/타임라인) 구현

### Milestone 3: 모델 매니저 & 서고/염주 완성 (5주차)
* [ ] 온보딩 화면 & 모델 포스트-인스톨 다운로드 매니저(이어받기, 체크섬 검증, 용량 체크, 경량/완전 모드 전환) 구현
* [ ] 경전 서고(도감), 책갈피, 108 염주 시각화 구현
* [ ] 백그라운드 진입 시 모델 언로드(`WidgetsBindingObserver`) 및 에러 폴백 처리

### Milestone 4: 실기기 검증 & 폴리싱 (6주차)
* [ ] 경전 코퍼스 200~300구절로 확충 및 추천 다양성 튜닝
* [ ] 다양한 기기(중저가 Android, 구형/신형 iPhone)에서 메모리·배터리·오프라인 동작 QA
* [ ] 앱 아이콘(범어 `ॐ` + 책/강물 모티프) 및 스토어 에셋 정리

---

## 11. 새 디렉토리 시작 가이드 (Quick Start)

새 프로젝트 폴더를 만들고 이 가이드를 옮겨 바로 개발을 시작할 수 있습니다.

```bash
# 1. 새 프로젝트 디렉토리 생성
mkdir -p ~/Dev/omseo/docs

# 2. 이 가이드 파일을 새 프로젝트로 복사
cp /Users/hyeonjinpark/Dev/NAiMI/OMSEO_GUIDE.md ~/Dev/omseo/docs/OMSEO_GUIDE.md

# 3. Flutter 프로젝트 초기화 (예시)
cd ~/Dev/omseo
flutter create --org com.omseo --project-name omseo .
```

> **첫 번째 추천 작업**: `~/Dev/omseo`에서 새 세션을 열고, *"docs/OMSEO_GUIDE.md를 읽고 Milestone 0과 Milestone 1(LiteRT PoC)부터 시작하자"*라고 요청하시면 바로 체계적으로 착수할 수 있습니다.
