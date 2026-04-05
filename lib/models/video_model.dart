import 'package:cloud_firestore/cloud_firestore.dart';

class VideoModel {
  final String id;
  final String videoUrl;
  final String username;
  final String caption;
  final int likes;
  final int comments;
  final int shares;
  final bool isLiked; // Local only

  VideoModel({
    required this.id,
    required this.videoUrl,
    required this.username,
    required this.caption,
    required this.likes,
    this.comments = 0,
    this.shares = 0,
    this.isLiked = false,
  });

  factory VideoModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    
    // Robustly handle numeric fields which might be stored as String, int, or double
    int parsedLikes = _parseIntField(data['likes']);
    int parsedComments = _parseIntField(data['comments']);
    int parsedShares = _parseIntField(data['shares']);

    return VideoModel(
      id: doc.id,
      videoUrl: data['videoUrl'] ?? '',
      username: data['username'] ?? 'anonymous',
      caption: data['caption'] ?? '',
      likes: parsedLikes,
      comments: parsedComments,
      shares: parsedShares,
    );
  }

  static int _parseIntField(dynamic value) {
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  Map<String, dynamic> toMap() {
    return {
      'videoUrl': videoUrl,
      'username': username,
      'caption': caption,
      'likes': likes,
      'comments': comments,
      'shares': shares,
    };
  }

  VideoModel copyWith({
    bool? isLiked,
    int? likes,
    int? comments,
    int? shares,
  }) {
    return VideoModel(
      id: id,
      videoUrl: videoUrl,
      username: username,
      caption: caption,
      likes: likes ?? this.likes,
      comments: comments ?? this.comments,
      shares: shares ?? this.shares,
      isLiked: isLiked ?? this.isLiked,
    );
  }

  /// Formats a number for display (e.g., 8500 → "8.5K", 1200000 → "1.2M")
  static String formatCount(int count) {
    if (count >= 1000000) {
      final value = count / 1000000;
      return value == value.truncateToDouble()
          ? '${value.toInt()}M'
          : '${value.toStringAsFixed(1)}M';
    } else if (count >= 1000) {
      final value = count / 1000;
      return value == value.truncateToDouble()
          ? '${value.toInt()}K'
          : '${value.toStringAsFixed(1)}K';
    }
    return count.toString();
  }
}
