import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';

import '../../core/app_theme.dart';
import '../../models/quiz_question.dart';
import '../../services/earme_api.dart';
import 'quiz_play_page.dart';

class QuizIntroPage extends StatelessWidget {
  const QuizIntroPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: AppColors.clayLight,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: const Icon(Icons.quiz_rounded,
                  color: AppColors.clayDark, size: 36),
            )
                .animate()
                .scale(duration: 400.ms, curve: Curves.easeOutBack)
                .fadeIn(duration: 250.ms),
            const SizedBox(height: AppSpacing.lg),
            Text('Uji Pemahamanmu', style: AppText.display),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Jawab beberapa pertanyaan seputar bahasa isyarat, abjad, angka, dan ekspresi. Soal akan diacak setiap kali kamu mulai.',
              style: AppText.body,
            ),
            const SizedBox(height: AppSpacing.lg),
            FutureBuilder<List<QuizQuestion>>(
              future: EarmeApi.instance.getQuizQuestions(),
              builder: (context, snapshot) {
                final count = snapshot.data?.length;
                return Row(
                  children: [
                    _InfoChip(
                      icon: Icons.help_outline_rounded,
                      label: count == null ? 'Memuat…' : '$count Soal',
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    _InfoChip(
                      icon: Icons.timer_outlined,
                      label:
                          count == null ? '' : '${count * 20 ~/ 60 + 1} menit',
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    const _InfoChip(
                      icon: Icons.local_fire_department_rounded,
                      label: 'Streak',
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: AppSpacing.xl),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Get.off(() => const QuizPlayPage()),
                child: const Text('Mulai Kuis'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    if (label.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.teal100,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: AppColors.teal700),
          const SizedBox(width: 4),
          Text(label,
              style: AppText.caption.copyWith(
                  color: AppColors.teal700, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
