import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tugas_state/main.dart';

void main() {
  testWidgets('App loads and displays catalog title', (WidgetTester tester) async {
    // Mock SharedPreferences before loading the app
    SharedPreferences.setMockInitialValues({});

    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Verify that our title is displayed.
    expect(find.text('Gourmet Cafe'), findsOneWidget);
    expect(find.text('Menu Pilihan'), findsOneWidget);
  });
}
