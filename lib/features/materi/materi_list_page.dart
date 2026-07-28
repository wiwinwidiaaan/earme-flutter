import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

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
      appBar: AppBar(title: Text('Materi', style: AppText.h2)),
      body: AsyncView<List<MaterialItem>>(
        future: () => EarmeApi.instance.getMaterials(),
        isEmpty: (data) => data.isEmpty,
        emptyMessage: 'Belum ada materi.',
        builder: (context, materials) {
          return ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.md),
            itemCount: materials.length,
            separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
            itemBuilder: (context, index) {
              final m = materials[index];
              return Material(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.md),
                child: InkWell(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  onTap: () => Get.to(() => MateriDetailPage(material: m)),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: Border.all(color: AppColors.border),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (m.imageUrl != null)
                          AspectRatio(
                            aspectRatio: 16 / 9,
                            child: CachedNetworkImage(imageUrl: m.imageUrl!, fit: BoxFit.cover),
                          ),
                        Padding(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(m.title, style: AppText.h2),
                              const SizedBox(height: 4),
                              Text(
                                m.content,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: AppText.bodyMuted,
                              ),
                            ],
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
