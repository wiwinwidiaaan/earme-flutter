import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../core/content_format.dart';
import '../../models/article.dart';

class ArtikelDetailPage extends StatelessWidget {
  final Article article;
  const ArtikelDetailPage({super.key, required this.article});

  @override
  Widget build(BuildContext context) {
    final date = formatShortDate(article.publishedAt);
    final reading = estimateReadingTime(article.content);

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 220,
            backgroundColor: AppColors.teal700,
            foregroundColor: Colors.white,
            iconTheme: const IconThemeData(color: Colors.white),
            flexibleSpace: FlexibleSpaceBar(
              background: article.imageUrl != null
                  ? CachedNetworkImage(
                      imageUrl: article.imageUrl!,
                      fit: BoxFit.cover,
                      errorWidget: (_, __, ___) => _heroFallback(),
                    )
                  : _heroFallback(),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(AppSpacing.md),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                Text(article.title, style: AppText.display),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (date.isNotEmpty)
                      _MetaChip(icon: Icons.event_rounded, label: date),
                    _MetaChip(icon: Icons.schedule_rounded, label: reading),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(article.content,
                    style: AppText.body.copyWith(height: 1.7)),
                const SizedBox(height: AppSpacing.xl),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _heroFallback() {
    return Container(
      decoration: const BoxDecoration(gradient: AppColors.heroGradient),
      alignment: Alignment.center,
      child: const Icon(Icons.article_rounded, color: Colors.white, size: 64),
    );
  }
}

class _MetaChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _MetaChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.teal100,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.teal700),
          const SizedBox(width: 4),
          Text(label,
              style: AppText.caption.copyWith(
                  color: AppColors.teal700, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
