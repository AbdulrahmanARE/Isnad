import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/app_header.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// Shows the generation prompt on its own, exactly as it should be sent to an
/// AI tool, with nothing else around the text that gets copied.
class PromptScreen extends StatefulWidget {
  const PromptScreen({super.key});

  static Route<void> route() {
    return MaterialPageRoute<void>(
      builder: (BuildContext context) => const PromptScreen(),
    );
  }

  @override
  State<PromptScreen> createState() => _PromptScreenState();
}

class _PromptScreenState extends State<PromptScreen> {
  String? _prompt;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final String text = await rootBundle.loadString('assets/prompt_v1.md');
    if (!mounted) {
      return;
    }
    setState(() => _prompt = text);
  }

  Future<void> _copy() async {
    final String? prompt = _prompt;
    if (prompt == null) {
      return;
    }
    await Clipboard.setData(ClipboardData(text: prompt));
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context).promptCopied)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final String? prompt = _prompt;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: <Widget>[
            AppHeader(
              title: l10n.promptTitle,
              onBack: () => Navigator.of(context).maybePop(),
            ),
            Expanded(
              child: prompt == null
                  ? const Center(child: CircularProgressIndicator())
                  : ListView(
                  padding: const EdgeInsets.all(16),
                  children: <Widget>[
                    Text(
                      l10n.promptIntro,
                      style: theme.textTheme.titleSmall,
                    ),
                    const SizedBox(height: 12),
                    _Step(number: 1, text: l10n.promptStep1, theme: theme),
                    const SizedBox(height: 8),
                    _Step(number: 2, text: l10n.promptStep2, theme: theme),
                    const SizedBox(height: 8),
                    _Step(number: 3, text: l10n.promptStep3, theme: theme),
                    const SizedBox(height: 20),
                    Text(
                      l10n.promptTitle,
                      style: theme.textTheme.titleSmall,
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        border: Border.all(color: theme.colorScheme.outlineVariant),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: SelectableText(
                        prompt,
                        style: const TextStyle(fontSize: 12, height: 1.5),
                      ),
                    ),
                        const SizedBox(height: 80),
                      ],
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: prompt == null
          ? null
          : FloatingActionButton.extended(
              onPressed: _copy,
              icon: const Icon(Icons.copy_all_outlined),
              label: Text(l10n.promptCopy),
            ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({
    required this.number,
    required this.text,
    required this.theme,
  });

  final int number;
  final String text;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          width: 24,
          height: 24,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: theme.colorScheme.primaryContainer,
            shape: BoxShape.circle,
          ),
          child: Text(
            '$number',
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onPrimaryContainer,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(text, style: theme.textTheme.bodyMedium),
        ),
      ],
    );
  }
}
