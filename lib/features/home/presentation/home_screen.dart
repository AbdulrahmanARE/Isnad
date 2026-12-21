import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/widgets/app_header.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../exams/presentation/import/import_exam_cubit.dart';
import '../../exams/presentation/import/import_exam_screen.dart';
import '../../exams/presentation/list/exam_list_cubit.dart';
import '../../exams/presentation/list/exam_list_view.dart';
import '../../settings/presentation/settings_screen.dart';
import '../../stats/presentation/stats_cubit.dart';
import '../../stats/presentation/stats_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;
  late final ExamListCubit _examList = getIt<ExamListCubit>()..load();
  late final StatsCubit _stats = getIt<StatsCubit>()..load();

  @override
  void dispose() {
    _examList.close();
    _stats.close();
    super.dispose();
  }

  Future<void> _onDestination(int index) async {
    if (index == _index) {
      return;
    }
    // Adding an exam and the settings live inside the shell too, so the bar
    // never disappears under the user.
    final bool leavingImport = _index == 2;
    if (index == 1) {
      await _stats.load();
    }
    setState(() => _index = index);
    if (leavingImport) {
      // A saved import must show up in the list straight away, and it moves
      // the dashboard numbers too.
      await _examList.load();
      await _stats.load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);

    return MultiBlocProvider(
      providers: <BlocProvider<dynamic>>[
        BlocProvider<ExamListCubit>.value(value: _examList),
        BlocProvider<StatsCubit>.value(value: _stats),
        BlocProvider<ImportExamCubit>(
          create: (BuildContext context) => getIt<ImportExamCubit>(),
        ),
      ],
      child: Scaffold(
        body: switch (_index) {
          2 => const ImportExamScreen(),
          3 => const SettingsScreen(),
          _ => SafeArea(
              bottom: false,
              child: Column(
                children: <Widget>[
                  AppHeader(title: l10n.appTitle),
                  Expanded(
                    child: IndexedStack(
                      index: _index,
                      children: const <Widget>[ExamListView(), StatsView()],
                    ),
                  ),
                ],
              ),
            ),
        },
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: _onDestination,
          destinations: <NavigationDestination>[
            NavigationDestination(
              icon: const Icon(Icons.library_books_outlined),
              selectedIcon: const Icon(Icons.library_books),
              label: l10n.navMyExams,
            ),
            NavigationDestination(
              icon: const Icon(Icons.insights_outlined),
              selectedIcon: const Icon(Icons.insights),
              label: l10n.navStats,
            ),
            NavigationDestination(
              icon: const Icon(Icons.add_circle_outline),
              label: l10n.navAddExam,
            ),
            NavigationDestination(
              icon: const Icon(Icons.settings_outlined),
              selectedIcon: const Icon(Icons.settings),
              label: l10n.navSettings,
            ),
          ],
        ),
      ),
    );
  }
}
