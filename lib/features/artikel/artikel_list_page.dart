import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';

import '../../core/app_theme.dart';
import '../../core/content_format.dart';
import '../../models/article.dart';
import '../../services/earme_api.dart';
import '../../widgets/async_view.dart';
import 'artikel_detail_page.dart';

const _accentColors = [
  AppColors.teal500,
  AppColors.clay,
  AppColors.teal700,
  AppColors.clayDark,
];

class ArtikelListPage extends StatelessWidget {
  const ArtikelListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 130,
            backgroundColor: AppColors.teal700,
            foregroundColor: Colors.white,
            iconTheme: const IconThemeData(color: Colors.white),
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.fromLTRB(
                  AppSpacing.md, 0, AppSpacing.md, AppSpacing.md),
              title: Text('Artikel',
                  style: AppText.h2.copyWith(color: Colors.white)),
              background: Container(
                decoration:
                    const BoxDecoration(gradient: AppColors.heroGradient),
                padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md, 0, AppSpacing.md, AppSpacing.xl),
                alignment: Alignment.bottomLeft,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 40),
                  child: Text(
                    'Bacaan seputar bahasa isyarat',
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
              child: AsyncView<List<Article>>(
                future: () => EarmeApi.instance.getArticles(),
                isEmpty: (data) => data.isEmpty,
                emptyMessage: 'Belum ada artikel.',
                loadingBuilder: (context) => const _ArtikelFeedShimmer(),
                builder: (context, articles) =>
                    _ArtikelFeed(articles: articles),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ArtikelFeed extends StatelessWidget {
  final List<Article> articles;
  const _ArtikelFeed({required this.articles});

  @override
  Widget build(BuildContext context) {
    final featured = articles.first;
    final rest = articles.skip(1).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FeaturedCard(article: featured, accent: _accentColors[0])
            .animate()
            .fadeIn(duration: 300.ms)
            .slideY(begin: 0.06, end: 0),
        if (rest.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.lg),
          Text('Lainnya', style: AppText.h2),
          const SizedBox(height: AppSpacing.sm),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: rest.length,
            separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
            itemBuilder: (context, index) {
              final a = rest[index];
              final accent = _accentColors[(index + 1) % _accentColors.length];
              return _ArtikelTile(article: a, accent: accent)
                  .animate()
                  .fadeIn(duration: 300.ms, delay: (60 * index).ms)
                  .slideY(begin: 0.06, end: 0);
            },
          ),
        ],
      ],
    );
  }
}

class _FeaturedCard extends StatelessWidget {
  final Article article;
  final Color accent;
  const _FeaturedCard({required this.article, required this.accent});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        onTap: () => Get.to(() => ArtikelDetailPage(article: article)),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: AppColors.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: 16 / 9,
                child: article.imageUrl != null
                    ? CachedNetworkImage(
                        imageUrl: article.imageUrl!,
                        fit: BoxFit.cover,
                        errorWidget: (_, __, ___) => _imageFallback(accent),
                      )
                    : _imageFallback(accent),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: accent.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                      child: Text('Terbaru',
                          style: AppText.caption.copyWith(
                              color: accent, fontWeight: FontWeight.w700)),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      article.title,
                      style: AppText.h1,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    _MetaRow(article: article),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _imageFallback(Color accent) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [accent.withOpacity(0.85), accent],
        ),
      ),
      alignment: Alignment.center,
      child: const Icon(Icons.article_rounded, color: Colors.white, size: 48),
    );
  }
}

class _ArtikelTile extends StatelessWidget {
  final Article article;
  final Color accent;
  const _ArtikelTile({required this.article, required this.accent});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: () => Get.to(() => ArtikelDetailPage(article: article)),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: AppColors.border),
          ),
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.sm),
                child: SizedBox(
                  width: 84,
                  height: 84,
                  child: article.imageUrl != null
                      ? CachedNetworkImage(
                          imageUrl: article.imageUrl!,
                          fit: BoxFit.cover,
                          errorWidget: (_, __, ___) => _fallback(),
                        )
                      : _fallback(),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      article.title,
                      style: AppText.body.copyWith(fontWeight: FontWeight.w600),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    _MetaRow(article: article),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _fallback() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [accent.withOpacity(0.85), accent],
        ),
      ),
      alignment: Alignment.center,
      child: const Icon(Icons.article_rounded, color: Colors.white, size: 26),
    );
  }
}

class _MetaRow extends StatelessWidget {
  final Article article;
  const _MetaRow({required this.article});

  @override
  Widget build(BuildContext context) {
    final date = formatShortDate(article.publishedAt);
    final reading = estimateReadingTime(article.content);
    return Wrap(
      spacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (date.isNotEmpty) Text(date, style: AppText.caption),
        if (date.isNotEmpty) const Text('·', style: AppText.caption),
        Text(reading, style: AppText.caption),
      ],
    );
  }
}

class _ArtikelFeedShimmer extends StatelessWidget {
  const _ArtikelFeedShimmer();

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.border,
      highlightColor: AppColors.teal100,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          ...List.generate(
            3,
            (index) => Container(
              margin: const EdgeInsets.only(bottom: AppSpacing.md),
              height: 84,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
