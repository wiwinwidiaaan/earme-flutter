import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/app_theme.dart';
import '../../models/category.dart';
import '../../services/earme_api.dart';
import '../../widgets/async_view.dart';
import '../entry/entry_list_page.dart';

class CategoryListPage extends StatelessWidget {
  final String section; // 'direktori' | 'kategori'
  final String title;

  const CategoryListPage({super.key, required this.section, required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title, style: AppText.h2)),
      body: AsyncView<List<Category>>(
        future: () => EarmeApi.instance.getCategories(section: section),
        isEmpty: (data) => data.isEmpty,
        emptyMessage: 'Belum ada kategori untuk $title.',
        builder: (context, categories) {
          return ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.md),
            itemCount: categories.length,
            separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
            itemBuilder: (context, index) {
              final category = categories[index];
              return _CategoryCard(category: category);
            },
          );
        },
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final Category category;
  const _CategoryCard({required this.category});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: () => Get.to(
          () => EntryListPage(category: category),
        ),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.sm),
                child: category.iconUrl != null
                    ? CachedNetworkImage(
                        imageUrl: category.iconUrl!,
                        width: 64,
                        height: 64,
                        fit: BoxFit.cover,
                        errorWidget: (_, __, ___) => _fallbackIcon(),
                      )
                    : _fallbackIcon(),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(category.name, style: AppText.h2),
                    const SizedBox(height: 2),
                    Text(
                      '${category.entriesCount ?? 0} kosakata',
                      style: AppText.caption,
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }

  Widget _fallbackIcon() {
    return Container(
      width: 64,
      height: 64,
      color: AppColors.teal100,
      child: const Icon(Icons.sign_language_rounded, color: AppColors.teal700),
    );
  }
}
