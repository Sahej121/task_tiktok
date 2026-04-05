import 'package:flutter_test/flutter_test.dart';
import 'package:reels_app/main.dart';
import 'package:reels_app/screens/video_feed_screen.dart';

void main() {
  testWidgets('Video feed screen smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    // Note: This might still fail if Firebase isn't initialized, 
    // but at least the code compiles and references the right classes.
    await tester.pumpWidget(const ReelsApp(isMockMode: true));

    // Verify that VideoFeedScreen is present
    expect(find.byType(VideoFeedScreen), findsOneWidget);
  });
}
