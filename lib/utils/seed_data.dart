import 'package:cloud_firestore/cloud_firestore.dart';
import '../utils/logger.dart';

// This is a UI-based seed script that can be called from within the app 
// or run as a standalone if Firebase is initialized.

Future<void> seedFirestore() async {
  final CollectionReference videos = FirebaseFirestore.instance.collection('videos');

  final List<Map<String, dynamic>> sampleVideos = [
    {
      'videoUrl': 'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4',
      'username': 'nature_lover',
      'caption': 'Spring has finally arrived! 🌸 #nature #spring',
      'likes': 1200,
    },
    {
      'videoUrl': 'https://www.w3schools.com/html/mov_bbb.mp4',
      'username': 'family_vibes',
      'caption': 'Sweet moments in the wild. 🏔️ #family #marshmallow',
      'likes': 850,
    },
    {
      'videoUrl': 'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4',
      'username': 'neon_dreams',
      'caption': 'Night city vibes are unmatched. ✨ #citylife #neon',
      'likes': 2300,
    },
    {
      'videoUrl': 'https://res.cloudinary.com/demo/video/upload/dog.mp4',
      'username': 'ocean_man',
      'caption': 'The sound of the ocean is healing. 🌊 #ocean #waves',
      'likes': 1500,
    },
  ];

  for (var video in sampleVideos) {
    await videos.add(video);
    AppLogger.info('Added video for ${video['username']}');
  }
}
