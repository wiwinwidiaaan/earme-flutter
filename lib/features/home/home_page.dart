import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';

import '../../core/app_theme.dart';
import '../../models/article.dart';
import '../../models/category.dart';
import '../../services/earme_api.dart';
import '../artikel/artikel_detail_page.dart';
import '../artikel/artikel_list_page.dart';
import '../category/category_list_page.dart';
import '../materi/materi_list_page.dart';
import '../quiz/quiz_intro_page.dart';
import '../search/global_search_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<_HomeData> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<_HomeData> _load() async {
    final results = await Future.wait([
      EarmeApi.instance.getCategories(section: 'direktori'),
      EarmeApi.instance.getCategories(section: 'kategori'),
      EarmeApi.instance.getArticles(),
    ]);
    final direktori = results[0] as List<Category>;
    final kategori = results[1] as List<Category>;
    final articles = results[2] as List<Article>;

    final entryCount = [...direktori, ...kategori]
        .fold<int>(0, (sum, c) => sum + (c.entriesCount ?? 0));

    return _HomeData(
      entryCount: entryCount,
      categoryCount: direktori.length + kategori.length,
      articles: articles.take(3).toList(),
    );
  }

  Future<void> _refresh() async {
    final next = _load();
    setState(() => _future = next);
    await next;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: RefreshIndicator(
        color: AppColors.clay,
        onRefresh: _refresh,
        child: FutureBuilder<_HomeData>(
          future: _future,
          builder: (context, snapshot) {
            final data = snapshot.data;
            return CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(child: _Hero(data: data)),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.xl,
                    AppSpacing.md,
                    AppSpacing.xl,
                  ),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      Text('Jelajahi', style: AppText.h1),
                      const SizedBox(height: AppSpacing.md),
                      const _BentoMenu(),
                      const SizedBox(height: AppSpacing.xl),
                      _ArticlePreviewSection(articles: data?.articles),
                    ]),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _HomeData {
  final int entryCount;
  final int categoryCount;
  final List<Article> articles;

  _HomeData(
      {required this.entryCount,
      required this.categoryCount,
      required this.articles});
}

String _greeting() {
  final hour = DateTime.now().hour;
  if (hour < 10) return 'Selamat pagi';
  if (hour < 15) return 'Selamat siang';
  if (hour < 18) return 'Selamat sore';
  return 'Selamat malam';
}

class _Hero extends StatelessWidget {
  final _HomeData? data;
  const _Hero({required this.data});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.md, 56, AppSpacing.md, AppSpacing.xxl),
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
                child:
                    const Icon(Icons.front_hand_rounded, color: Colors.white),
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
            _greeting(),
            style: AppText.body.copyWith(color: Colors.white.withOpacity(0.85)),
          ).animate().fadeIn(duration: 400.ms),
          const SizedBox(height: 4),
          Text(
            'Kamus Bahasa\nIsyarat Indonesia',
            style: AppText.display.copyWith(color: Colors.white),
          ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.15, end: 0),
          const SizedBox(height: AppSpacing.lg),
          _SearchBar(),
          const SizedBox(height: AppSpacing.lg),
          _StatsRow(data: data),
        ],
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(AppRadius.pill),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.pill),
        onTap: () => Get.to(() => const GlobalSearchPage()),
        child: Padding(
          padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md, vertical: 14),
          child: Row(
            children: [
              const Icon(Icons.search_rounded, color: AppColors.textSecondary),
              const SizedBox(width: AppSpacing.sm),
              Text('Cari kosakata isyarat...', style: AppText.bodyMuted),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(duration: 500.ms, delay: 100.ms);
  }
}

class _StatsRow extends StatelessWidget {
  final _HomeData? data;
  const _StatsRow({required this.data});

  @override
  Widget build(BuildContext context) {
    final entryCount = data?.entryCount;
    final categoryCount = data?.categoryCount;
    return Row(
      children: [
        _StatChip(
          icon: Icons.menu_book_rounded,
          value: entryCount == null ? '—' : '$entryCount',
          label: 'Kosakata',
        ),
        const SizedBox(width: AppSpacing.md),
        _StatChip(
          icon: Icons.category_rounded,
          value: categoryCount == null ? '—' : '$categoryCount',
          label: 'Kategori',
        ),
      ],
    ).animate().fadeIn(duration: 500.ms, delay: 150.ms);
  }
}

