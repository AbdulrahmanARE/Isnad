import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../domain/stats_summary.dart';
import 'stats_cubit.dart';
import 'stats_state.dart';

/// The dashboard: how the user is doing overall and per subject.
class StatsView extends StatelessWidget {
  const StatsView({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);

    return BlocBuilder<StatsCubit, StatsState>(
      builder: (BuildContext context, StatsState state) {
        final StatsCubit cubit = context.read<StatsCubit>();

        return switch (state.status) {
          StatsStatus.loading =>
            const Center(child: CircularProgressIndicator()),
          StatsStatus.failure => Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Text(l10n.examListError),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: cubit.load,
                    child: Text(l10n.examListRetry),
                  ),
                ],
              ),
            ),
          StatsStatus.ready => RefreshIndicator(
              onRefresh: cubit.load,
              child: state.summary.isEmpty
                  ? ListView(
                      padding: const EdgeInsets.all(24),
                      children: <Widget>[
                        const SizedBox(height: 80),
                        _EmptyStats(l10n: l10n),
                      ],
                    )
                  : _StatsBody(summary: state.summary, l10n: l10n),
            ),
        };
      },
    );
  }
}

class _StatsBody extends StatelessWidget {
  const _StatsBody({required this.summary, required this.l10n});

  final StatsSummary summary;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        _ScoreCard(summary: summary, l10n: l10n),
        const SizedBox(height: 16),
        Row(
          children: <Widget>[
            Expanded(
              child: _MiniCard(
                label: l10n.statsAttempts,
                value: '${summary.attempts}',
                icon: Icons.repeat,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _MiniCard(
                label: l10n.statsAnswered,
                value: '${summary.answered}',
                icon: Icons.checklist,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _MiniCard(
                label: l10n.statsBest,
                value: '${summary.bestScore}%',
                icon: Icons.emoji_events_outlined,
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Text(l10n.statsBySubject, style: theme.textTheme.titleSmall),
        const SizedBox(height: 12),
        for (final SubjectStats subject in summary.subjects)
          _SubjectCard(subject: subject, l10n: l10n),
      ],
    );
  }
}

class _ScoreCard extends StatelessWidget {
  const _ScoreCard({required this.summary, required this.l10n});

  final StatsSummary summary;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color foreground = theme.colorScheme.onPrimary;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: <Widget>[
          Text(
            '${summary.averageScore}%',
            style: theme.textTheme.displaySmall?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.statsAverage,
            style: theme.textTheme.bodyMedium?.copyWith(color: foreground),
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: summary.averageScore / 100,
              minHeight: 8,
              backgroundColor: foreground.withValues(alpha: 0.25),
              valueColor: AlwaysStoppedAnimation<Color>(foreground),
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniCard extends StatelessWidget {
  const _MiniCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        child: Column(
          children: <Widget>[
            Icon(icon, size: 20, color: theme.colorScheme.primary),
            const SizedBox(height: 6),
            Text(
              value,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SubjectCard extends StatelessWidget {
  const _SubjectCard({required this.subject, required this.l10n});

  final SubjectStats subject;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    subject.name.isEmpty ? l10n.statsNoSubject : subject.name,
                    style: theme.textTheme.titleSmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(
                  '${subject.averageScore}%',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: subject.averageScore / 100,
                minHeight: 6,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.statsSubjectLine(
                subject.attempts,
                subject.bestScore,
                subject.correct,
                subject.answered,
              ),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyStats extends StatelessWidget {
  const _EmptyStats({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Column(
      children: <Widget>[
        Icon(
          Icons.insights_outlined,
          size: 56,
          color: theme.colorScheme.onSurfaceVariant,
        ),
        const SizedBox(height: 16),
        Text(
          l10n.statsEmptyTitle,
          style: theme.textTheme.titleLarge,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          l10n.statsEmptyBody,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
