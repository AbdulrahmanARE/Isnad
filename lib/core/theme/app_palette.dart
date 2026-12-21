import 'package:material_ui/material_ui.dart';

/// The surfaces the redesigned screens are built from. Everything comes from
/// the app's own colour scheme, so these screens match the rest of the app
/// instead of bringing colours of their own.
abstract final class AppPalette {
  /// The page behind the cards.
  static Color page(BuildContext context) =>
      Theme.of(context).scaffoldBackgroundColor;

  /// A section card.
  static Color card(BuildContext context) =>
      Theme.of(context).colorScheme.surfaceContainerLow;

  /// A row inside a section card.
  static Color row(BuildContext context) =>
      Theme.of(context).colorScheme.surfaceContainerHigh;

  /// The hairline around cards and rows.
  static Color border(BuildContext context) =>
      Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.6);

  /// The one colour that marks a chosen control.
  static Color accent(BuildContext context) =>
      Theme.of(context).colorScheme.primary;

  /// Icons, which carry no colour of their own.
  static Color icon(BuildContext context) =>
      Theme.of(context).colorScheme.onSurfaceVariant;

  /// Text that is there but not asking for attention.
  static Color muted(BuildContext context) =>
      Theme.of(context).colorScheme.onSurfaceVariant;
}
