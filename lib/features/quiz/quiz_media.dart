import 'package:cached_network_image/cached_network_image.dart';
import 'package:chewie/chewie.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../../core/app_theme.dart';
import '../../models/quiz_question.dart';

/// Renders a quiz question's media (image or video) inside a fixed
/// 4:3 box. Owns its own VideoPlayerController/ChewieController
/// lifecycle so QuizPlayPage doesn't need to know which type it got —
/// it just does `QuizMediaView(question: question)`.
///
/// IMPORTANT: this widget's State is kept alive across questions (see
/// QuizPlayPage — it's placed outside the per-question rekeyed subtree)
/// so question changes go through [didUpdateWidget], not
/// dispose()+initState(). That lets [_swapVideo] wait for any in-flight
/// initialize() to settle before disposing the old controller —
/// disposing mid-initialize can leave the native decoder stuck on some
/// devices/emulators, breaking playback for the rest of the app session.
class QuizMediaView extends StatefulWidget {
  final QuizQuestion question;
  const QuizMediaView({super.key, required this.question});

  @override
  State<QuizMediaView> createState() => _QuizMediaViewState();
}

class _QuizMediaViewState extends State<QuizMediaView> {
  VideoPlayerController? _videoController;
  ChewieController? _chewieController;
  bool _videoFailed = false;
  Future<void>? _pendingInit;
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    _maybeInitVideo();
  }

  @override
  void didUpdateWidget(covariant QuizMediaView oldWidget) {
    super.didUpdateWidget(oldWidget);
    // New question — swap the video out (safely, see _swapVideo).
    if (oldWidget.question.id != widget.question.id) {
      _swapVideo();
    }
  }

  void _maybeInitVideo() {
    final q = widget.question;
    if (q.mediaType == QuizMediaType.video && q.mediaUrl != null) {
      _initVideo(q.mediaUrl!);
    } else {
      setState(() => _videoFailed = false);
    }
  }

  Future<void> _swapVideo() async {
    final myGeneration = ++_generation;
    final oldChewie = _chewieController;
    final oldController = _videoController;
    final oldPendingInit = _pendingInit;

    setState(() {
      _videoController = null;
      _chewieController = null;
      _videoFailed = false;
    });

    // Wait for the previous controller's initialize() (if it's still
    // in-flight) to finish before disposing it.
    if (oldPendingInit != null) {
      await oldPendingInit.catchError((_) {});
    }
    oldChewie?.dispose();
    await oldController?.dispose();

    // Bail out if another question change happened while we were
    // waiting, or the widget got unmounted in the meantime.
    if (!mounted || myGeneration != _generation) return;
    _maybeInitVideo();
  }

  void _initVideo(String url) {
    final controller = VideoPlayerController.networkUrl(Uri.parse(url));
    _videoController = controller;
    final myGeneration = _generation;
    _pendingInit = controller.initialize().then((_) {
      if (!mounted ||
          _generation != myGeneration ||
          _videoController != controller) return;
      setState(() {
        _chewieController = ChewieController(
          videoPlayerController: controller,
          autoPlay: true,
          looping: true,
          showControls: true,
          aspectRatio: controller.value.aspectRatio == 0
              ? 4 / 3
              : controller.value.aspectRatio,
        );
      });
    }).catchError((_) {
      if (!mounted ||
          _generation != myGeneration ||
          _videoController != controller) return;
      setState(() => _videoFailed = true);
    });
  }

  @override
  void dispose() {
    // Final teardown when the quiz page itself is closed. State.dispose()
    // must stay synchronous, so this one case can't wait for a pending
    // initialize() the way _swapVideo does — but it only fires once per
    // quiz session (not once per question), so the risk is far lower.
    _chewieController?.dispose();
    _videoController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final question = widget.question;
    if (question.mediaUrl == null) return const SizedBox.shrink();

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: AspectRatio(
        aspectRatio: 4 / 3,
        child: question.mediaType == QuizMediaType.video
            ? _buildVideo()
            : CachedNetworkImage(
                imageUrl: question.mediaUrl!,
                fit: BoxFit.cover,
                errorWidget: (_, __, ___) => _fallback(Icons.image_rounded),
              ),
      ),
    );
  }

  Widget _buildVideo() {
    if (_videoFailed) return _fallback(Icons.videocam_off_rounded);
    if (_chewieController == null) {
      return Container(
        color: AppColors.border,
        alignment: Alignment.center,
        child: const CircularProgressIndicator(),
      );
    }
    return Chewie(controller: _chewieController!);
  }

  Widget _fallback(IconData icon) {
    return Container(
      decoration: const BoxDecoration(gradient: AppColors.heroGradient),
      alignment: Alignment.center,
      child: Icon(icon, color: Colors.white, size: 40),
    );
  }
}
