import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/video_model.dart';
import 'package:firebase_core/firebase_core.dart';
import '../utils/logger.dart';

class FirestoreService {
  bool get _isFirebaseInitialized {
    try {
      Firebase.app();
      return true;
    } catch (_) {
      return false;
    }
  }

  FirebaseFirestore? _dbInstance;
  FirebaseFirestore get _db {
    _dbInstance ??= FirebaseFirestore.instance;
    return _dbInstance!;
  }

  /// Seeds the Firestore 'videos' collection with 20 demo reels.
  Future<void> seedData() async {
    if (!_isFirebaseInitialized) return;
    
    final collection = _db.collection('videos');
    
    final existingSnapshot = await collection.get();
    
    // FORCE RESEED: purged old broken Mixkit URLs
    bool needsForceReseed = true; 

    if (existingSnapshot.docs.length >= 20 && !needsForceReseed) {
      AppLogger.info('Collection already contains enough reels. Skipping seed.');
      return;
    } else if (existingSnapshot.docs.isNotEmpty) {
      AppLogger.info('Clearing old data to re-seed 20 fast-loading reels...');
      final deleteBatch = _db.batch();
      for (var doc in existingSnapshot.docs) {
        deleteBatch.delete(doc.reference);
      }
      await deleteBatch.commit();
    }
    
    const List<String> fastUrls = [
      'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4',
      'https://www.w3schools.com/html/mov_bbb.mp4',
      'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4',
      'https://res.cloudinary.com/demo/video/upload/dog.mp4',
      'https://res.cloudinary.com/demo/video/upload/sea_turtle.mp4'
    ];

    final List<Map<String, dynamic>> finalDemoData = List.generate(20, (index) {
      final urlIndex = index % fastUrls.length;
      return {
        'user': 'creator_0${index + 1}',
        'cap': 'Amazing reel #${index + 1} 🚀 #viral #trending',
        'url': fastUrls[urlIndex],
        'likes': 1000 + (index * 450),
        'comments': 50 + (index * 15),
        'shares': 10 + (index * 5),
      };
    });

    AppLogger.info('Seeding 20 reels into Firestore...');
    final batch = _db.batch();
    for (final data in finalDemoData) {
      final docRef = collection.doc();
      batch.set(docRef, {
        'videoUrl': data['url'],
        'username': data['user'],
        'caption': data['cap'],
        'likes': data['likes'],
        'comments': data['comments'],
        'shares': data['shares'],
      });
    }
    
    await batch.commit();
    AppLogger.success('Successfully Seeded 20 reels.');
  }

  Future<List<VideoModel>> fetchVideos({DocumentSnapshot? startAfter}) async {
    if (!_isFirebaseInitialized) {
      AppLogger.info('Firebase not initialized. Returning mock data.');
      return _getMockVideos();
    }

    try {
      Query query = _db.collection('videos').limit(10);
      
      if (startAfter != null) {
        query = query.startAfterDocument(startAfter);
      }

      QuerySnapshot snapshot = await query.get();
      return snapshot.docs.map((doc) => VideoModel.fromFirestore(doc)).toList();
    } catch (e) {
      AppLogger.error('Error fetching videos from Firestore. Falling back to mock data', e);
      return _getMockVideos();
    }
  }

  /// Atomically increments or decrements the like count for a video.
  Future<void> toggleLike(String videoId, bool isLiking) async {
    if (!_isFirebaseInitialized || videoId.startsWith('mock_')) return;

    try {
      await _db.collection('videos').doc(videoId).update({
        'likes': FieldValue.increment(isLiking ? 1 : -1),
      });
    } catch (e) {
      AppLogger.error('Error persisting like for $videoId', e);
    }
  }

  /// Atomically increments the share count for a video.
  Future<void> incrementShareCount(String videoId) async {
    if (!_isFirebaseInitialized || videoId.startsWith('mock_')) return;

    try {
      await _db.collection('videos').doc(videoId).update({
        'shares': FieldValue.increment(1),
      });
    } catch (e) {
      AppLogger.error('Error persisting share for $videoId', e);
    }
  }

  List<VideoModel> _getMockVideos() {
    final List<Map<String, dynamic>> realSampleData = [
      {'id': '1', 'url': 'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4', 'user': 'nature.labs', 'cap': 'Nature 🦋', 'likes': 4500, 'comments': 342, 'shares': 128},
      {'id': '2', 'url': 'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4', 'user': 'honey.bee', 'cap': 'Bee 🐝', 'likes': 3200, 'comments': 187, 'shares': 56},
      {'id': '3', 'url': 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerEscapes.mp4', 'user': 'fitness.life', 'cap': 'Keep moving 💪 #workout', 'likes': 7800, 'comments': 567, 'shares': 210},
    ];

    return realSampleData.map((data) => VideoModel(
      id: 'mock_${data['id']}',
      videoUrl: data['url'] as String,
      username: data['user'] as String,
      caption: data['cap'] as String,
      likes: data['likes'] as int,
      comments: data['comments'] as int,
      shares: data['shares'] as int,
    )).toList();
  }
}
