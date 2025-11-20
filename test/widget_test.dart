import 'package:flutter_test/flutter_test.dart';
import 'package:seven_seers_task/main.dart'; // Imports your main entry point

void main() {
  testWidgets('App renders without crashing', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    // We use SevenSeersApp because that is the class name in lib/main.dart
    await tester.pumpWidget(const SevenSeersApp());
  });
}