import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';

import '../../core/app_theme.dart';
import '../../models/material_item.dart';
import '../../services/earme_api.dart';
import '../../widgets/async_view.dart';
import 'materi_detail_page.dart';

class MateriListPage extends StatelessWidget {
  const MateriListPage({super.key});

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
              title: Text('Materi',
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
                    'Belajar bahasa isyarat langkah demi langkah',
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
              child: AsyncView<List<MaterialItem>>(
                future: () => EarmeApi.instance.getMaterials(),
                isEmpty: (data) => data.isEmpty,
                emptyMessage: 'Belum ada materi.',
                loadingBuilder: (context) => const _MateriTimelineShimmer(),
                builder: (context, materials) {
                  final sorted = [...materials]
                    ..sort((a, b) => a.order.compareTo(b.order));
                  return _MateriTimeline(materials: sorted);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MateriTimeline extends StatelessWidget {
  final List<MaterialItem> materials;
  const _MateriTimeline({required this.materials});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(materials.length, (index) {
        final isLast = index == materials.length - 1;
        return _MateriStep(
          material: materials[index],
          stepNumber: index + 1,
          isLast: isLast,
          onTap: () => Get.to(() => MateriDetailPage(
                materials: materials,
                initialIndex: index,
              )),
        )
            .animate()
            .fadeIn(duration: 300.ms, delay: (60 * index).ms)
            .slideY(begin: 0.06, end: 0);
      }),
    );
  }
}

class _MateriStep extends StatelessWidget {
  final MaterialItem material;
  final int stepNumber;
  final bool isLast;
  final VoidCallback onTap;

  const _MateriStep({
    required this.material,
    required this.stepNumber,
    required this.isLast,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: AppColors.teal500,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '$stepNumber',
                  style: AppText.label.copyWith(color: Colors.white),
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    color: AppColors.border,
                  ),
                ),
            ],
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: Material(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.md),
                child: InkWell(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  onTap: onTap,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: Border.all(color: AppColors.border),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Row(
                      children: [
                        ClipRRect(
                          child: SizedBox(
                            width: 88,
                            height: 88,
                            child: material.imageUrl != null
                                ? CachedNetworkImage(
                                    imageUrl: material.imageUrl!,
                                    fit: BoxFit.cover,
                                    errorWidget: (_, __, ___) => _fallback(),
                                  )
                                : _fallback(),
                          ),
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(AppSpacing.sm),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(material.title,
                                    style: AppText.h2.copyWith(fontSize: 15),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis),
                                const SizedBox(height: 4),
                                Text(
                                  material.content,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppText.bodyMuted,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.only(right: AppSpacing.sm),
                          child: Icon(Icons.chevron_right_rounded,
                              color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _fallback() {
    return Container(
      color: AppColors.teal100,
      alignment: Alignment.center,
      child: const Icon(Icons.menu_book_rounded, color: AppColors.teal700),
    );
  }
}

class _MateriTimelineShimmer extends StatelessWidget {
  const _MateriTimelineShimmer();

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.border,
      highlightColor: AppColors.teal100,
      child: Column(
        children: List.generate(
          4,
          (index) => Container(
            margin: const EdgeInsets.only(bottom: AppSpacing.md),
            height: 88,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
          ),
        ),
      ),
    );
  }
}
