import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';

import '../../core/app_theme.dart';
import '../../models/category.dart';
import '../../services/earme_api.dart';
import '../../widgets/async_view.dart';
import '../entry/entry_list_page.dart';

class CategoryListPage extends StatelessWidget {
  final String section; // 'direktori' | 'kategori'
  final String title;

  const CategoryListPage(
      {super.key, required this.section, required this.title});

  String get _subtitle => section == 'direktori'
      ? 'Kata tanya & kata benda dalam bahasa isyarat'
      : 'Abjad, angka, dan ekspresi dalam bahasa isyarat';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 150,
            backgroundColor: AppColors.teal700,
            foregroundColor: Colors.white,
            iconTheme: const IconThemeData(color: Colors.white),
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.fromLTRB(
                  AppSpacing.md, 0, AppSpacing.md, AppSpacing.md),
              title:
                  Text(title, style: AppText.h2.copyWith(color: Colors.white)),
              background: Container(
                decoration:
                    const BoxDecoration(gradient: AppColors.heroGradient),
                padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md, 0, AppSpacing.md, AppSpacing.xl),
                alignment: Alignment.bottomLeft,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 40),
                  child: Text(
                    _subtitle,
                    style: AppText.bodyMuted
                        .copyWith(color: Colors.white.withOpacity(0.85)),
                  ),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(AppSpacing.md),
            sliver: SliverToBoxAdapter(
              child: AsyncView<List<Category>>(
                future: () => EarmeApi.instance.getCategories(section: section),
                isEmpty: (data) => data.isEmpty,
                emptyMessage: 'Belum ada kategori untuk $title.',
                loadingBuilder: (context) => const _CategoryGridShimmer(),
                builder: (context, categories) =>
                    _CategoryGrid(categories: categories),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

const _accentColors = [
  AppColors.teal500,
  AppColors.clay,
  AppColors.teal700,
  AppColors.clayDark,
  AppColors.teal300,
];

class _CategoryGrid extends StatelessWidget {
  final List<Category> categories;
  const _CategoryGrid({required this.categories});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: categories.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: AppSpacing.md,
        crossAxisSpacing: AppSpacing.md,
        childAspectRatio: 0.92,
      ),
      itemBuilder: (context, index) {
        final category = categories[index];
        final accent = _accentColors[index % _accentColors.length];
        return _CategoryCard(category: category, accent: accent)
            .animate()
            .fadeIn(duration: 300.ms, delay: (60 * index).ms)
            .slideY(begin: 0.08, end: 0);
      },
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final Category category;
  final Color accent;
  const _CategoryCard({required this.category, required this.accent});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: () => Get.to(() => EntryListPage(category: category)),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: AppColors.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    category.iconUrl != null
                        ? CachedNetworkImage(
                            imageUrl: category.iconUrl!,
                            fit: BoxFit.cover,
                            errorWidget: (_, __, ___) => _iconFallback(),
                          )
                        : _iconFallback(),
                    Positioned(
                      top: AppSpacing.sm,
                      right: AppSpacing.sm,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                        child: Text(
                          '${category.entriesCount ?? 0}',
                          style: AppText.caption.copyWith(
                              fontWeight: FontWeight.w700, color: accent),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      category.name,
                      style: AppText.h2.copyWith(fontSize: 15),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text('${category.entriesCount ?? 0} kosakata',
                        style: AppText.caption),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _iconFallback() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [accent.withOpacity(0.85), accent],
        ),
      ),
      alignment: Alignment.center,
      child: const Icon(Icons.sign_language_rounded,
          color: Colors.white, size: 36),
    );
  }
}

class _CategoryGridShimmer extends StatelessWidget {
  const _CategoryGridShimmer();

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.border,
      highlightColor: AppColors.teal100,
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 6,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: AppSpacing.md,
          crossAxisSpacing: AppSpacing.md,
          childAspectRatio: 0.92,
        ),
        itemBuilder: (context, index) => Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
      ),
    );
  }
}
