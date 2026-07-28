import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/app_theme.dart';
import '../../models/article.dart';
import '../../services/earme_api.dart';
import '../../widgets/async_view.dart';
import 'artikel_detail_page.dart';

class ArtikelListPage extends StatelessWidget {
  const ArtikelListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Artikel', style: AppText.h2)),
      body: AsyncView<List<Article>>(
        future: () => EarmeApi.instance.getArticles(),
        isEmpty: (data) => data.isEmpty,
        emptyMessage: 'Belum ada artikel.',
        builder: (context, articles) {
          return ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.md),
            itemCount: articles.length,
            separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
            itemBuilder: (context, index) {
              final a = articles[index];
              return Material(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.md),
                child: InkWell(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  onTap: () => Get.to(() => ArtikelDetailPage(article: a)),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: Border.all(color: AppColors.border),
                    ),
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                          child: a.imageUrl != null
                              ? CachedNetworkImage(
                                  imageUrl: a.imageUrl!,
                                  width: 72,
                                  height: 72,
                                  fit: BoxFit.cover,
                                )
                              : Container(
                                  width: 72,
                                  height: 72,
                                  color: AppColors.teal100,
                                  child: const Icon(Icons.article_rounded, color: AppColors.teal700),
                                ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Text(
                            a.title,
                            style: AppText.body.copyWith(fontWeight: FontWeight.w600),
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
