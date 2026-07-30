import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../models/material_item.dart';

/// Shows one material in its place within the full learning sequence,
/// with a progress bar and next/previous controls — the `materials` list
/// and `initialIndex` are passed in from MateriListPage so stepping
/// through doesn't need extra API calls.
class MateriDetailPage extends StatefulWidget {
  final List<MaterialItem> materials;
  final int initialIndex;

  const MateriDetailPage({
    super.key,
    required this.materials,
    required this.initialIndex,
  });

  @override
  State<MateriDetailPage> createState() => _MateriDetailPageState();
}

class _MateriDetailPageState extends State<MateriDetailPage> {
  late int _index;
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex;
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  MaterialItem get _material => widget.materials[_index];
  bool get _hasPrev => _index > 0;
  bool get _hasNext => _index < widget.materials.length - 1;

  void _go(int newIndex) {
    setState(() => _index = newIndex);
    _scrollController.jumpTo(0);
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.materials.length;
    final progress = (_index + 1) / total;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md, AppSpacing.sm, AppSpacing.md, 0),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back_rounded),
                  ),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 6,
                        backgroundColor: AppColors.border,
                        color: AppColors.teal500,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text('${_index + 1}/$total', style: AppText.caption),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                controller: _scrollController,
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      child: AspectRatio(
                        aspectRatio: 16 / 9,
                        child: _material.imageUrl != null
                            ? CachedNetworkImage(
                                imageUrl: _material.imageUrl!,
                                fit: BoxFit.cover,
                                errorWidget: (_, __, ___) => _imageFallback(),
                              )
                            : _imageFallback(),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(_material.title, style: AppText.display),
                    const SizedBox(height: AppSpacing.md),
                    Text(_material.content,
                        style: AppText.body.copyWith(height: 1.7)),
                    const SizedBox(height: AppSpacing.xl),
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.surface,
                border: const Border(top: BorderSide(color: AppColors.border)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _hasPrev ? () => _go(_index - 1) : null,
                      icon: const Icon(Icons.arrow_back_rounded, size: 18),
                      label: const Text('Sebelumnya'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _hasNext
                          ? () => _go(_index + 1)
                          : () => Navigator.of(context).pop(),
                      icon: Icon(
                        _hasNext
                            ? Icons.arrow_forward_rounded
                            : Icons.check_rounded,
                        size: 18,
                      ),
                      label: Text(_hasNext ? 'Selanjutnya' : 'Selesai'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _imageFallback() {
    return Container(
      decoration: const BoxDecoration(gradient: AppColors.heroGradient),
      alignment: Alignment.center,
      child: const Icon(Icons.menu_book_rounded, color: Colors.white, size: 56),
    );
  }
}
