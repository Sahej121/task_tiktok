import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'providers/video_feed_provider.dart';
import 'screens/main_screen.dart';
import 'utils/constants.dart';
import 'utils/logger.dart';
import 'firebase_options.dart';
import 'services/firestore_service.dart';
import 'services/video_cache_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  bool isFirebaseInitialized = false;
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    isFirebaseInitialized = true;
    AppLogger.success('Firebase initialized successfully with official options.');
    
    // ENSURE SEEDING FINISHES COMPLETELY BEFORE UI FETCHES
    await FirestoreService().seedData();
    // CRITICAL: Clear the local video cache once to purge poisoned data
    // from previous runs (403/404 HTML error pages cached as MP4s).
    await VideoCacheService().clearAllCache();
    
    // Allow Firestore cache to sync
    await Future.delayed(const Duration(milliseconds: 500));
  } catch (e) {
    AppLogger.warning('Firebase initialization failed: $e');
    AppLogger.info('Running in MOCK MODE with sample data.');
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => VideoFeedProvider()),
      ],
      child: ReelsApp(isMockMode: !isFirebaseInitialized),
    ),
  );
}

class ReelsApp extends StatelessWidget {
  final bool isMockMode;
  
  const ReelsApp({super.key, required this.isMockMode});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Reels App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: AppColors.background,
        primaryColor: AppColors.primary,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          brightness: Brightness.dark,
          surface: AppColors.surface,
        ),
      ),
      home: Stack(
        children: [
          const MainScreen(),
          if (isMockMode)
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.only(top: 60, left: 20),
                child: IgnorePointer(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.amber.withAlpha(204),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text(
                      'MOCK MODE',
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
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
