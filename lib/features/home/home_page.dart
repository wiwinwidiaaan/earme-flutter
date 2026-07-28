import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';

import '../../core/app_theme.dart';
import '../artikel/artikel_list_page.dart';
import '../category/category_list_page.dart';
import '../materi/materi_list_page.dart';
import '../quiz/quiz_intro_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _Hero()),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.xl,
            ),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                Text('Jelajahi', style: AppText.h1),
                const SizedBox(height: AppSpacing.md),
                _MenuGrid(),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, 56, AppSpacing.md, AppSpacing.xxl),
      decoration: const BoxDecoration(
        gradient: AppColors.heroGradient,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(AppRadius.lg),
          bottomRight: Radius.circular(AppRadius.lg),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: const Icon(Icons.front_hand_rounded, color: Colors.white),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                'Earme',
                style: AppText.h1.copyWith(color: Colors.white, fontSize: 20),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'Kamus Bahasa\nIsyarat Indonesia',
            style: AppText.display.copyWith(color: Colors.white),
          ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.15, end: 0),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Belajar SIBI & BISINDO lewat video peragaan, kategori kosakata, dan kuis interaktif.',
            style: AppText.body.copyWith(color: Colors.white.withOpacity(0.85)),
          ).animate().fadeIn(duration: 500.ms, delay: 100.ms),
        ],
      ),
    );
  }
}

class _MenuItem {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  _MenuItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });
}

class _MenuGrid extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final items = [
      _MenuItem(
        title: 'Direktori',
        subtitle: 'Kata tanya & kata benda',
        icon: Icons.menu_book_rounded,
        color: AppColors.teal500,
        onTap: () => Get.to(() => const CategoryListPage(section: 'direktori', title: 'Direktori')),
      ),
      _MenuItem(
        title: 'Kategori',
        subtitle: 'Abjad, angka, ekspresi',
        icon: Icons.category_rounded,
        color: AppColors.clay,
        onTap: () => Get.to(() => const CategoryListPage(section: 'kategori', title: 'Kategori')),
      ),
      _MenuItem(
        title: 'Materi',
        subtitle: 'SIBI & BISINDO',
        icon: Icons.school_rounded,
        color: AppColors.teal700,
        onTap: () => Get.to(() => const MateriListPage()),
      ),
      _MenuItem(
        title: 'Kuis',
        subtitle: 'Uji pemahamanmu',
        icon: Icons.quiz_rounded,
        color: AppColors.clayDark,
        onTap: () => Get.to(() => const QuizIntroPage()),
      ),
      _MenuItem(
        title: 'Artikel',
        subtitle: 'Baca seputar isyarat',
        icon: Icons.article_rounded,
        color: AppColors.teal300,
        onTap: () => Get.to(() => const ArtikelListPage()),
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: AppSpacing.md,
        crossAxisSpacing: AppSpacing.md,
        childAspectRatio: 1.05,
      ),
      itemBuilder: (context, index) {
        final item = items[index];
        return _MenuCard(item: item)
            .animate()
            .fadeIn(duration: 350.ms, delay: (60 * index).ms)
            .slideY(begin: 0.1, end: 0);
      },
    );
  }
}

class _MenuCard extends StatelessWidget {
  final _MenuItem item;
  const _MenuCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: item.onTap,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: item.color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Icon(item.icon, color: item.color),
              ),
              const Spacer(),
              Text(item.title, style: AppText.h2),
              const SizedBox(height: 2),
              Text(item.subtitle, style: AppText.caption),
            ],
          ),
        ),
      ),
    );
  }
}
