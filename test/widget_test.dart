import 'package:flutter_test/flutter_test.dart';
import 'package:isnad/app.dart';
import 'package:isnad/core/database/app_database.dart';
import 'package:isnad/core/di/injection.dart';
import 'package:isnad/core/settings/settings_cubit.dart';
import 'package:isnad/features/exams/data/exam_repository.dart';
import 'package:isnad/features/exams/data/exam_run_repository.dart';
import 'package:isnad/features/exams/presentation/list/exam_list_cubit.dart';
import 'package:isnad/features/stats/data/stats_repository.dart';
import 'package:isnad/features/stats/presentation/stats_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfiNoIsolate;
  });

  late AppDatabase database;

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    database = await AppDatabase.open(path: inMemoryDatabasePath);
    await getIt.reset();
    getIt
      ..registerSingleton<AppDatabase>(database)
      ..registerLazySingleton<ExamRepository>(
        () => ExamRepository(getIt<AppDatabase>()),
      )
      ..registerLazySingleton<ExamRunRepository>(
        () => ExamRunRepository(getIt<AppDatabase>()),
      )
      ..registerLazySingleton<StatsRepository>(
        () => StatsRepository(
          getIt<ExamRepository>(),
          getIt<ExamRunRepository>(),
        ),
      )
      ..registerFactory<StatsCubit>(() => StatsCubit(getIt<StatsRepository>()))
      ..registerFactory<ExamListCubit>(
        () => ExamListCubit(
          getIt<ExamRepository>(),
          getIt<ExamRunRepository>(),
        ),
      );
  });

  tearDown(() async {
    await getIt.reset();
    await database.close();
  });

  testWidgets('the app boots to the home screen', (WidgetTester tester) async {
    final SettingsCubit settings = await SettingsCubit.load();
    await tester.pumpWidget(IsnadApp(settingsCubit: settings));
    // The exam list shows a spinner while it loads, and a spinner never
    // settles, so let the database read finish and pump a frame instead of
    // waiting for the tree to go quiet.
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('إسناد'), findsOneWidget);
    expect(find.text('امتحاناتي'), findsOneWidget);
    expect(find.text('الإحصائيات'), findsOneWidget);
    expect(find.text('الإعدادات'), findsOneWidget);
  });
}
