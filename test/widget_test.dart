import 'package:flutter_test/flutter_test.dart';
import 'package:namer_app/main.dart';

void main() {
  testWidgets('App should display MyShelf title', (WidgetTester tester) async {
    await tester.pumpWidget(MyApp());
    expect(find.text('MyShelf'), findsOneWidget);
  });
}
