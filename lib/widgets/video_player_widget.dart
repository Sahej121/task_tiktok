import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:video_player/video_player.dart';
import 'package:visibility_detector/visibility_detector.dart';
import '../providers/video_feed_provider.dart';
import 'loading_indicator.dart';

class VideoPlayerWidget extends StatefulWidget {
  final VideoPlayerController? controller;
  final bool isVisible;
  final int index;

  const VideoPlayerWidget({
    super.key,
    required this.controller,
    required this.isVisible,
    required this.index,
  });

  @override
  State<VideoPlayerWidget> createState() => _VideoPlayerWidgetState();
}

class _VideoPlayerWidgetState extends State<VideoPlayerWidget>
    with SingleTickerProviderStateMixin {
  bool _showHeart = false;
  late AnimationController _heartAnimController;
  late Animation<double> _heartScale;
  late Animation<double> _heartOpacity;

  @override
  void initState() {
    super.initState();
    _heartAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _heartScale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.3), weight: 30),
      TweenSequenceItem(tween: Tween(begin: 1.3, end: 1.0), weight: 20),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.0), weight: 50),
    ]).animate(_heartAnimController);
    _heartOpacity = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0), weight: 20),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.0), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0), weight: 30),
    ]).animate(_heartAnimController);

    _heartAnimController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        setState(() => _showHeart = false);
      }
    });
  }

  @override
  void didUpdateWidget(VideoPlayerWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != null && widget.isVisible) {
      widget.controller?.play();
    } else {
      widget.controller?.pause();
    }
  }

  void _handleDoubleTap() {
    final provider = context.read<VideoFeedProvider>();
    final video = provider.videos[widget.index];

    // Only like (never unlike) on double-tap — matches TikTok behavior
    if (!video.isLiked) {
      provider.toggleLike(widget.index);
    }

    setState(() => _showHeart = true);
    _heartAnimController.forward(from: 0.0);
  }

  @override
  void dispose() {
    _heartAnimController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.controller == null || !widget.controller!.value.isInitialized) {
      return const LoadingIndicator();
    }

    return VisibilityDetector(
      key: Key('video_player_${widget.index}'),
      onVisibilityChanged: (info) {
        if (info.visibleFraction > 0.5) {
          widget.controller?.play();
        } else {
          widget.controller?.pause();
        }
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          if (widget.controller!.value.isPlaying) {
            widget.controller?.pause();
          } else {
            widget.controller?.play();
          }
          setState(() {});
        },
        onDoubleTap: _handleDoubleTap,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // ── Video ──
            SizedBox.expand(
              child: FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(
                  width: widget.controller!.value.size.width,
                  height: widget.controller!.value.size.height,
                  child: VideoPlayer(widget.controller!),
                ),
              ),
            ),

            // ── Pause Icon ──
            if (!widget.controller!.value.isPlaying && !_showHeart)
              AnimatedOpacity(
                duration: const Duration(milliseconds: 200),
                opacity: 0.7,
                child: Container(
                  width: 70,
                  height: 70,
                  decoration: BoxDecoration(
                    color: Colors.black.withAlpha(80),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.play_arrow_rounded,
                    size: 44,
                    color: Colors.white,
                  ),
                ),
              ),

            // ── Double-Tap Heart Animation ──
            if (_showHeart)
              AnimatedBuilder(
                animation: _heartAnimController,
                builder: (context, child) {
                  return Opacity(
                    opacity: _heartOpacity.value,
                    child: Transform.scale(
                      scale: _heartScale.value,
                      child: const Icon(
                        Icons.favorite,
                        size: 100,
                        color: Colors.white,
                        shadows: [
                          Shadow(
                            blurRadius: 40,
                            color: Colors.pinkAccent,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
