import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/app_header.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// How the person wants the AI to hand the exam back.
enum PromptOutputMode { file, block }

/// Shows the generation prompt on its own, exactly as it should be sent to an
/// AI tool, with nothing else around the text that gets copied.
///
/// The last rule of the prompt changes with [PromptOutputMode]: a file is the
/// cleanest, and a single code block is the fallback when the tool cannot
/// attach one. Both keep the JSON away from chat text, which is where the
/// invisible marks and stray backslashes come from.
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
  static const String _outputRuleFile =
      'Return the complete exam as a downloadable file with the .json '
      'extension, named after the exam. If your tool cannot attach a file, '
      'return the same JSON inside a fenced code block using the json language '
      'identifier, with no explanation before or after it.';

  static const String _outputRuleBlock =
      'Return the complete exam as valid JSON inside a fenced code block using '
      'the json language identifier. Do not include any explanation before or '
      'after the code block.';

  String? _template;
  PromptOutputMode _mode = PromptOutputMode.block;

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
    setState(() => _template = text);
  }

  String? get _prompt {
    final String? template = _template;
    if (template == null) {
      return null;
    }
    final String rule = _mode == PromptOutputMode.file
        ? _outputRuleFile
        : _outputRuleBlock;
    return template.replaceAll('{{OUTPUT_RULE}}', rule);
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
                          l10n.promptOutputLabel,
                          style: theme.textTheme.labelLarge,
                        ),
                        const SizedBox(height: 8),
                        SegmentedButton<PromptOutputMode>(
                          segments: <ButtonSegment<PromptOutputMode>>[
                            ButtonSegment<PromptOutputMode>(
                              value: PromptOutputMode.block,
                              label: Text(l10n.promptOutputBlock),
                              icon: const Icon(Icons.code),
                            ),
                            ButtonSegment<PromptOutputMode>(
                              value: PromptOutputMode.file,
                              label: Text(l10n.promptOutputFile),
                              icon: const Icon(Icons.description_outlined),
                            ),
                          ],
                          selected: <PromptOutputMode>{_mode},
                          showSelectedIcon: false,
                          onSelectionChanged: (Set<PromptOutputMode> value) {
                            setState(() => _mode = value.first);
                          },
                        ),
                        const SizedBox(height: 16),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: theme.colorScheme.outlineVariant,
                            ),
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
