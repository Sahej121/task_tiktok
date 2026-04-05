import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/video_model.dart';
import '../providers/video_feed_provider.dart';
import '../utils/constants.dart';
import 'comment_sheet.dart';

class VideoOverlay extends StatelessWidget {
  final VideoModel video;
  final int index;

  const VideoOverlay({
    super.key,
    required this.video,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Cinematic Scrim Overlay (Bottom-weighted)
        Positioned.fill(
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: AppColors.scrimGradient,
              ),
            ),
          ),
        ),
        
        // ── Bottom Left: Editorial Info ──
        Positioned(
          left: AppConstants.spacingLeft,
          right: 80,
          bottom: 110,
          child: IgnorePointer(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '@${video.username}',
                  style: AppTextStyles.handle,
                ),
                const SizedBox(height: 12),
                Text(
                  video.caption,
                  style: AppTextStyles.body,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 16),
                // Rotating Audio Link
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(20),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.music_note, size: 14, color: Colors.white),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'ORIGINAL AUDIO • ${video.username.toUpperCase()}',
                          style: AppTextStyles.metadata,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        // ── Right Side: Social Action Buttons ──
        Positioned(
          right: 12,
          bottom: 140,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Profile Avatar Orb
              _buildProfileOrb(),
              const SizedBox(height: 20),
              
              // Like Button
              _OrbButton(
                icon: video.isLiked ? Icons.favorite : Icons.favorite_border,
                label: VideoModel.formatCount(video.likes),
                color: video.isLiked ? AppColors.secondary : Colors.white,
                onTap: () => context.read<VideoFeedProvider>().toggleLike(index),
              ),
              // Comment Button — now opens the comment sheet
              _OrbButton(
                icon: Icons.chat_bubble_rounded,
                label: VideoModel.formatCount(video.comments),
                onTap: () => CommentSheet.show(context, video),
              ),
              // Share Button
              _OrbButton(
                icon: Icons.ios_share_rounded,
                label: VideoModel.formatCount(video.shares),
                onTap: () => context.read<VideoFeedProvider>().incrementShare(index),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildProfileOrb() {
    return AppGlass.blur(
      child: Container(
        width: AppConstants.orbSize,
        height: AppConstants.orbSize,
        padding: const EdgeInsets.all(2),
        child: CircleAvatar(
          backgroundColor: AppColors.surfaceBright,
          child: const Icon(Icons.person, color: Colors.white, size: 22),
        ),
      ),
    );
  }
}

class _OrbButton extends StatefulWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final Color color;

  const _OrbButton({
    required this.icon,
    required this.label,
    this.onTap,
    this.color = Colors.white,
  });

  @override
  State<_OrbButton> createState() => _OrbButtonState();
}

class _OrbButtonState extends State<_OrbButton>
    with SingleTickerProviderStateMixin {
  double _scale = 1.0;

  void _onTapDown(TapDownDetails _) => setState(() => _scale = 0.85);
  void _onTapUp(TapUpDetails _) => setState(() => _scale = 1.0);
  void _onTapCancel() => setState(() => _scale = 1.0);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        children: [
          GestureDetector(
            onTapDown: _onTapDown,
            onTapUp: _onTapUp,
            onTapCancel: _onTapCancel,
            onTap: widget.onTap,
            child: AnimatedScale(
              duration: const Duration(milliseconds: 150),
              scale: _scale,
              child: AppGlass.blur(
                opacity: 0.5,
                child: Container(
                  width: AppConstants.orbSize,
                  height: AppConstants.orbSize,
                  alignment: Alignment.center,
                  child: Icon(widget.icon, size: 30, color: widget.color),
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            widget.label,
            style: AppTextStyles.actionLabel,
          ),
        ],
      ),
    );
  }
}
