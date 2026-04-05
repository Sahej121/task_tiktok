import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/video_feed_provider.dart';
import '../utils/constants.dart';
import '../models/video_model.dart';

/// Discover screen with search bar, trending hashtags, and video grid.
class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  static const List<String> _trendingTags = [
    '🔥 Trending',
    '#viral',
    '#nature',
    '#fitness',
    '#comedy',
    '#travel',
    '#food',
    '#dance',
    '#tech',
    '#art',
  ];

  static const List<String> _categories = [
    'For You',
    'Music',
    'Comedy',
    'Sports',
    'Entertainment',
    'Dance',
    'Beauty',
    'Gaming',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // ── Search Bar ──
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                child: Container(
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceBright,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (v) => setState(() => _searchQuery = v),
                    style: GoogleFonts.inter(fontSize: 15, color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'Search videos, creators, hashtags…',
                      hintStyle: GoogleFonts.inter(fontSize: 14, color: Colors.white30),
                      prefixIcon: const Icon(Icons.search_rounded, color: Colors.white30, size: 22),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? GestureDetector(
                              onTap: () {
                                _searchController.clear();
                                setState(() => _searchQuery = '');
                              },
                              child: const Icon(Icons.close, color: Colors.white30, size: 18),
                            )
                          : null,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ),
            ),

            // ── Trending Hashtags ──
            SliverToBoxAdapter(
              child: SizedBox(
                height: 38,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  scrollDirection: Axis.horizontal,
                  itemCount: _trendingTags.length,
                  separatorBuilder: (_, i) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final tag = _trendingTags[index];
                    final isFirst = index == 0;
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        gradient: isFirst ? AppColors.primaryGradient : null,
                        color: isFirst ? null : AppColors.surfaceBright,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        tag,
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          fontWeight: isFirst ? FontWeight.w700 : FontWeight.w500,
                          color: Colors.white,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),

            // ── Category Section ──
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
                child: Text(
                  'CATEGORIES',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.5,
                    color: Colors.white38,
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 80,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  scrollDirection: Axis.horizontal,
                  itemCount: _categories.length,
                  separatorBuilder: (_, i) => const SizedBox(width: 10),
                  itemBuilder: (context, index) {
                    return _CategoryCard(label: _categories[index], index: index);
                  },
                ),
              ),
            ),

            // ── Video Grid Header ──
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
                child: Text(
                  'EXPLORE VIDEOS',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.5,
                    color: Colors.white38,
                  ),
                ),
              ),
            ),

            // ── Video Grid ──
            Consumer<VideoFeedProvider>(
              builder: (context, provider, _) {
                final videos = provider.videos;

                if (videos.isEmpty) {
                  return const SliverFillRemaining(
                    child: Center(
                      child: Text(
                        'No videos to explore yet',
                        style: TextStyle(color: Colors.white24, fontSize: 16),
                      ),
                    ),
                  );
                }

                // Filter by search query
                final filtered = _searchQuery.isEmpty
                    ? videos
                    : videos.where((v) {
                        final q = _searchQuery.toLowerCase();
                        return v.username.toLowerCase().contains(q) ||
                            v.caption.toLowerCase().contains(q);
                      }).toList();

                return SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  sliver: SliverGrid(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.72,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final video = filtered[index];
                        return _VideoGridCard(
                          username: video.username,
                          caption: video.caption,
                          likes: video.likes,
                          index: index,
                        );
                      },
                      childCount: filtered.length,
                    ),
                  ),
                );
              },
            ),

            // Bottom padding to clear nav bar
            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final String label;
  final int index;
  const _CategoryCard({required this.label, required this.index});

  static const List<IconData> _icons = [
    Icons.auto_awesome,
    Icons.music_note_rounded,
    Icons.emoji_emotions_rounded,
    Icons.sports_basketball,
    Icons.movie_rounded,
    Icons.directions_run,
    Icons.face_retouching_natural,
    Icons.sports_esports,
  ];

  static const List<List<Color>> _gradients = [
    [Color(0xFFFF2D55), Color(0xFFFF6B8A)],
    [Color(0xFF6C5CE7), Color(0xFFA29BFE)],
    [Color(0xFFFF9F43), Color(0xFFFFD93D)],
    [Color(0xFF00B894), Color(0xFF55EFC4)],
    [Color(0xFF0984E3), Color(0xFF74B9FF)],
    [Color(0xFFE17055), Color(0xFFFAB1A0)],
    [Color(0xFFFD79A8), Color(0xFFFFCCCC)],
    [Color(0xFF00CEC9), Color(0xFF81ECEC)],
  ];

  @override
  Widget build(BuildContext context) {
    final i = index % _gradients.length;
    return Container(
      width: 80,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: _gradients[i],
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(_icons[i], color: Colors.white, size: 28),
          const SizedBox(height: 6),
          Text(
            label,
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _VideoGridCard extends StatelessWidget {
  final String username;
  final String caption;
  final int likes;
  final int index;

  const _VideoGridCard({
    required this.username,
    required this.caption,
    required this.likes,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    // Deterministic gradient per card based on index
    final hue = (index * 47.0) % 360;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            HSLColor.fromAHSL(1, hue, 0.4, 0.18).toColor(),
            HSLColor.fromAHSL(1, (hue + 40) % 360, 0.5, 0.12).toColor(),
          ],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Video thumbnail placeholder with icon
          Center(
            child: Icon(
              Icons.play_circle_outline_rounded,
              size: 44,
              color: Colors.white.withAlpha(50),
            ),
          ),
          // Bottom info
          Positioned(
            left: 10,
            right: 10,
            bottom: 10,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '@$username',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  caption,
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color: Colors.white60,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.favorite, size: 12, color: AppColors.secondary),
                    const SizedBox(width: 4),
                    Text(
                      VideoModel.formatCount(likes),
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Colors.white54,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
