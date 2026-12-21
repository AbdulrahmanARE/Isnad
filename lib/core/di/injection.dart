import 'package:get_it/get_it.dart';

import '../../features/exams/data/exam_repository.dart';
import '../../features/exams/data/exam_run_repository.dart';
import '../../features/exams/domain/exam_parser.dart';
import '../../features/exams/presentation/detail/exam_detail_cubit.dart';
import '../../features/exams/presentation/import/import_exam_cubit.dart';
import '../../features/exams/presentation/history/exam_history_cubit.dart';
import '../../features/exams/presentation/list/exam_list_cubit.dart';
import '../../features/subjects/data/subject_repository.dart';
import '../../features/subjects/presentation/subjects_cubit.dart';
import '../../features/stats/data/stats_repository.dart';
import '../../features/stats/presentation/stats_cubit.dart';
import '../database/app_database.dart';

final GetIt getIt = GetIt.instance;

/// Every repository, data source and cubit is registered here as its layer
/// lands, so nothing in the app reaches for a concrete implementation directly.
Future<void> setupInjection() async {
  final AppDatabase database = await AppDatabase.open();

  getIt
    ..registerSingleton<AppDatabase>(database)
    ..registerLazySingleton<ExamRepository>(
      () => ExamRepository(getIt<AppDatabase>()),
    )
    ..registerLazySingleton<ExamRunRepository>(
      () => ExamRunRepository(getIt<AppDatabase>()),
    )
    ..registerLazySingleton<ExamParser>(() => const ExamParser())
    ..registerFactory<ImportExamCubit>(
      () => ImportExamCubit(
        getIt<ExamParser>(),
        getIt<ExamRepository>(),
        getIt<SubjectRepository>(),
      ),
    )
    ..registerLazySingleton<SubjectRepository>(
      () => SubjectRepository(getIt<AppDatabase>()),
    )
    ..registerFactory<SubjectsCubit>(
      () => SubjectsCubit(getIt<SubjectRepository>()),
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
    )
    ..registerFactoryParam<ExamHistoryCubit, int, void>(
      (int examId, void _) => ExamHistoryCubit(
        getIt<ExamRepository>(),
        getIt<ExamRunRepository>(),
        examId,
      ),
    )
    ..registerFactoryParam<ExamDetailCubit, int, void>(
      (int examId, void _) => ExamDetailCubit(getIt<ExamRepository>(), examId),
    );
}
