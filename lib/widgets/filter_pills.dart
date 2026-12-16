import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// The All / Pending / Completed switch on the Tasks screen, with a count next
/// to each label so the numbers are visible without selecting a tab.
class FilterPills<T> extends StatelessWidget {
  const FilterPills({
    super.key,
    required this.filters,
    required this.selected,
    required this.labelOf,
    required this.countOf,
    required this.onSelected,
  });

  final List<T> filters;
  final T selected;
  final String Function(T filter) labelOf;
  final int Function(T filter) countOf;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: palette.surfaceMuted,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          for (final filter in filters)
            Expanded(
              child: Semantics(
                button: true,
                selected: filter == selected,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onSelected(filter),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    curve: Curves.easeOut,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: filter == selected
                          ? palette.surface
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(11),
                      boxShadow: filter == selected
                          ? [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.06),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ]
                          : null,
                    ),
                    child: Text(
                      '${labelOf(filter)} (${countOf(filter)})',
                      textAlign: TextAlign.center,
                      style: textTheme.labelLarge?.copyWith(
                        fontSize: 13.5,
                        color: filter == selected ? palette.ink : palette.muted,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
