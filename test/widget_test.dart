import 'package:flutter_test/flutter_test.dart';
import 'package:isnad/app.dart';
import 'package:isnad/core/settings/settings_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  testWidgets('the app boots to the home screen', (WidgetTester tester) async {
    final SettingsCubit settings = await SettingsCubit.load();
    await tester.pumpWidget(IsnadApp(settingsCubit: settings));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('إسناد'), findsOneWidget);
    expect(find.text('امتحاناتي'), findsOneWidget);
    expect(find.text('الإعدادات'), findsOneWidget);
  });
}
