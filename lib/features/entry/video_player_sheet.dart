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
  VideoPlayerController? _videoController;
  ChewieController? _chewieController;
  String? _error;
  bool _restarting = false;

  @override
  void initState() {
    super.initState();
    _startVideo();
  }

  void _startVideo() {
    final controller =
        VideoPlayerController.networkUrl(Uri.parse(widget.entry.videoUrl));
    _videoController = controller;
    controller.addListener(_onVideoValueChanged);
    controller.initialize().then((_) {
      if (!mounted || _videoController != controller) return;
      setState(() {
        _error = null;
        _chewieController = ChewieController(
          videoPlayerController: controller,
          autoPlay: true,
          // Native looping — smooth, no visible reload. We only fall back
          // to a full rebuild (see _onVideoValueChanged) when the decoder
          // actually errors out, not on every ordinary loop cycle.
          looping: true,
          aspectRatio: controller.value.aspectRatio == 0
              ? 9 / 16
              : controller.value.aspectRatio,
          materialProgressColors: ChewieProgressColors(
            playedColor: AppColors.clay,
            handleColor: AppColors.clay,
            bufferedColor: AppColors.teal100,
          ),
        );
      });
    }).catchError((e) {
      if (!mounted || _videoController != controller) return;
      setState(() => _error = 'Video tidak dapat dimuat.');
    });
  }

  /// Watches only for an actual mid-playback decoder error — the flaky
  /// emulator codec occasionally throws one, and left alone Chewie just
  /// shows a stuck error icon forever. When that happens (and only then)
  /// we fully tear down and recreate the controller from scratch, since a
  /// fresh initialize() recovers far more reliably than trying to resume
  /// the same broken native decoder. Ordinary end-of-video looping is left
  /// to video_player/Chewie's own native loop, which is smooth and doesn't
  /// need this — rebuilding on every loop is what caused the flicker.
  void _onVideoValueChanged() {
    if (_restarting) return;
    final controller = _videoController;
    if (controller == null) return;
    if (controller.value.hasError) {
      _restartVideo();
    }
  }

  Future<void> _restartVideo() async {
    if (_restarting) return;
    _restarting = true;

    final oldController = _videoController;
    final oldChewie = _chewieController;
    oldController?.removeListener(_onVideoValueChanged);

    if (mounted) {
      setState(() => _chewieController = null);
    }

    oldChewie?.dispose();
    await oldController?.dispose();

    _restarting = false;
    if (!mounted) return;
    _startVideo();
  }

  @override
  void dispose() {
    _videoController?.removeListener(_onVideoValueChanged);
    _chewieController?.dispose();
    _videoController?.dispose();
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
            borderRadius:
                BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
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
              if (widget.entry.description != null &&
                  widget.entry.description!.isNotEmpty) ...[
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
