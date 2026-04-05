import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../utils/logger.dart';

/// A custom HTTP client that adds a User-Agent header to every request.
class _UserAgentClient extends http.BaseClient {
  final String userAgent;
  final http.Client _inner = http.Client();

  _UserAgentClient(this.userAgent);

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    request.headers['User-Agent'] = userAgent;
    return _inner.send(request);
  }
}

class VideoCacheService {
  static const String cacheKey = 'videoCache';

  static final CacheManager _cacheManager = CacheManager(
    Config(
      cacheKey,
      stalePeriod: const Duration(days: 7),
      maxNrOfCacheObjects: 100,
      repo: JsonCacheInfoRepository(databaseName: cacheKey),
      fileService: HttpFileService(
        httpClient: _UserAgentClient(
          'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Mobile/15E148 Safari/604.1',
        ),
      ),
    ),
  );

  // Registry to track URLs currently being fetched to avoid duplicate requests.
  static final Set<String> _activeDownloads = {};

  Future<File?> getCachedVideoFile(String url) async {
    try {
      FileInfo? fileInfo = await _cacheManager.getFileFromCache(url);
      return fileInfo?.file;
    } catch (e) {
      AppLogger.error('Error fetching from cache', e);
      return null;
    }
  }

  Future<void> prefetchVideo(String url) async {
    if (_activeDownloads.contains(url)) return;
    
    _activeDownloads.add(url);
    try {
      await _cacheManager.downloadFile(url);
    } catch (e) {
      AppLogger.error('Error prefetching video: $url', e);
    } finally {
      _activeDownloads.remove(url);
    }
  }

  /// Completely clears the local video file cache.
  Future<void> clearAllCache() async {
    try {
      await _cacheManager.emptyCache();
      AppLogger.success('Successfully cleared entire video cache.');
    } catch (e) {
      AppLogger.error('Error clearing cache', e);
    }
  }

  /// Removes a specific URL from the cache to force a re-download.
  Future<void> removeFile(String url) async {
    try {
      await _cacheManager.removeFile(url);
      AppLogger.info('Removed poisoned cache for: $url');
    } catch (e) {
      AppLogger.error('Error removing file from cache: $url', e);
    }
  }
}
