import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isnad/core/settings/settings_cubit.dart';
import 'package:isnad/features/settings/presentation/settings_screen.dart';
import 'package:isnad/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  Future<SettingsCubit> pumpSettings(WidgetTester tester) async {
    final SettingsCubit cubit = await SettingsCubit.load();
    await tester.pumpWidget(
      BlocProvider<SettingsCubit>.value(
        value: cubit,
        child: MaterialApp(
          locale: const Locale('ar'),
          // Same delegates the app itself builds: the Material strings have
          // to come from material_ui, or every Material widget below fails
          // with "No MaterialLocalizations found".
          localizationsDelegates: <LocalizationsDelegate<dynamic>>[
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: const SettingsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return cubit;
  }

  testWidgets('picking dark switches the theme and remembers it', (
    WidgetTester tester,
  ) async {
    final SettingsCubit cubit = await pumpSettings(tester);

    await tester.tap(find.text('غامق'));
    await tester.pumpAndSettle();

    expect(cubit.state.themeMode, ThemeMode.dark);
    final SharedPreferences preferences =
        await SharedPreferences.getInstance();
    expect(preferences.getString('settings.themeMode'), 'dark');
  });

  testWidgets('fits a small phone without overflowing', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpSettings(tester);

    expect(tester.takeException(), isNull);
    expect(find.text('المظهر'), findsOneWidget);
    expect(find.text('اللغة'), findsOneWidget);
  });

  testWidgets('picking English switches the locale', (
    WidgetTester tester,
  ) async {
    final SettingsCubit cubit = await pumpSettings(tester);

    // The language section sits at the bottom of the new layout.
    await tester.ensureVisible(find.text('English'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();

    expect(cubit.state.locale, const Locale('en'));
  });

  testWidgets('signs the app at the bottom', (WidgetTester tester) async {
    await pumpSettings(tester);

    // The credit sits below the language section, so scroll it into view.
    await tester.ensureVisible(find.text('AbdulrahmanARE ®'));
    await tester.pumpAndSettle();

    expect(find.text('AbdulrahmanARE ®'), findsOneWidget);
  });
}
