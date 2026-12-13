
import 'package:flutter_test/flutter_test.dart';
import 'package:application_bookshare/main.dart';

void main() {
  testWidgets('BookShare affiche la page de connexion', (WidgetTester tester) async {
    await tester.pumpWidget(const BookShareApp());

    expect(find.text('BookShare'), findsOneWidget);
  });
}
