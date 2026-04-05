import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/video_feed_provider.dart';
import '../widgets/video_player_widget.dart';
import '../widgets/video_overlay.dart';
import '../widgets/loading_indicator.dart';
import '../utils/constants.dart';

class VideoFeedScreen extends StatefulWidget {
  const VideoFeedScreen({super.key});

  @override
  State<VideoFeedScreen> createState() => _VideoFeedScreenState();
}

class _VideoFeedScreenState extends State<VideoFeedScreen> {
  final PageController _pageController = PageController();
  bool _isForYou = true; // Toggle between Following and For You

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<VideoFeedProvider>().init();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Consumer<VideoFeedProvider>(
            builder: (context, provider, child) {
              if (provider.videos.isEmpty && provider.isLoading) {
                return const LoadingIndicator();
              }

              // Following tab → empty state; For You tab → all videos
              if (!_isForYou) {
                return _buildFollowingEmptyState();
              }

              if (provider.videos.isEmpty && !provider.isLoading) {
                return const Center(
                  child: Text(
                    'No videos found',
                    style: TextStyle(color: Colors.white),
                  ),
                );
              }

              return PageView.builder(
                controller: _pageController,
                scrollDirection: Axis.vertical,
                onPageChanged: provider.onPageChanged,
                itemCount: provider.videos.length,
                itemBuilder: (context, index) {
                  final video = provider.videos[index];
                  final controller = provider.getController(index);

                  return Stack(
                    fit: StackFit.expand,
                    children: [
                      VideoPlayerWidget(
                        controller: controller,
                        isVisible: index == provider.currentIndex,
                        index: index,
                      ),
                      VideoOverlay(
                        video: video,
                        index: index,
                      ),
                    ],
                  );
                },
              );
            },
          ),
          
          // ── Top Navigation (Following | For You) ──
          Positioned(
            top: MediaQuery.of(context).padding.top + 16,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _TopNavItem(
                  title: 'FOLLOWING',
                  isSelected: !_isForYou,
                  onTap: () => setState(() => _isForYou = false),
                ),
                const SizedBox(width: 20),
                _TopNavItem(
                  title: 'FOR YOU',
                  isSelected: _isForYou,
                  onTap: () => setState(() => _isForYou = true),
                ),
              ],
            ),
          ),
          
          // ── Top Right Live/Search Icons ──
          Positioned(
            top: MediaQuery.of(context).padding.top + 16,
            right: 20,
            child: const Row(
              children: [
                Icon(Icons.live_tv_rounded, color: Colors.white, size: 28),
                SizedBox(width: 15),
                Icon(Icons.search_rounded, color: Colors.white, size: 28),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFollowingEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 48),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.people_outline_rounded,
              size: 72,
              color: Colors.white.withAlpha(30),
            ),
            const SizedBox(height: 20),
            Text(
              'Follow creators\nto see their content here',
              textAlign: TextAlign.center,
              style: AppTextStyles.handle.copyWith(
                fontSize: 18,
                color: Colors.white24,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 24),
            GestureDetector(
              onTap: () => setState(() => _isForYou = true),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Text(
                  'Explore For You',
                  style: AppTextStyles.actionLabel.copyWith(fontSize: 14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }
}

class _TopNavItem extends StatelessWidget {
  final String title;
  final bool isSelected;
  final VoidCallback onTap;

  const _TopNavItem({
    required this.title,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            style: AppTextStyles.handle.copyWith(
              fontSize: 16,
              color: isSelected ? Colors.white : Colors.white60,
              fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
            ),
          ),
          if (isSelected)
            Container(
              margin: const EdgeInsets.only(top: 4),
              width: 20,
              height: 3,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
        ],
      ),
    );
  }
}
