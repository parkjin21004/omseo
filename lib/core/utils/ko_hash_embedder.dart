import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

/// Pure-Dart, bit-exact port of `scripts/ko_hash_embedder.py`.
///
/// Produces 768-dimensional L2-normalized IEEE-754 Float32 embeddings matching
/// the vectors stored in `assets/db/scriptures_seed.db` when seeded with
/// `modelId = 'ko-hash-768-v1'`.
abstract final class KoHashEmbedder {
  static const String modelId = 'ko-hash-768-v1';
  static const int embeddingDim = 768;

  static const Set<String> _punctChars = {
    '.',
    ',',
    '!',
    '?',
    ';',
    ':',
    '"',
    "'",
    '(',
    ')',
    '[',
    ']',
    '{',
    '}',
    '《',
    '》',
    '「',
    '」',
    '<',
    '>',
    '·',
    '…',
    '~',
    '-',
  };

  static const List<String> _suffixes = [
    '에서',
    '으로',
    '에게',
    '부터',
    '까지',
    '처럼',
    '보다',
    '하고',
    '에는',
    '에도',
    '은',
    '는',
    '이',
    '가',
    '을',
    '를',
    '에',
    '의',
    '도',
    '로',
    '만',
    '과',
    '와',
  ];

  static const List<(String, List<String>)> _conceptClusters = [
    (
      'affliction',
      ['번뇌', '고민', '걱정', '불안', '혼란', '복잡', '어지럽', '막막', '초조', '두렵', '두려움', '스트레스', '답답'],
    ),
    (
      'peace',
      ['평온', '고요', '차분', '안정', '평화', '잔잔', '편안', '숨', '호흡', '산책', '차 한 잔', '맑은'],
    ),
    (
      'solitude',
      ['고독', '외로', '혼자', '쓸쓸', '침묵', '홀로', '조용히', '밤길', '고립', '적막'],
    ),
    (
      'gratitude',
      ['감사', '고마', '다행', '기쁨', '기쁘', '따뜻', '은혜', '행복', '소중', '축복', '배려', '선물'],
    ),
    (
      'impermanence',
      ['무상', '변화', '흘러', '지나가', '계절', '덧없', '이별', '끝', '사라', '영원', '늙', '떠나', '무너'],
    ),
    (
      'attachment',
      ['집착', '욕심', '미련', '후회', '놓지 못', '매달', '소유', '잃을까', '아깝', '구속', '집념'],
    ),
    (
      'resolve',
      ['다짐', '시작', '노력', '수행', '결심', '꾸준', '정진', '실천', '습관', '내일', '다시', '단단', '흔들리지'],
    ),
    (
      'fatigue',
      ['피로', '지쳤', '지친', '지침', '힘들', '힘듦', '무기력', '번아웃', '야근', '고단', '잠', '쉬고 싶', '버겁', '방전'],
    ),
    (
      'anger',
      ['분노', '화가', '화나', '짜증', '억울', '미움', '원망', '다툼', '싸우', '비난', '모욕', '상처'],
    ),
    (
      'comparison',
      ['비교', '질투', '부럽', '부러움', '뒤처', '열등', '남들', '인정받', '평판', '자존감', '초라'],
    ),
    (
      'mindfulness',
      ['마음챙김', '알아차림', '지금 이 순간', '현재', '깨어', '관찰', '바라보', '생각'],
    ),
    (
      'compassion',
      ['자비', '용서', '자애', '이해', '품어', '다정', '보듬', '위로', '연민'],
    ),
    (
      'speech',
      ['말실수', '말 한마디', '험담', '진실', '침묵', '경청', '대화'],
    ),
    (
      'work_duty',
      ['일터', '회사', '업무', '책임', '성과', '실패', '실수', '마감'],
    ),
    (
      'grief_loss',
      ['슬픔', '슬프', '눈물', '상실', '아픔', '고통', '괴로', '비통'],
    ),
    (
      'freedom',
      ['자유', '해탈', '비움', '내려놓', '가벼', '무소유', '여유', '집착 없'],
    ),
  ];

