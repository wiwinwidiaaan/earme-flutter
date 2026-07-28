import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/app_theme.dart';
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
              child: const Icon(Icons.quiz_rounded, color: AppColors.clayDark, size: 36),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('Uji Pemahamanmu', style: AppText.display),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Jawab beberapa pertanyaan seputar bahasa isyarat, abjad, angka, dan ekspresi. Soal akan diacak setiap kali kamu mulai.',
              style: AppText.body,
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
