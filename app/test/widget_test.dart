import 'package:flutter_test/flutter_test.dart';
import 'package:patente_italiano/main.dart';

void main() {
  testWidgets('app starts with the placeholder screen', (tester) async {
    await tester.pumpWidget(const PatenteItalianoApp());

    expect(find.text('Patente Italiano'), findsOneWidget);
  });
}
