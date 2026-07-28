import 'package:chewie/chewie.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../../core/app_theme.dart';
import '../../models/dictionary_entry.dart';

class VideoPlayerSheet extends StatefulWidget {
  final DictionaryEntry entry;
  const VideoPlayerSheet({super.key, required this.entry});

  @override
  State<VideoPlayerSheet> createState() => _VideoPlayerSheetState();
}

class _VideoPlayerSheetState extends State<VideoPlayerSheet> {
  late final VideoPlayerController _videoController;
  ChewieController? _chewieController;
  String? _error;

  @override
  void initState() {
    super.initState();
    _videoController = VideoPlayerController.networkUrl(Uri.parse(widget.entry.videoUrl));
    _videoController.initialize().then((_) {
      if (!mounted) return;
      setState(() {
        _chewieController = ChewieController(
          videoPlayerController: _videoController,
          autoPlay: true,
          looping: true,
          aspectRatio: _videoController.value.aspectRatio == 0
              ? 9 / 16
              : _videoController.value.aspectRatio,
          materialProgressColors: ChewieProgressColors(
            playedColor: AppColors.clay,
            handleColor: AppColors.clay,
            bufferedColor: AppColors.teal100,
          ),
        );
      });
    }).catchError((e) {
      if (!mounted) return;
      setState(() => _error = 'Video tidak dapat dimuat.');
    });
  }

  @override
  void dispose() {
    _chewieController?.dispose();
    _videoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.72,
      minChildSize: 0.4,
      maxChildSize: 0.92,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
          ),
          child: ListView(
            controller: scrollController,
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                ),
              ),
              Text(widget.entry.term, style: AppText.h1),
              const SizedBox(height: AppSpacing.md),
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.md),
                child: AspectRatio(
                  aspectRatio: 9 / 16,
                  child: _buildPlayer(),
                ),
              ),
              if (widget.entry.description != null && widget.entry.description!.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.md),
                Text(widget.entry.description!, style: AppText.body),
              ],
              const SizedBox(height: AppSpacing.lg),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPlayer() {
    if (_error != null) {
      return Container(
        color: AppColors.bg,
        alignment: Alignment.center,
        child: Text(_error!, style: AppText.bodyMuted),
      );
    }
    if (_chewieController == null) {
      return Container(
        color: AppColors.bg,
        alignment: Alignment.center,
        child: const CircularProgressIndicator(color: AppColors.clay),
      );
    }
    return Chewie(controller: _chewieController!);
  }
}
