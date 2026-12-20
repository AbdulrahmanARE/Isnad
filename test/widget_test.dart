import 'package:flutter_test/flutter_test.dart';
import 'package:isnad/app.dart';

void main() {
  testWidgets('the app boots to the home screen', (WidgetTester tester) async {
    await tester.pumpWidget(const IsnadApp());
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('إسناد'), findsOneWidget);
  });
}
