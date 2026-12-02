import 'dart:math' as math;

import 'package:alkheir_mosque/app/core/l10n/l10n_gateway.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:alkheir_mosque/ui/font_size.dart';
import 'package:alkheir_mosque/ui/themes/theme_extension.dart';
import 'package:alkheir_mosque/ui/widgets/admin_ui.dart';
import 'package:alkheir_mosque/ui/widgets/geometric_pattern.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:alkheir_mosque/features/shared/students/domain/entities/student_entity.dart';
import 'package:alkheir_mosque/features/shared/points/ui/providers/student_points_controller.dart';
import 'package:alkheir_mosque/ui/widgets/rating_badge.dart';
import 'package:alkheir_mosque/app/core/i18n/app_language.dart';

part '../widgets/pts_hero.dart';
part '../widgets/pts_points_list.dart';
part '../widgets/pts_evaluations_list.dart';

class PointsScreen extends ConsumerStatefulWidget {
  final List<PointRecord> pointRecords;
  final List<EvaluationRecord> evaluations;
  final int totalPoints;
  final int? studentId;

  const PointsScreen({
    super.key,
    required this.pointRecords,
    required this.evaluations,
    required this.totalPoints,
    this.studentId,
  });

  @override
  ConsumerState<PointsScreen> createState() => _PointsScreenState();
}

class _PointsScreenState extends ConsumerState<PointsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tab;
  StudentPointsControllerProvider get _provider =>
      studentPointsControllerProvider(widget.studentId);

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final api = ref.watch(_provider);
    final apiEntries = api.valueOrNull ?? const <PointEntry>[];
    // النقاط الفعلية: من الـ API إن وُجدت، وإلا الـ fallback.
    final records = apiEntries.isNotEmpty
        ? apiEntries.map((e) => e.toPointRecord()).toList()
        : widget.pointRecords;
    final total = apiEntries.isNotEmpty
        ? apiEntries.fold(0, (s, e) => s + e.points)
        : widget.totalPoints;
    // الأحدث أولًا: وليّ الأمر يسأل عن آخر تقييم قبل غيره.
    final evaluations = [...widget.evaluations]
      ..sort((a, b) => b.date.compareTo(a.date));
    final animate = !MediaQuery.disableAnimationsOf(context);

    final hero = _PointsHero(total: total, records: records);
    return Column(
      children: [
        animate
            ? hero.animate().fadeIn(duration: 400.ms).slideY(
                begin: -0.03, end: 0, duration: 400.ms, curve: Curves.easeOut)
            : hero,
        _SegmentedTabs(
          controller: _tab,
          labels: [context.l10n.pointsLog, context.l10n.assessments],
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => ref.refresh(_provider.future),
            color: context.appColors.primary,
            // the lists sit one level down, inside the TabBarView's PageView.
            notificationPredicate: (n) => n.depth == 1,
            child: TabBarView(
              controller: _tab,
              children: [
                // المؤشر فقط عند غياب أي بيانات؛ أثناء السحب للتحديث تبقى القائمة.
                api.isLoading && apiEntries.isEmpty
                    ? const Center(child: CircularProgressIndicator())
                    : apiEntries.isNotEmpty
                        ? _PointEntriesList(entries: apiEntries)
                        : _PointsList(records: records),
                _EvaluationsList(evaluations: evaluations),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// مبدّل التبويبين بشكل شريحة مقسّمة بدل الخط السفلي.
class _SegmentedTabs extends StatelessWidget {
  final TabController controller;
  final List<String> labels;
  const _SegmentedTabs({required this.controller, required this.labels});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Container(
        height: 48,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: c.field,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: c.border),
        ),
        child: TabBar(
          controller: controller,
          dividerColor: Colors.transparent,
          indicatorSize: TabBarIndicatorSize.tab,
          indicator: BoxDecoration(
            color: c.primary,
            borderRadius: BorderRadius.circular(10),
          ),
          splashBorderRadius: BorderRadius.circular(10),
          labelColor: c.onPrimary,
          unselectedLabelColor: c.textSecondary,
          labelStyle: context.textTheme.labelLarge
              ?.copyWith(fontWeight: FontWeight.w700),
          unselectedLabelStyle: context.textTheme.labelLarge
              ?.copyWith(fontWeight: FontWeight.w600),
          tabs: [for (final l in labels) Tab(height: 40, text: l)],
        ),
      ),
    );
  }
}

/// حالة فارغة قابلة للسحب حتى يعمل التحديث بالسحب.
class _ScrollableEmpty extends StatelessWidget {
  final IconData icon;
  final String text;
  const _ScrollableEmpty({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: SizedBox(
          height: box.maxHeight,
          child: AdminEmptyState(icon: icon, title: text),
        ),
      ),
    );
  }
}

/// تتابع ظهور قصير ومحدود حتى لا تتأخر القوائم الطويلة.
Widget _stagger(BuildContext context, Widget child, int i) {
  if (MediaQuery.disableAnimationsOf(context)) return child;
  return child
      .animate()
      .fadeIn(delay: (math.min(i, 8) * 30).ms, duration: 250.ms)
      .slideY(begin: 0.06, end: 0, curve: Curves.easeOutCubic);
}
