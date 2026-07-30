import '../../models/quiz_question.dart';

/// One answered question, kept around during a quiz attempt so the
/// result page can show a "soal yang salah" review instead of just a
/// bare percentage.
class QuizAnswer {
  final QuizQuestion question;
  final QuizOption? selected; // null if the timer ran out
  final bool isCorrect;

  QuizAnswer({
    required this.question,
    required this.selected,
    required this.isCorrect,
  });

  QuizOption get correctOption => question.options
      .firstWhere((o) => o.isCorrect, orElse: () => question.options.first);
}
