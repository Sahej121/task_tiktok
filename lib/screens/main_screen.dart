import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'video_feed_screen.dart';
import 'discover_screen.dart';
import 'inbox_screen.dart';
import 'profile_screen.dart';
import '../utils/constants.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  // 4 actual screens — the "Create" button is an action, not a tab
  final List<Widget> _screens = const [
    VideoFeedScreen(),
    DiscoverScreen(),
    InboxScreen(),
    ProfileScreen(),
  ];

  /// Maps tap index (0–4) to screen index (0–3), skipping the center Create button.
  void _onTabTapped(int tapIndex) {
    if (tapIndex == 2) {
      // Center button → "Coming Soon" dialog
      _showComingSoonDialog();
      return;
    }
    // Map: 0→0, 1→1, 3→2, 4→3
    final screenIndex = tapIndex > 2 ? tapIndex - 1 : tapIndex;
    setState(() => _selectedIndex = screenIndex);
  }

  void _showComingSoonDialog() {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: const Color(0xFF1E1E1E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppColors.primaryGradient,
                ),
                child: const Icon(Icons.videocam_rounded, color: Colors.white, size: 32),
              ),
              const SizedBox(height: 20),
              Text(
                'Create Video',
                style: GoogleFonts.inter(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Video recording & upload is coming soon! Stay tuned for updates.',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: Colors.white54,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(ctx),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.secondary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Got it!',
                    style: GoogleFonts.inter(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Converts screen index (0–3) back to tap index (0–4) for the nav bar highlight.
  int get _navBarHighlightIndex {
    if (_selectedIndex >= 2) return _selectedIndex + 1;
    return _selectedIndex;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          IndexedStack(
            index: _selectedIndex,
            children: _screens,
          ),

          // ── Custom Bottom Navigation Bar ──
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    Colors.black.withAlpha(230),
                    Colors.black.withAlpha(180),
                    Colors.black.withAlpha(0),
                  ],
                  stops: const [0.0, 0.6, 1.0],
                ),
              ),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.only(top: 8, bottom: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _NavItem(
                        icon: Icons.home_filled,
                        label: 'HOME',
                        isSelected: _navBarHighlightIndex == 0,
                        onTap: () => _onTabTapped(0),
                      ),
                      _NavItem(
                        icon: Icons.explore_outlined,
                        label: 'DISCOVER',
                        isSelected: _navBarHighlightIndex == 1,
                        onTap: () => _onTabTapped(1),
                      ),
                      // ── Center Create Button ──
                      GestureDetector(
                        onTap: () => _onTabTapped(2),
                        child: Container(
                          width: 48,
                          height: 30,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            gradient: const LinearGradient(
                              colors: [Colors.cyanAccent, Colors.pinkAccent],
                            ),
                          ),
                          child: const Icon(Icons.add, color: Colors.black, size: 22),
                        ),
                      ),
                      _NavItem(
                        icon: Icons.mail_outline_rounded,
                        label: 'INBOX',
                        isSelected: _navBarHighlightIndex == 3,
                        onTap: () => _onTabTapped(3),
                      ),
                      _NavItem(
                        icon: Icons.person_outline_rounded,
                        label: 'PROFILE',
                        isSelected: _navBarHighlightIndex == 4,
                        onTap: () => _onTabTapped(4),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        width: 60,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 26,
              color: isSelected ? AppColors.secondary : Colors.white,
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                color: isSelected ? AppColors.secondary : Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
