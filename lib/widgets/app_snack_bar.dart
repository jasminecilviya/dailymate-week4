import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// One snack bar style for the whole app.
///
/// Written as a helper because the message has to take its text style from the
/// theme: the default snack bar text ignores the app font otherwise.
void showAppSnackBar(
  BuildContext context,
  String message, {
  String? actionLabel,
  VoidCallback? onAction,
}) {
  final palette = context.palette;
  final textTheme = Theme.of(context).textTheme;
  final isLight = Theme.of(context).brightness == Brightness.light;

  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: textTheme.bodyMedium?.copyWith(
            color: isLight ? Colors.white : palette.ink,
          ),
        ),
        action: actionLabel == null || onAction == null
            ? null
            : SnackBarAction(label: actionLabel, onPressed: onAction),
      ),
    );
}
