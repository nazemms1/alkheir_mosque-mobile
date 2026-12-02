part of '../pages/attendance_screen.dart';

/// عنوان شهر يفصل مجموعات السجلات.
class _MonthHeader extends StatelessWidget {
  final DateTime month;
  const _MonthHeader({required this.month});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(4, 16, 4, 10),
      child: Semantics(
        header: true,
        child: Text(
          DateFormat.yMMMM(AppLanguage.intlCode).format(month),
          style: context.textTheme.titleSmall?.copyWith(
            color: context.appColors.textSecondary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _AttendanceTile extends StatelessWidget {
  final AttendanceRecord record;
  const _AttendanceTile({required this.record});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final t = context.textTheme;
    final s = _statusStyle(context, record.status);
    final ink = context.onTint(s.color);
    final weekday = DateFormat.EEEE(AppLanguage.intlCode).format(record.date);
    final note = record.note?.trim();

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.border),
      ),
      child: Row(
        children: [
          // اليوم من الشهر — الشهر نفسه في العنوان أعلى المجموعة.
          Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: c.field,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              DateFormat.d(AppLanguage.intlCode).format(record.date),
              style: t.titleLarge?.copyWith(
                color: c.textPrimary,
                fontSize: FontSize.headline,
                fontWeight: FontWeight.w800,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(weekday,
                    style: t.titleMedium?.copyWith(
                        color: c.textPrimary, fontWeight: FontWeight.w700)),
                if (note != null && note.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(note,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: t.bodySmall?.copyWith(color: c.textSecondary)),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsetsDirectional.fromSTEB(8, 5, 10, 5),
            decoration: BoxDecoration(
              color: s.color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(s.icon, size: 16, color: ink),
                const SizedBox(width: 4),
                Text(s.label,
                    style: t.labelMedium
                        ?.copyWith(color: ink, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
