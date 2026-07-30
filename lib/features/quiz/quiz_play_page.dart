import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';

import '../../core/app_theme.dart';
import '../../models/quiz_question.dart';
import '../../services/earme_api.dart';
import '../../widgets/async_view.dart';
import 'quiz_answer.dart';
import 'quiz_media.dart';
import 'quiz_result_page.dart';

const _secondsPerQuestion = 20;

class QuizPlayPage extends StatefulWidget {
  const QuizPlayPage({super.key});

  @override
  State<QuizPlayPage> createState() => _QuizPlayPageState();
}

class _QuizPlayPageState extends State<QuizPlayPage> {
  List<QuizQuestion> _questions = [];
  final List<QuizAnswer> _answers = [];
  int _index = 0;
  int? _selectedOptionId;
  bool _answered = false;

  int _streak = 0;
  int _bestStreak = 0;

  Timer? _timer;
  int _secondsLeft = _secondsPerQuestion;

  Future<List<QuizQuestion>> _load() async {
    final questions = await EarmeApi.instance.getQuizQuestions();
    questions.shuffle();
    _questions = questions;
    _startTimer();
    return questions;
  }

  void _startTimer() {
    _timer?.cancel();
    _secondsLeft = _secondsPerQuestion;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      if (_secondsLeft <= 1) {
        timer.cancel();
        if (!_answered) _onTimeUp();
        return;
      }
      setState(() => _secondsLeft--);
    });
  }

  void _onTimeUp() {
    setState(() {
      _answered = true;
      _selectedOptionId = null;
      _streak = 0;
      _answers.add(QuizAnswer(
        question: _questions[_index],
        selected: null,
        isCorrect: false,
      ));
    });
  }

  void _selectOption(QuizOption option) {
    if (_answered) return;
    _timer?.cancel();
    setState(() {
      _selectedOptionId = option.id;
      _answered = true;
      if (option.isCorrect) {
        _streak++;
        if (_streak > _bestStreak) _bestStreak = _streak;
      } else {
        _streak = 0;
      }
      _answers.add(QuizAnswer(
        question: _questions[_index],
        selected: option,
        isCorrect: option.isCorrect,
      ));
    });
  }

  void _next() {
    if (_index + 1 >= _questions.length) {
      final correct = _answers.where((a) => a.isCorrect).length;
      Get.off(() => QuizResultPage(
            correct: correct,
            total: _questions.length,
            bestStreak: _bestStreak,
            answers: _answers,
          ));
      return;
    }
    setState(() {
      _index++;
      _selectedOptionId = null;
      _answered = false;
    });
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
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
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                        child: LinearProgressIndicator(
                          value: (_index + 1) / _questions.length,
                          minHeight: 8,
                          backgroundColor: AppColors.border,
                          valueColor:
                              const AlwaysStoppedAnimation(AppColors.clay),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    _TimerBadge(secondsLeft: _secondsLeft),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Soal ${_index + 1} dari ${_questions.length}',
                        style: AppText.caption),
                    if (_streak >= 2)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.local_fire_department_rounded,
                              size: 15, color: AppColors.clay),
                          const SizedBox(width: 2),
                          Text('$_streak beruntun',
                              style: AppText.caption.copyWith(
                                  color: AppColors.clayDark,
                                  fontWeight: FontWeight.w700)),
                        ],
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Deliberately NOT inside the per-question keyed/animated
                        // block below — QuizMediaView needs to keep the same
                        // State across questions (so it goes through
                        // didUpdateWidget) instead of being torn down and
                        // recreated every time the question changes. Disposing
                        // its VideoPlayerController mid-initialize (which
                        // happens if the whole subtree gets discarded on a fast
                        // "Lanjut" or a timeout) can leave the native decoder in
                        // a bad state that then breaks video playback for the
                        // rest of the app session — not just this widget.
                        if (question.mediaUrl != null)
                          QuizMediaView(question: question),
                        const SizedBox(height: AppSpacing.md),
                        Column(
                          key: ValueKey(question.id),
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(question.questionText, style: AppText.h1),
                            const SizedBox(height: AppSpacing.md),
                            ...question.options.map((o) => _OptionTile(
                                  option: o,
                                  selectedId: _selectedOptionId,
                                  answered: _answered,
                                  onTap: () => _selectOption(o),
                                )),
                          ],
                        )
                            .animate(key: ValueKey('anim-${question.id}'))
                            .fadeIn(duration: 250.ms)
                            .slideX(begin: 0.05, end: 0),
                      ],
                    ),
                  ),
                ),
                if (_answered)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _next,
                      child: Text(_index + 1 >= _questions.length
                          ? 'Lihat Hasil'
                          : 'Lanjut'),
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

class _TimerBadge extends StatelessWidget {
  final int secondsLeft;
  const _TimerBadge({required this.secondsLeft});

  @override
  Widget build(BuildContext context) {
    final urgent = secondsLeft <= 5;
    return Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: urgent ? AppColors.danger.withOpacity(0.12) : AppColors.teal100,
        border: Border.all(
          color: urgent ? AppColors.danger : AppColors.teal500,
          width: 2,
        ),
      ),
      child: Text(
        '$secondsLeft',
        style: AppText.label.copyWith(
          color: urgent ? AppColors.danger : AppColors.teal700,
        ),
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
        trailing =
            const Icon(Icons.check_circle_rounded, color: AppColors.success);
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
            padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md, vertical: AppSpacing.md),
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