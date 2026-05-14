import 'package:flutter_test/flutter_test.dart';
import 'package:campus_event_app/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const CampusEventApp());
    expect(find.byType(CampusEventApp), findsOneWidget);
  });
}
