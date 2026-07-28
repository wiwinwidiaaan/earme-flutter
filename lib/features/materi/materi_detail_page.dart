import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../models/material_item.dart';

class MateriDetailPage extends StatelessWidget {
  final MaterialItem material;
  const MateriDetailPage({super.key, required this.material});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: material.imageUrl != null ? 220 : 0,
            backgroundColor: AppColors.surface,
            flexibleSpace: material.imageUrl != null
                ? FlexibleSpaceBar(
                    background: CachedNetworkImage(imageUrl: material.imageUrl!, fit: BoxFit.cover),
                  )
                : null,
          ),
          SliverPadding(
            padding: const EdgeInsets.all(AppSpacing.md),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                Text(material.title, style: AppText.display),
                const SizedBox(height: AppSpacing.md),
                Text(material.content, style: AppText.body),
                const SizedBox(height: AppSpacing.xl),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}
