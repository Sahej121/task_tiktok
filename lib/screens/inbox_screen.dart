import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/constants.dart';

/// Inbox / Activity screen with mock notification items.
class InboxScreen extends StatelessWidget {
  const InboxScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header ──
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 6),
              child: Text(
                'Activity',
                style: GoogleFonts.inter(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  letterSpacing: -0.5,
                ),
              ),
            ),

            // ── Tab Row ──
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Row(
                children: [
                  _TabChip(label: 'All', isSelected: true),
                  const SizedBox(width: 8),
                  _TabChip(label: 'Likes', isSelected: false),
                  const SizedBox(width: 8),
                  _TabChip(label: 'Comments', isSelected: false),
                  const SizedBox(width: 8),
                  _TabChip(label: 'Follows', isSelected: false),
                ],
              ),
            ),

            const Divider(color: Colors.white10, height: 1),

            // ── Today Section ──
            _SectionHeader(label: 'Today'),
            ..._todayNotifications.map((n) => _NotificationTile(notification: n)),

            const SizedBox(height: 4),
            const Divider(color: Colors.white10, height: 1, indent: 20, endIndent: 20),

            // ── This Week Section ──
            _SectionHeader(label: 'This Week'),
            Expanded(
              child: ListView.builder(
                padding: EdgeInsets.zero,
                itemCount: _weekNotifications.length,
                itemBuilder: (context, index) {
                  return _NotificationTile(notification: _weekNotifications[index]);
                },
              ),
            ),

            // Bottom spacing for nav bar
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }
}

// ── Data ──

class _Notification {
  final String avatar;
  final String username;
  final String action;
  final String timeAgo;
  final IconData? actionIcon;
  final Color? iconColor;
  final bool showFollowButton;

  const _Notification({
    required this.avatar,
    required this.username,
    required this.action,
    required this.timeAgo,
    this.actionIcon,
    this.iconColor,
    this.showFollowButton = false,
  });
}

const _todayNotifications = [
  _Notification(
    avatar: 'A',
    username: 'alex.design',
    action: 'liked your video "Amazing reel #1 🚀"',
    timeAgo: '12m',
    actionIcon: Icons.favorite,
    iconColor: AppColors.secondary,
  ),
  _Notification(
    avatar: 'P',
    username: 'priya.codes',
    action: 'commented: "How did you get this shot?!"',
    timeAgo: '45m',
    actionIcon: Icons.chat_bubble,
    iconColor: Color(0xFF6C5CE7),
  ),
  _Notification(
    avatar: 'M',
    username: 'marco.travels',
    action: 'started following you',
    timeAgo: '2h',
    showFollowButton: true,
  ),
];

const _weekNotifications = [
  _Notification(
    avatar: 'L',
    username: 'luna.art',
    action: 'liked your video "Nature 🦋"',
    timeAgo: '2d',
    actionIcon: Icons.favorite,
    iconColor: AppColors.secondary,
  ),
  _Notification(
    avatar: 'D',
    username: 'dev.sahej',
    action: 'commented: "Tutorial please!! 🙏"',
    timeAgo: '3d',
    actionIcon: Icons.chat_bubble,
    iconColor: Color(0xFF6C5CE7),
  ),
  _Notification(
    avatar: 'N',
    username: 'neon.dreams',
    action: 'shared your video',
    timeAgo: '4d',
    actionIcon: Icons.ios_share,
    iconColor: Color(0xFF00B894),
  ),
  _Notification(
    avatar: 'O',
    username: 'ocean.mind',
    action: 'started following you',
    timeAgo: '5d',
    showFollowButton: true,
  ),
  _Notification(
    avatar: 'F',
    username: 'fitguru99',
    action: 'liked 3 of your videos',
    timeAgo: '6d',
    actionIcon: Icons.favorite,
    iconColor: AppColors.secondary,
  ),
  _Notification(
    avatar: 'C',
    username: 'creator_09',
    action: 'mentioned you in a comment',
    timeAgo: '1w',
    actionIcon: Icons.alternate_email,
    iconColor: Color(0xFF0984E3),
  ),
];

// ── Widgets ──

class _TabChip extends StatelessWidget {
  final String label;
  final bool isSelected;

  const _TabChip({required this.label, required this.isSelected});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
      decoration: BoxDecoration(
        color: isSelected ? Colors.white : AppColors.surfaceBright,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: GoogleFonts.inter(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: isSelected ? Colors.black : Colors.white54,
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String label;
  const _SectionHeader({required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Text(
        label,
        style: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: Colors.white54,
        ),
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final _Notification notification;
  const _NotificationTile({required this.notification});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Row(
        children: [
          // Avatar
          CircleAvatar(
            radius: 22,
            backgroundColor: AppColors.surfaceBright,
            child: Text(
              notification.avatar,
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(width: 14),

          // Text
          Expanded(
            child: RichText(
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              text: TextSpan(
                children: [
                  TextSpan(
                    text: notification.username,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  TextSpan(
                    text: ' ${notification.action}',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: Colors.white70,
                    ),
                  ),
                  TextSpan(
                    text: ' · ${notification.timeAgo}',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: Colors.white30,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(width: 10),

          // Action indicator
          if (notification.showFollowButton)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Follow',
                style: GoogleFonts.inter(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            )
          else if (notification.actionIcon != null)
            Icon(
              notification.actionIcon,
              size: 18,
              color: notification.iconColor ?? Colors.white30,
            ),
        ],
      ),
    );
  }
}
