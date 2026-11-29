import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:restman_maity/features/splash/presentation/screens/splash_screen.dart';

void main() {
  testWidgets('SplashScreen displays branding elements correctly', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: SplashScreen(
          duration: Duration(seconds: 10), // long duration so it doesn't navigate during initial pump
        ),
      ),
    );

    // Verify title, tagline, version, and progress indicator exist
    expect(find.text('RestMan'), findsOneWidget);
    expect(find.text('REST API Client & Endpoint Monitor'), findsOneWidget);
    expect(find.textContaining('v1.0.0'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
  });

  testWidgets('SplashScreen executes onInitialize callback', (WidgetTester tester) async {
    bool initialized = false;

    await tester.pumpWidget(
      MaterialApp(
        home: SplashScreen(
          duration: const Duration(seconds: 10),
          onInitialize: () async {
            initialized = true;
          },
        ),
      ),
    );

    await tester.pump();
    expect(initialized, isTrue);
  });

  testWidgets('SplashScreen navigates to target screen after duration', (WidgetTester tester) async {
    const targetKey = Key('target_screen');

    await tester.pumpWidget(
      const MaterialApp(
        home: SplashScreen(
          duration: Duration(milliseconds: 500),
          nextScreen: Scaffold(
            key: targetKey,
            body: Text('Target Screen Content'),
          ),
        ),
      ),
    );

    expect(find.byKey(targetKey), findsNothing);

    // Fast-forward time past the splash duration + animation transition
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();

    expect(find.byKey(targetKey), findsOneWidget);
    expect(find.text('Target Screen Content'), findsOneWidget);
  });
}
