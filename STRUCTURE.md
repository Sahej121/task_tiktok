# Project Structure & File Functions

This document provides a comprehensive overview of the `lib/` directory, explaining the responsibility of each folder and file within the application.

## 📁 Root
- **`main.dart`**: The application entry point. Initializes Firebase services, sets up global state management (Providers), and configures the `MaterialApp` with the root navigation shell.
- **`firebase_options.dart`**: Auto-generated Firebase configuration for various platforms (iOS, Android, Web).

---

## 📁 `models/`
- **`video_model.dart`**: The core data structure for video content. Handles conversion from Firestore documents, numeric formatting for social counts (e.g., "1.2K"), and local state tracking (like status).

---

## 📁 `providers/`
- **`video_feed_provider.dart`**: The primary state management layer for the video feed. Bridges the UI and services by managing the list of active videos, handling pagination, and coordinating background prefetching.

---

## 📁 `screens/`
- **`main_screen.dart`**: The primary navigation shell containing the `BottomNavigationBar` and managing the active tab state.
- **`video_feed_screen.dart`**: The core "Reels" experience featuring infinite vertical scrolling and automatic video playback.
- **`discover_screen.dart`**: Discovery and search interface (Placeholder).
- **`inbox_screen.dart`**: User notifications and messaging (Placeholder).
- **`profile_screen.dart`**: User profile and personal video collection (Placeholder).

---

## 📁 `services/`
- **`firestore_service.dart`**: Encapsulates all database interactions. Responsible for fetching videos, updating social metrics (likes/shares) atomically, and seeding demo data.
- **`video_cache_service.dart`**: Manages the local persistence of video files. Uses `flutter_cache_manager` to download and store MP4 files to reduce data usage and latency.
- **`video_preload_service.dart`**: Orchestrates a "sliding window" of `VideoPlayerController` instances. Pre-initializes the next/previous videos in the background to ensure gapless, zero-buffering transitions during scrolling.

---

## 📁 `utils/`
- **`constants.dart`**: Centralized design system repository. Defines app-wide color palettes, typography styles, spacing, and standard UI component sizes.
- **`logger.dart`**: A branded debug logger that uses emojis and formatted strings to make console debugging more readable.
- **`seed_data.dart`**: A utility script used to populate the Firestore database with initial sample video content for development.

---

## 📁 `widgets/`
- **`video_player_widget.dart`**: A high-performance wrapper around the official `VideoPlayer`. Handles aspect ratio adjustments and playback state visibility.
- **`video_overlay.dart`**: The interactive "Editorial" layer visible over videos, including username, captions, and the vertical social action bar (Like, Comment, Share).
- **`comment_sheet.dart`**: A sliding bottom sheet interface for interacting with video comments.
- **`loading_indicator.dart`**: A reusable, branded loading animation used across the app.
