
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/main.dart';

void main() {
  testWidgets('SPLINT app launches', (WidgetTester tester) async {
    await tester.pumpWidget(const SplintApp());

    expect(find.text('SPLINT'), findsWidgets);
  });
}
