import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../models/video_model.dart';
import '../services/firestore_service.dart';
import '../services/video_preload_service.dart';

class VideoFeedProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  final VideoPreloadService _preloadService = VideoPreloadService();

  final List<VideoModel> _videos = [];
  int _currentIndex = 0;
  bool _isLoading = false;
  bool _hasMore = true;

  List<VideoModel> get videos => _videos;
  int get currentIndex => _currentIndex;
  bool get isLoading => _isLoading;

  Future<void> init() async {
    await fetchVideos();
  }

  Future<void> fetchVideos({bool forceRefresh = false}) async {
    if (_isLoading || (!_hasMore && !forceRefresh)) return;

    _isLoading = true;
    notifyListeners();

    if (forceRefresh) {
      _videos.clear();
      _currentIndex = 0;
      _hasMore = true;
    }

    final newVideos = await _firestoreService.fetchVideos();
    
    if (newVideos.isEmpty) {
      _hasMore = false;
    } else {
      _videos.addAll(newVideos);
      await _preloadService.preloadWindow(
        _videos.map((v) => v.videoUrl).toList(),
        _currentIndex,
      );
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> onPageChanged(int index) async {
    _currentIndex = index;
    notifyListeners();

    // Preload next window
    await _preloadService.preloadWindow(
      _videos.map((v) => v.videoUrl).toList(),
      _currentIndex,
    );

    // Fetch more if we're near the end
    if (index >= _videos.length - 3) {
      fetchVideos();
    }
  }

  VideoPlayerController? getController(int index) {
    if (index < 0 || index >= _videos.length) return null;
    return _preloadService.getController(index);
  }

  /// Optimistic update: mutate local state immediately, then persist to Firestore in background.
  void toggleLike(int index) {
    if (index < 0 || index >= _videos.length) return;
    
    final video = _videos[index];
    final isLiking = !video.isLiked;
    final newLikes = isLiking ? video.likes + 1 : video.likes - 1;

    // Instant UI update
    _videos[index] = video.copyWith(isLiked: isLiking, likes: newLikes);
    notifyListeners();

    // Background Firestore persist (fire-and-forget)
    _firestoreService.toggleLike(video.id, isLiking);
  }

  /// Increments share count locally and persists to Firestore.
  void incrementShare(int index) {
    if (index < 0 || index >= _videos.length) return;

    final video = _videos[index];
    _videos[index] = video.copyWith(shares: video.shares + 1);
    notifyListeners();

    // Background Firestore persist
    _firestoreService.incrementShareCount(video.id);
  }

  @override
  void dispose() {
    _preloadService.disposeAll();
    super.dispose();
  }
}
