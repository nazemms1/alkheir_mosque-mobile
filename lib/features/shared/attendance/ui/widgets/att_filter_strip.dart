part of '../pages/attendance_screen.dart';

/// شرائح الفلترة تحمل عدد كل حالة، فهي ملخّص التفصيل والفلتر معًا.
/// حالات الأعذار الفرعية لا تظهر إلا إن وُجد لها سجل.
class _FilterStrip extends StatelessWidget {
  final AttendanceStatus? selected;
  final Map<AttendanceStatus, int> counts;
  final int total;
  final ValueChanged<AttendanceStatus?> onSelect;
  const _FilterStrip({
    required this.selected,
    required this.counts,
    required this.total,
    required this.onSelect,
  });

  static const _alwaysShown = {
    AttendanceStatus.present,
    AttendanceStatus.absent,
    AttendanceStatus.late,
  };

  @override
  Widget build(BuildContext context) {
    final statuses = AttendanceStatus.values.where((s) =>
        _alwaysShown.contains(s) || (counts[s] ?? 0) > 0 || s == selected);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          _Chip(
            label: context.l10n.all,
            count: total,
            dot: null,
            active: selected == null,
            onTap: () => onSelect(null),
          ),
          for (final s in statuses)
            _Chip(
              label: _statusStyle(context, s).label,
              count: counts[s] ?? 0,
              dot: _statusStyle(context, s).color,
              active: selected == s,
              onTap: () => onSelect(s),
            ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final int count;
  final Color? dot;
  final bool active;
  final VoidCallback onTap;
  const _Chip({
    required this.label,
    required this.count,
    required this.dot,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final fg = active ? c.onPrimary : c.textPrimary;
    final radius = BorderRadius.circular(22);
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: Semantics(
        button: true,
        selected: active,
        child: Material(
          color: active ? c.primary : c.card,
          borderRadius: radius,
          child: InkWell(
            borderRadius: radius,
            onTap: () {
              HapticFeedback.selectionClick();
              onTap();
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              constraints: const BoxConstraints(minHeight: 40),
              padding: const EdgeInsetsDirectional.fromSTEB(14, 8, 10, 8),
              decoration: BoxDecoration(
                borderRadius: radius,
                border: Border.all(color: active ? c.primary : c.border),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (dot != null) ...[
                    Container(
                      width: 8,
                      height: 8,
                      decoration:
                          BoxDecoration(color: dot, shape: BoxShape.circle),
                    ),
                    const SizedBox(width: 6),
                  ],
                  Text(
                    label,
                    style: context.textTheme.labelMedium?.copyWith(
                      color: fg,
                      fontWeight: active ? FontWeight.w700 : FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
                    decoration: BoxDecoration(
                      color:
                          active ? c.onPrimary.withValues(alpha: 0.2) : c.field,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '$count',
                      style: context.textTheme.labelSmall?.copyWith(
                        color: fg,
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
