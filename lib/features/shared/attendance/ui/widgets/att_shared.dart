part of '../pages/attendance_screen.dart';

typedef _StatusStyle = ({String label, Color color, IconData icon});

/// تسمية ولون وأيقونة كل حالة حضور — مصدر واحد للفلاتر والبطاقات.
_StatusStyle _statusStyle(BuildContext context, AttendanceStatus s) {
  final c = context.appColors;
  final l = context.l10n;
  return switch (s) {
    AttendanceStatus.present => (
        label: l.present2,
        color: c.attPresent,
        icon: Icons.check_circle_rounded
      ),
    AttendanceStatus.absent => (
        label: l.absent2,
        color: c.attAbsent,
        icon: Icons.cancel_rounded
      ),
    AttendanceStatus.late => (
        label: l.late3,
        color: c.attLate,
        icon: Icons.schedule_rounded
      ),
    AttendanceStatus.excused => (
        label: l.excused,
        color: c.attExcused,
        icon: Icons.info_rounded
      ),
    AttendanceStatus.excusedEarlyDeparture => (
        label: l.earlyDeparture,
        color: c.attExcusedEarlyDep,
        icon: Icons.directions_walk_rounded
      ),
    AttendanceStatus.excusedAbsence => (
        label: l.excusedAbsence,
        color: c.attExcusedAbsence,
        icon: Icons.event_busy_rounded
      ),
  };
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String text;
  const _EmptyState({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) =>
      AdminEmptyState(icon: icon, title: text);
}
