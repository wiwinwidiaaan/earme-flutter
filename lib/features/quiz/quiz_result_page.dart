import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';

import '../../core/app_theme.dart';
import 'quiz_answer.dart';
import 'quiz_play_page.dart';

class QuizResultPage extends StatelessWidget {
  final int correct;
  final int total;
  final int bestStreak;
  final List<QuizAnswer> answers;

  const QuizResultPage({
    super.key,
    required this.correct,
    required this.total,
    required this.bestStreak,
    required this.answers,
  });

  @override
  Widget build(BuildContext context) {
    final percent = total == 0 ? 0 : ((correct / total) * 100).round();
    final isGood = percent >= 70;
    final wrongAnswers = answers.where((a) => !a.isCorrect).toList();

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            const SizedBox(height: AppSpacing.md),
            Center(
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: (isGood ? AppColors.success : AppColors.clay)
                      .withOpacity(0.12),
                ),
                alignment: Alignment.center,
                child: Text(
                  '$percent%',
                  style: AppText.display.copyWith(
                    color: isGood ? AppColors.success : AppColors.clayDark,
                    fontSize: 28,
                  ),
                ),
              )
                  .animate()
                  .scale(duration: 450.ms, curve: Curves.easeOutBack)
                  .fadeIn(duration: 250.ms),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              isGood ? 'Mantap!' : 'Terus Berlatih!',
              style: AppText.display,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Kamu menjawab benar $correct dari $total soal.',
              style: AppText.body,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.md),
            if (bestStreak >= 2)
              Center(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.clayLight,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.local_fire_department_rounded,
                          size: 16, color: AppColors.clayDark),
                      const SizedBox(width: 4),
                      Text('Beruntun terbaik: $bestStreak',
                          style: AppText.caption.copyWith(
                              color: AppColors.clayDark,
                              fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: AppSpacing.xl),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Get.off(() => const QuizPlayPage()),
                child: const Text('Ulangi Kuis'),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => Get.until((route) => route.isFirst),
                child: const Text('Kembali ke Beranda'),
              ),
            ),
            if (wrongAnswers.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xl),
              Text('Yang Perlu Dipelajari Lagi', style: AppText.h2),
              const SizedBox(height: AppSpacing.sm),
              ...wrongAnswers.map((a) => _ReviewCard(answer: a)),
            ],
          ],
        ),
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  final QuizAnswer answer;
  const _ReviewCard({required this.answer});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(answer.question.questionText,
              style: AppText.body.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: AppSpacing.sm),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.cancel_rounded,
                  size: 16, color: AppColors.danger),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  answer.selected?.optionText ?? 'Waktu habis, tidak dijawab',
                  style: AppText.caption.copyWith(color: AppColors.danger),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.check_circle_rounded,
                  size: 16, color: AppColors.success),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  answer.correctOption.optionText,
                  style: AppText.caption.copyWith(
                      color: AppColors.success, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
