import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/app_theme.dart';
import 'quiz_play_page.dart';

class QuizResultPage extends StatelessWidget {
  final int correct;
  final int total;

  const QuizResultPage({super.key, required this.correct, required this.total});

  @override
  Widget build(BuildContext context) {
    final percent = total == 0 ? 0 : ((correct / total) * 100).round();
    final isGood = percent >= 70;

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: (isGood ? AppColors.success : AppColors.clay).withOpacity(0.12),
              ),
              alignment: Alignment.center,
              child: Text(
                '$percent%',
                style: AppText.display.copyWith(
                  color: isGood ? AppColors.success : AppColors.clayDark,
                  fontSize: 28,
                ),
              ),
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
          ],
        ),
      ),
    );
  }
}
