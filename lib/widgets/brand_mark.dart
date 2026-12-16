import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// The little check-in-a-square that stands for DailyMate.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 34});

  final double size;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.3),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            palette.primary,
            Color.alphaBlend(
              Colors.black.withValues(alpha: 0.22),
              palette.primary,
            ),
          ],
        ),
      ),
      child: Icon(
        Icons.check_rounded,
        size: size * 0.58,
        color: palette.onPrimary,
      ),
    );
  }
}

/// Wordmark used in the app bar: mark plus name.
class BrandLockup extends StatelessWidget {
  const BrandLockup({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const BrandMark(),
        const SizedBox(width: 10),
        Text(
          'DailyMate',
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.4),
        ),
      ],
    );
  }
}
