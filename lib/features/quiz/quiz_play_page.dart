import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';

import '../../core/app_theme.dart';
import '../../models/quiz_question.dart';
import '../../services/earme_api.dart';
import '../../widgets/async_view.dart';
import 'quiz_result_page.dart';

class QuizPlayPage extends StatefulWidget {
  const QuizPlayPage({super.key});

  @override
  State<QuizPlayPage> createState() => _QuizPlayPageState();
}

class _QuizPlayPageState extends State<QuizPlayPage> {
  List<QuizQuestion> _questions = [];
  int _index = 0;
  int _correctCount = 0;
  int? _selectedOptionId;
  bool _answered = false;

  Future<List<QuizQuestion>> _load() async {
    final questions = await EarmeApi.instance.getQuizQuestions();
    questions.shuffle();
    _questions = questions;
    return questions;
  }

  void _selectOption(QuizOption option) {
    if (_answered) return;
    setState(() {
      _selectedOptionId = option.id;
      _answered = true;
      if (option.isCorrect) _correctCount++;
    });
  }

  void _next() {
    if (_index + 1 >= _questions.length) {
      Get.off(() => QuizResultPage(correct: _correctCount, total: _questions.length));
      return;
    }
    setState(() {
      _index++;
      _selectedOptionId = null;
      _answered = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Kuis', style: AppText.h2)),
      body: AsyncView<List<QuizQuestion>>(
        future: _load,
        isEmpty: (data) => data.isEmpty,
        emptyMessage: 'Belum ada soal kuis.',
        builder: (context, _) {
          final question = _questions[_index];
          return Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  child: LinearProgressIndicator(
                    value: (_index + 1) / _questions.length,
                    minHeight: 8,
                    backgroundColor: AppColors.border,
                    valueColor: const AlwaysStoppedAnimation(AppColors.clay),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text('Soal ${_index + 1} dari ${_questions.length}', style: AppText.caption),
                const SizedBox(height: AppSpacing.md),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      key: ValueKey(question.id),
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (question.imageUrl != null)
                          ClipRRect(
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            child: AspectRatio(
                              aspectRatio: 4 / 3,
                              child: CachedNetworkImage(imageUrl: question.imageUrl!, fit: BoxFit.cover),
                            ),
                          ),
                        const SizedBox(height: AppSpacing.md),
                        Text(question.questionText, style: AppText.h1),
                        const SizedBox(height: AppSpacing.md),
                        ...question.options.map((o) => _OptionTile(
                              option: o,
                              selectedId: _selectedOptionId,
                              answered: _answered,
                              onTap: () => _selectOption(o),
                            )),
                      ],
                    ).animate(key: ValueKey('anim-${question.id}')).fadeIn(duration: 250.ms),
                  ),
                ),
                if (_answered)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _next,
                      child: Text(_index + 1 >= _questions.length ? 'Lihat Hasil' : 'Lanjut'),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  final QuizOption option;
  final int? selectedId;
  final bool answered;
  final VoidCallback onTap;

  const _OptionTile({
    required this.option,
    required this.selectedId,
    required this.answered,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Color borderColor = AppColors.border;
    Color bgColor = AppColors.surface;
    Widget? trailing;

    if (answered) {
      if (option.isCorrect) {
        borderColor = AppColors.success;
        bgColor = AppColors.success.withOpacity(0.08);
        trailing = const Icon(Icons.check_circle_rounded, color: AppColors.success);
      } else if (option.id == selectedId) {
        borderColor = AppColors.danger;
        bgColor = AppColors.danger.withOpacity(0.08);
        trailing = const Icon(Icons.cancel_rounded, color: AppColors.danger);
      }
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Material(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.md),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.sm),
              border: Border.all(color: borderColor, width: 1.5),
            ),
            child: Row(
              children: [
                Expanded(child: Text(option.optionText, style: AppText.body)),
                if (trailing != null) trailing,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
