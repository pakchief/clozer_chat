import 'package:flutter_test/flutter_test.dart';
import 'package:untitled1/main.dart';

void main() {
  testWidgets('Clozer smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    // Note: This test will likely fail because it requires Firebase initialization.
    // In a real app, you would mock Firebase for testing.
    await tester.pumpWidget(const ClozerApp());

    // Verify that the login screen (Alias Screen) is shown.
    expect(find.text('Clozer'), findsOneWidget);
    expect(find.text('Choose your Campus Alias'), findsOneWidget);
  });
}
