import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/video_model.dart';
import '../utils/constants.dart';

/// Mock comment data model.
class _MockComment {
  final String username;
  final String text;
  final String timeAgo;
  final int likes;

  const _MockComment({
    required this.username,
    required this.text,
    required this.timeAgo,
    required this.likes,
  });
}

/// Glassmorphic-styled comment bottom sheet with mock data.
class CommentSheet extends StatefulWidget {
  final VideoModel video;

  const CommentSheet({super.key, required this.video});

  /// Opens the comment sheet as a modal bottom sheet.
  static void show(BuildContext context, VideoModel video) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CommentSheet(video: video),
    );
  }

  @override
  State<CommentSheet> createState() => _CommentSheetState();
}

class _CommentSheetState extends State<CommentSheet> {
  final TextEditingController _textController = TextEditingController();
  final List<_MockComment> _localComments = [];

  static const List<_MockComment> _seedComments = [
    _MockComment(username: 'alex.design', text: 'This is absolutely insane 🔥', timeAgo: '2h', likes: 342),
    _MockComment(username: 'priya.codes', text: 'How did you get this shot?!', timeAgo: '4h', likes: 128),
    _MockComment(username: 'marco.travels', text: 'Adding this to my bucket list ✈️', timeAgo: '6h', likes: 87),
    _MockComment(username: 'luna.art', text: 'The lighting is *chefs kiss* 👨‍🍳', timeAgo: '8h', likes: 56),
    _MockComment(username: 'dev.sahej', text: 'Tutorial please!! 🙏', timeAgo: '10h', likes: 231),
    _MockComment(username: 'neon.dreams', text: 'Vibes are unreal', timeAgo: '12h', likes: 19),
    _MockComment(username: 'ocean.mind', text: 'So calming, I watched it 10 times 🌊', timeAgo: '1d', likes: 45),
    _MockComment(username: 'fitguru99', text: 'Need this energy in my life 💪', timeAgo: '1d', likes: 73),
  ];

  List<_MockComment> get _allComments => [..._localComments.reversed, ..._seedComments];

  void _addComment() {
    final text = _textController.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _localComments.add(_MockComment(
        username: 'you',
        text: text,
        timeAgo: 'now',
        likes: 0,
      ));
    });
    _textController.clear();
    FocusScope.of(context).unfocus();
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      height: MediaQuery.of(context).size.height * 0.65,
      decoration: const BoxDecoration(
        color: Color(0xFF1A1A1A),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // ── Handle + Header ──
          Padding(
            padding: const EdgeInsets.only(top: 10, bottom: 6),
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${VideoModel.formatCount(widget.video.comments + _localComments.length)} comments',
                  style: GoogleFonts.inter(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: const Icon(Icons.close, color: Colors.white54, size: 22),
                ),
              ],
            ),
          ),
          const Divider(color: Colors.white10, height: 1),

          // ── Comment List ──
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              itemCount: _allComments.length,
              itemBuilder: (context, index) {
                final comment = _allComments[index];
                return _CommentTile(comment: comment);
              },
            ),
          ),

          // ── Input Bar ──
          Container(
            padding: EdgeInsets.only(
              left: 16,
              right: 8,
              top: 10,
              bottom: bottomInset > 0 ? bottomInset + 8 : MediaQuery.of(context).padding.bottom + 8,
            ),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: Colors.white10)),
              color: Color(0xFF1A1A1A),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: AppColors.surfaceBright,
                  child: const Icon(Icons.person, size: 18, color: Colors.white54),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _textController,
                    style: GoogleFonts.inter(fontSize: 14, color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'Add a comment…',
                      hintStyle: GoogleFonts.inter(fontSize: 14, color: Colors.white30),
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _addComment(),
                  ),
                ),
                IconButton(
                  onPressed: _addComment,
                  icon: const Icon(Icons.send_rounded, color: AppColors.secondary, size: 22),
                  splashRadius: 20,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CommentTile extends StatelessWidget {
  final _MockComment comment;
  const _CommentTile({required this.comment});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: AppColors.surfaceBright,
            child: Text(
              comment.username[0].toUpperCase(),
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      comment.username,
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      comment.timeAgo,
                      style: GoogleFonts.inter(fontSize: 11, color: Colors.white30),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  comment.text,
                  style: GoogleFonts.inter(fontSize: 14, color: Colors.white.withAlpha(220)),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.favorite_border, size: 14, color: Colors.white30),
                    const SizedBox(width: 4),
                    Text(
                      VideoModel.formatCount(comment.likes),
                      style: GoogleFonts.inter(fontSize: 11, color: Colors.white30),
                    ),
                    const SizedBox(width: 16),
                    Text(
                      'Reply',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.white30,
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
