import '../../../core/database/app_database.dart';

/// Builds concise prompts tuned for 1B-2B on-device models (OMSEO_GUIDE §7).
abstract final class PromptBuilder {
  static const int maxDiaryRunes = 500;

  static const String systemPrompt = '''
당신은 불교 경전 일기장 '옴서'의 고요한 안내자입니다.
사용자의 일기와 오늘 선정된 경전 구절을 읽고, 두 내용을 자연스럽게 이어주는 짧은 회답을 작성하세요.

규칙:
- 한국어 경어체로 2~3문장(120자 내외)만 작성합니다.
- 훈계하거나 설교하지 말고, 담백하고 따뜻하게 공감합니다.
- 경전 문구를 그대로 반복하거나 새로운 경전 문구를 지어내지 마세요.
- 이모지, 마크다운 기호, 불릿을 사용하지 마세요.''';

  /// Truncates [text] safely at a Unicode rune boundary up to [maxRunes].
  static String truncateRunes(String text, {int maxRunes = maxDiaryRunes}) {
    final trimmed = text.trim();
    final runes = trimmed.runes;
    if (runes.length <= maxRunes) return trimmed;
    return '${String.fromCharCodes(runes.take(maxRunes))}…';
  }

  /// Formats the user prompt combining mood tags, diary text, and anchor verse.
  static String buildUserPrompt({
    required String diaryText,
    required List<String> moodTags,
    required Scripture scripture,
  }) {
    final moodText = moodTags.isEmpty ? '선택 없음' : moodTags.join(', ');
    final safeDiary = truncateRunes(diaryText);

    return '''
[오늘의 마음] $moodText
[오늘의 일기] $safeDiary
[선정된 경전] (${scripture.source}) ${scripture.textKo}
[경전의 핵심 뜻] ${scripture.reflectionHint}

위 일기에 건네는 짧은 회답:''';
  }

  /// Strips stray markdown bullets/emphasis emitted by compact SLMs.
  static String sanitizeReflectionOutput(String raw) {
    return raw
        .replaceAll(RegExp(r'\*\*|__|`'), '')
        .replaceAll(RegExp(r'^\s*[-*•]\s*', multiLine: true), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }
}
