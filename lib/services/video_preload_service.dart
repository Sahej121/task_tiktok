import 'package:video_player/video_player.dart';
import 'dart:io';
import '../services/video_cache_service.dart';
import '../utils/logger.dart';

class VideoPreloadService {
  final Map<int, VideoPlayerController> _controllers = {};
  final VideoCacheService _cacheService = VideoCacheService();

  VideoPlayerController? getController(int index) {
    return _controllers[index];
  }

  Future<void> preloadWindow(List<String> videoUrls, int currentIndex) async {
    final int startWindow = (currentIndex - 1).clamp(0, videoUrls.length - 1);
    final int endWindow = (currentIndex + 3).clamp(0, videoUrls.length - 1);

    for (int i = startWindow; i <= endWindow; i++) {
      if (!_controllers.containsKey(i)) {
        await _initController(i, videoUrls[i]);
      }
    }

    final List<int> toDispose = [];
    for (final index in _controllers.keys) {
      if (index < startWindow || index > endWindow) {
        toDispose.add(index);
      }
    }

    for (int index in toDispose) {
      final controller = _controllers.remove(index);
      if (controller != null) {
        await controller.dispose();
      }
    }
  }

  Future<void> _initController(int index, String url) async {
    try {
      final File? cachedFile = await _cacheService.getCachedVideoFile(url);
      
      VideoPlayerController controller;
      if (cachedFile != null) {
        controller = VideoPlayerController.file(cachedFile);
        AppLogger.info('Loading video from cache: index $index');
      } else {
        controller = VideoPlayerController.networkUrl(
          Uri.parse(url),
          httpHeaders: {
            'User-Agent':
                'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Mobile/15E148 Safari/604.1',
          },
        );
        AppLogger.info('Streaming video from network: index $index');
        // Start caching in the background for next time
        _cacheService.prefetchVideo(url);
      }

      await controller.initialize();
      controller.setLooping(true);
      _controllers[index] = controller;
    } catch (e) {
      AppLogger.error('Error initializing controller at index $index', e);
      // RELOAD RECOVERY: If initialization fails (e.g. format error 12847), 
      // it's almost certainly a poisoned cache from a previous 403 error.
      // Purge it so the next attempt can stream from the verified new URL.
      await _cacheService.removeFile(url);
    }
  }

  Future<void> disposeAll() async {
    for (var controller in _controllers.values) {
      await controller.dispose();
    }
    _controllers.clear();
  }
}
