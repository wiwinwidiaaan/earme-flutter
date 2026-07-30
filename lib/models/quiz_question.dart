import '../core/media_url.dart';

class QuizOption {
  final int id;
  final String optionText;
  final bool isCorrect;

  QuizOption(
      {required this.id, required this.optionText, required this.isCorrect});

  factory QuizOption.fromJson(Map<String, dynamic> json) {
    return QuizOption(
      id: json['id'] as int,
      optionText: json['option_text'] as String,
      isCorrect: json['is_correct'] as bool? ?? false,
    );
  }
}

enum QuizMediaType { image, video, none }

class QuizQuestion {
  final int id;
  final String? mediaUrl;
  final QuizMediaType mediaType;
  final String questionText;
  final int order;
  final List<QuizOption> options;

  QuizQuestion({
    required this.id,
    this.mediaUrl,
    this.mediaType = QuizMediaType.none,
    required this.questionText,
    required this.order,
    required this.options,
  });

  factory QuizQuestion.fromJson(Map<String, dynamic> json) {
    final url = resolveMediaUrl(json['media_url'] as String?);
    return QuizQuestion(
      id: json['id'] as int,
      mediaUrl: url,
      mediaType: _parseMediaType(json['media_type'] as String?, url),
      questionText: json['question_text'] as String,
      order: json['order'] as int? ?? 0,
      options: (json['options'] as List<dynamic>? ?? [])
          .map((e) => QuizOption.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  // The backend tells us the type via `media_type`. This fallback only
  // matters for rows created before that column existed.
  static QuizMediaType _parseMediaType(String? raw, String? url) {
    if (raw == 'video') return QuizMediaType.video;
    if (raw == 'image') return QuizMediaType.image;
    if (url == null) return QuizMediaType.none;
    final lower = url.toLowerCase();
    if (lower.endsWith('.mp4') ||
        lower.endsWith('.mov') ||
        lower.endsWith('.webm')) {
      return QuizMediaType.video;
    }
    return QuizMediaType.image;
  }
}