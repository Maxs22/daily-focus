import 'package:flutter/material.dart';

/// Visual weight of an [AppButton], from the main action to the quietest one.
enum AppButtonVariant { primary, secondary, outline, text }

/// The single button of the app: use it instead of raw Material buttons so
/// every screen and dialog shares shape, size, colors and loading behavior.
///
/// In dialogs, put the dismissing action as [AppButtonVariant.text] and the
/// confirming one as [AppButtonVariant.primary]; mark irreversible actions
/// with [isDestructive].
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.isDestructive = false,
    this.isLoading = false,
    this.isExpanded = false,
  });

  const AppButton.primary({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isDestructive = false,
    this.isLoading = false,
    this.isExpanded = false,
  }) : variant = AppButtonVariant.primary;

  const AppButton.secondary({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isDestructive = false,
    this.isLoading = false,
    this.isExpanded = false,
  }) : variant = AppButtonVariant.secondary;

  const AppButton.outline({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isDestructive = false,
    this.isLoading = false,
    this.isExpanded = false,
  }) : variant = AppButtonVariant.outline;

  const AppButton.text({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isDestructive = false,
    this.isLoading = false,
    this.isExpanded = false,
  }) : variant = AppButtonVariant.text;

  final String label;

  /// Null disables the button.
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final IconData? icon;

  /// Uses the error colors for irreversible actions (delete, reset, cancel).
  final bool isDestructive;

  /// Shows a spinner in place of the icon and ignores taps.
  final bool isLoading;

  /// Fills the available width.
  final bool isExpanded;

  /// Touch target height recommended by Material and accessibility guides.
  static const double minHeight = 48;

  // Material 3: 24dp sides (16dp on the icon side); text buttons 12dp (16dp).
  EdgeInsetsGeometry get _padding {
    final hasLeading = icon != null || isLoading;
    final isText = variant == AppButtonVariant.text;
    final side = isText ? 12.0 : 24.0;
    if (!hasLeading) {
      return EdgeInsets.symmetric(horizontal: side, vertical: 12);
    }
    return EdgeInsetsDirectional.fromSTEB(
      isText ? 12 : 16,
      12,
      isText ? 16 : 24,
      12,
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = _colors(scheme);
    final style = ButtonStyle(
      minimumSize: const WidgetStatePropertyAll(Size(64, minHeight)),
      padding: WidgetStatePropertyAll(_padding),
      shape: const WidgetStatePropertyAll(StadiumBorder()),
      textStyle: WidgetStatePropertyAll(
        Theme.of(
          context,
        ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
      ),
      backgroundColor: colors.background == null
          ? null
          : WidgetStatePropertyAll(colors.background),
      foregroundColor: colors.foreground == null
          ? null
          : WidgetStatePropertyAll(colors.foreground),
      side: colors.border == null
          ? null
          : WidgetStatePropertyAll(BorderSide(color: colors.border!)),
      elevation: const WidgetStatePropertyAll(0),
    );
    final callback = isLoading ? null : onPressed;
    final child = _content(colors.foreground);

    final Widget button;
    switch (variant) {
      case AppButtonVariant.primary:
        button = FilledButton(onPressed: callback, style: style, child: child);
        break;
      case AppButtonVariant.secondary:
        button = FilledButton.tonal(
          onPressed: callback,
          style: style,
          child: child,
        );
        break;
      case AppButtonVariant.outline:
        button = OutlinedButton(
          onPressed: callback,
          style: style,
          child: child,
        );
        break;
      case AppButtonVariant.text:
        button = TextButton(onPressed: callback, style: style, child: child);
        break;
    }
    return isExpanded
        ? SizedBox(width: double.infinity, child: button)
        : button;
  }

  Widget _content(Color? spinnerColor) {
    final leading = isLoading
        ? SizedBox.square(
            dimension: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: spinnerColor,
            ),
          )
        : icon == null
        ? null
        : Icon(icon, size: 18);
    final text = Text(label, textAlign: TextAlign.center);
    if (leading == null) return text;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        leading,
        const SizedBox(width: 8),
        Flexible(child: text),
      ],
    );
  }

  _ButtonColors _colors(ColorScheme scheme) {
    if (!isDestructive) return const _ButtonColors();
    switch (variant) {
      case AppButtonVariant.primary:
        return _ButtonColors(
          background: scheme.error,
          foreground: scheme.onError,
        );
      case AppButtonVariant.secondary:
        return _ButtonColors(
          background: scheme.errorContainer,
          foreground: scheme.onErrorContainer,
        );
      case AppButtonVariant.outline:
        return _ButtonColors(foreground: scheme.error, border: scheme.error);
      case AppButtonVariant.text:
        return _ButtonColors(foreground: scheme.error);
    }
  }
}

class _ButtonColors {
  const _ButtonColors({this.background, this.foreground, this.border});

  final Color? background;
  final Color? foreground;
  final Color? border;
}