class _StatChip extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  const _StatChip(
      {required this.icon, required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md, vertical: AppSpacing.sm),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.12),
          borderRadius: BorderRadius.circular(AppRadius.sm),
          border: Border.all(color: Colors.white.withOpacity(0.18)),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(width: AppSpacing.sm),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: AppText.h2.copyWith(color: Colors.white, fontSize: 16),
                ),
                Text(label,
                    style: AppText.caption
                        .copyWith(color: Colors.white.withOpacity(0.75))),
              ],
            ),
          ],
        ),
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

/// An asymmetric "bento box" layout: one wide featured card up top
/// (Direktori — the core of the dictionary) plus a 2x2 grid below it,
/// instead of five evenly-sized tiles.
class _BentoMenu extends StatelessWidget {
  const _BentoMenu();

  @override
  Widget build(BuildContext context) {
    final featured = _MenuItem(
      title: 'Direktori',
      subtitle: 'Telusuri kata tanya & kata benda dalam bahasa isyarat',
      icon: Icons.menu_book_rounded,
      color: AppColors.teal500,
      onTap: () => Get.to(() =>
          const CategoryListPage(section: 'direktori', title: 'Direktori')),
    );

    final grid = [
      _MenuItem(
        title: 'Kategori',
        subtitle: 'Abjad, angka, ekspresi',
        icon: Icons.category_rounded,
        color: AppColors.clay,
        onTap: () => Get.to(() =>
            const CategoryListPage(section: 'kategori', title: 'Kategori')),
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

    return Column(
      children: [
        _FeaturedCard(item: featured)
            .animate()
            .fadeIn(duration: 350.ms)
            .slideY(begin: 0.1, end: 0),
        const SizedBox(height: AppSpacing.md),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: grid.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: AppSpacing.md,
            crossAxisSpacing: AppSpacing.md,
            childAspectRatio: 1.05,
          ),
          itemBuilder: (context, index) {
            final item = grid[index];
            return _MenuCard(item: item)
                .animate()
                .fadeIn(duration: 350.ms, delay: (80 * (index + 1)).ms)
                .slideY(begin: 0.1, end: 0);
          },
        ),
      ],
    );
  }
}

class _FeaturedCard extends StatelessWidget {
  final _MenuItem item;
  const _FeaturedCard({required this.item});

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
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [item.color.withOpacity(0.10), AppColors.surface],
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: item.color.withOpacity(0.14),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Icon(item.icon, color: item.color, size: 28),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.title, style: AppText.h2),
                    const SizedBox(height: 2),
                    Text(item.subtitle, style: AppText.caption),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              const Icon(Icons.chevron_right_rounded,
                  color: AppColors.textSecondary),
            ],
          ),
        ),
      ),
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

/// Latest-articles teaser on the home page. Falls back to a themed
/// gradient + icon whenever an article has no photo yet (or the photo
/// fails to load), so the section still looks intentional before real
/// photos are uploaded via the admin dashboard.
class _ArticlePreviewSection extends StatelessWidget {
  final List<Article>? articles;
  const _ArticlePreviewSection({required this.articles});

  @override
  Widget build(BuildContext context) {
    if (articles == null) {
      return const SizedBox(
          height: 180,
          child:
              Center(child: CircularProgressIndicator(color: AppColors.clay)));
    }
    if (articles!.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Artikel Terbaru', style: AppText.h1),
            TextButton(
              onPressed: () => Get.to(() => const ArtikelListPage()),
              child: const Text('Lihat semua'),
            ),
          ],
        ),
        SizedBox(
          height: 200,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: articles!.length,
            separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.md),
            itemBuilder: (context, index) {
              final article = articles![index];
              return _ArticlePreviewCard(article: article)
                  .animate()
                  .fadeIn(duration: 350.ms, delay: (80 * index).ms)
                  .slideX(begin: 0.08, end: 0);
            },
          ),
        ),
      ],
    );
  }
}

class _ArticlePreviewCard extends StatelessWidget {
  final Article article;
  const _ArticlePreviewCard({required this.article});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 220,
      child: Material(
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
                          errorWidget: (_, __, ___) =>
                              const _ArticleImageFallback(),
                        )
                      : const _ArticleImageFallback(),
                ),
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  child: Text(
                    article.title,
                    style: AppText.body.copyWith(fontWeight: FontWeight.w600),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ArticleImageFallback extends StatelessWidget {
  const _ArticleImageFallback();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: AppColors.heroGradient),
      alignment: Alignment.center,
      child: const Icon(Icons.article_rounded, color: Colors.white, size: 32),
    );
  }
}
