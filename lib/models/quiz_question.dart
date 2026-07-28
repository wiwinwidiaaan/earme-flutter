class QuizOption {
  final int id;
  final String optionText;
  final bool isCorrect;

  QuizOption({required this.id, required this.optionText, required this.isCorrect});

  factory QuizOption.fromJson(Map<String, dynamic> json) {
    return QuizOption(
      id: json['id'] as int,
      optionText: json['option_text'] as String,
      isCorrect: json['is_correct'] as bool? ?? false,
    );
  }
}

class QuizQuestion {
  final int id;
  final String? imageUrl;
  final String questionText;
  final int order;
  final List<QuizOption> options;

  QuizQuestion({
    required this.id,
    this.imageUrl,
    required this.questionText,
    required this.order,
    required this.options,
  });

  factory QuizQuestion.fromJson(Map<String, dynamic> json) {
    return QuizQuestion(
      id: json['id'] as int,
      imageUrl: json['image_url'] as String?,
      questionText: json['question_text'] as String,
      order: json['order'] as int? ?? 0,
      options: (json['options'] as List<dynamic>? ?? [])
          .map((e) => QuizOption.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