  static final RegExp _whitespaceRe = RegExp(r'\s+');

  /// Normalizes whitespace and ASCII casing without altering Hangul composition.
  static String normalizeText(String text) =>
      text.trim().toLowerCase().replaceAll(_whitespaceRe, ' ');

  static String _stripPunctuation(String token) {
    var start = 0;
    var end = token.length;
    while (start < end && _punctChars.contains(token[start])) {
      start++;
    }
    while (end > start && _punctChars.contains(token[end - 1])) {
      end--;
    }
    return token.substring(start, end);
  }

  static int _mul32(int a, int b) {
    final aLo = a & 0xFFFF;
    final aHi = (a >>> 16) & 0xFFFF;
    final bLo = b & 0xFFFF;
    final bHi = (b >>> 16) & 0xFFFF;
    final lo = aLo * bLo;
    final mid = ((aHi * bLo) + (aLo * bHi)) & 0xFFFF;
    return (lo + (mid << 16)) & 0xFFFFFFFF;
  }

  static int _fnv1a32(List<int> bytes) {
    var h = 0x811C9DC5;
    for (final b in bytes) {
      h = _mul32(h ^ b, 0x01000193);
    }
    return h;
  }

  /// Embeds [text] into a 768-dimensional L2-normalized [Float32List].
  static Float32List embed(String text) {
    final cleaned = normalizeText(text);
    final vec = Float64List(embeddingDim);
    if (cleaned.isEmpty) {
      return Float32List(embeddingDim);
    }

    void accumulate(String feature, double weight) {
      final h = _fnv1a32(utf8.encode(feature));
      final idx1 = h % embeddingDim;
      final sign1 = ((h >>> 31) & 1) == 0 ? 1.0 : -1.0;
      vec[idx1] += sign1 * weight;

      final h2 = _mul32((h ^ 0x9E3779B9) & 0xFFFFFFFF, 0x85EBCA6B);
      final idx2 = h2 % embeddingDim;
      final sign2 = ((h2 >>> 31) & 1) == 0 ? 1.0 : -1.0;
      vec[idx2] += sign2 * (0.5 * weight);
    }

    for (final rawToken in cleaned.split(' ')) {
      final token = _stripPunctuation(rawToken);
      if (token.isEmpty) continue;
      accumulate('w:$token', 2.0);
      for (final sfx in _suffixes) {
        if (token.length - sfx.length >= 2 && token.endsWith(sfx)) {
          accumulate(
            's:${token.substring(0, token.length - sfx.length)}',
            2.2,
          );
          break;
        }
      }
    }

    final padded = ' $cleaned ';
    final paddedLen = padded.length;
    for (var i = 0; i < paddedLen - 1; i++) {
      accumulate('c2:${padded.substring(i, i + 2)}', 0.8);
    }
    for (var i = 0; i < paddedLen - 2; i++) {
      accumulate('c3:${padded.substring(i, i + 3)}', 1.1);
    }

    for (final (clusterId, keywords) in _conceptClusters) {
      var matches = 0;
      for (final kw in keywords) {
        if (cleaned.contains(kw)) {
          matches++;
        }
      }
      if (matches > 0) {
        final bonus = min(matches - 1, 2) * 1.5;
        accumulate('__concept_${clusterId}__', 4.5 + bonus);
      }
    }

    var normSq = 0.0;
    for (var i = 0; i < embeddingDim; i++) {
      normSq += vec[i] * vec[i];
    }
    final norm = sqrt(normSq);
    final result = Float32List(embeddingDim);
    if (norm > 1e-12) {
      final invNorm = 1.0 / norm;
      for (var i = 0; i < embeddingDim; i++) {
        result[i] = vec[i] * invNorm;
      }
    }
    return result;
  }
}
