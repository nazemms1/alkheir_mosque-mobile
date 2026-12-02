import 'dart:math' as math;

import 'package:alkheir_mosque/app/core/l10n/l10n_gateway.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:alkheir_mosque/ui/font_size.dart';
import 'package:alkheir_mosque/ui/themes/theme_extension.dart';
import 'package:alkheir_mosque/ui/widgets/admin_ui.dart';
import 'package:alkheir_mosque/ui/widgets/geometric_pattern.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:alkheir_mosque/features/shared/students/domain/entities/student_entity.dart';
import 'package:alkheir_mosque/features/shared/attendance/ui/providers/student_attendance_records_controller.dart';
import 'package:alkheir_mosque/app/core/i18n/app_language.dart';

part '../widgets/att_summary_hero.dart';
part '../widgets/att_filter_strip.dart';
part '../widgets/att_tile.dart';
part '../widgets/att_shared.dart';

class AttendanceScreen extends ConsumerStatefulWidget {
  final List<AttendanceRecord> records;
  final int? studentId;
  final bool shrinkWrap;
  const AttendanceScreen({
    super.key,
    required this.records,
    this.studentId,
    this.shrinkWrap = false,
  });

  @override
  ConsumerState<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends ConsumerState<AttendanceScreen> {
  AttendanceStatus? _filter;

  StudentAttendanceRecordsControllerProvider get _provider =>
      studentAttendanceRecordsControllerProvider(widget.studentId);

  @override
  Widget build(BuildContext context) {
    final api = ref.watch(_provider);
    final apiRecords = api.valueOrNull ?? const <AttendanceRecord>[];
    // الأحدث أولًا: وليّ الأمر يسأل عن آخر الأيام قبل غيرها.
    final records = [...apiRecords.isNotEmpty ? apiRecords : widget.records]
      ..sort((a, b) => b.date.compareTo(a.date));

    final counts = <AttendanceStatus, int>{};
    for (final r in records) {
      counts[r.status] = (counts[r.status] ?? 0) + 1;
    }
    final total = records.length;
    final present = counts[AttendanceStatus.present] ?? 0;
    final rate = total == 0 ? 0.0 : present / total;

    final filtered = _filter == null
        ? records
        : records.where((r) => r.status == _filter).toList();

    // سجلات مقسّمة حسب الشهر: DateTime = عنوان شهر، وغيره سجل.
    final items = <Object>[];
    DateTime? month;
    for (final r in filtered) {
      if (month == null ||
          month.year != r.date.year ||
          month.month != r.date.month) {
        month = DateTime(r.date.year, r.date.month);
        items.add(month);
      }
      items.add(r);
    }

    final animate = !MediaQuery.disableAnimationsOf(context);

    return RefreshIndicator(
      onRefresh: () => ref.refresh(_provider.future),
      color: context.appColors.primary,
      child: CustomScrollView(
        shrinkWrap: widget.shrinkWrap,
        physics: widget.shrinkWrap
            ? const NeverScrollableScrollPhysics()
            : const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics()),
        slivers: [
          SliverToBoxAdapter(
            child: _SummaryHero(present: present, total: total, rate: rate),
          ),
          SliverPadding(
            padding: const EdgeInsets.only(top: 16, bottom: 4),
            sliver: SliverToBoxAdapter(
              child: _FilterStrip(
                selected: _filter,
                counts: counts,
                total: total,
                onSelect: (s) => setState(() => _filter = s),
              ),
            ),
          ),
          // المؤشر فقط عند غياب أي بيانات؛ أثناء السحب للتحديث تبقى القائمة.
          if (api.isLoading && records.isEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(child: CircularProgressIndicator()),
            )
          else if (items.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: _EmptyState(
                icon: Icons.event_available_rounded,
                text: context.l10n.noRecordsMatchThisFilter,
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 120),
              sliver: SliverList.builder(
                itemCount: items.length,
                itemBuilder: (_, i) {
                  final item = items[i];
                  final Widget child = item is DateTime
                      ? _MonthHeader(month: item)
                      : _AttendanceTile(record: item as AttendanceRecord);
                  if (!animate) return child;
                  // تتابع قصير ومحدود حتى لا تتأخر القوائم الطويلة.
                  return child
                      .animate(key: ValueKey('$_filter-$i'))
                      .fadeIn(delay: (math.min(i, 8) * 30).ms, duration: 250.ms)
                      .slideY(begin: 0.06, end: 0, curve: Curves.easeOutCubic);
                },
              ),
            ),
        ],
      ),
    );
  }
}
