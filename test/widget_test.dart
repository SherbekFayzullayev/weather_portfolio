import 'package:flutter_test/flutter_test.dart';
import 'package:weather_portfolio/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const WeatherApp());

    // Verify that the app starts.
    expect(find.text('Weather Portfolio'), findsOneWidget); // AppBar title
  });
}
