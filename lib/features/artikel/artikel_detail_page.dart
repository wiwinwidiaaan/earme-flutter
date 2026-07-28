import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../models/article.dart';

class ArtikelDetailPage extends StatelessWidget {
  final Article article;
  const ArtikelDetailPage({super.key, required this.article});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: article.imageUrl != null ? 220 : 0,
            backgroundColor: AppColors.surface,
            flexibleSpace: article.imageUrl != null
                ? FlexibleSpaceBar(
                    background: CachedNetworkImage(imageUrl: article.imageUrl!, fit: BoxFit.cover),
                  )
                : null,
          ),
          SliverPadding(
            padding: const EdgeInsets.all(AppSpacing.md),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                Text(article.title, style: AppText.display),
                if (article.publishedAt != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(article.publishedAt!.split(' ').first, style: AppText.caption),
                ],
                const SizedBox(height: AppSpacing.md),
                Text(article.content, style: AppText.body),
                const SizedBox(height: AppSpacing.xl),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}
