part of '../pages/points_screen.dart';

/// قائمة التقييمات: ملخّص التوزيع أولًا، ثم البطاقات مقسّمة حسب الشهر.
class _EvaluationsList extends StatelessWidget {
  /// مرتّبة من الأحدث للأقدم.
  final List<EvaluationRecord> evaluations;
  const _EvaluationsList({required this.evaluations});

  @override
  Widget build(BuildContext context) {
    if (evaluations.isEmpty) {
      return _ScrollableEmpty(
          icon: Icons.assessment_outlined, text: context.l10n.noAssessmentsYet);
    }

    // DateTime = عنوان شهر، وغيره تقييم.
    final items = <Object>[];
    DateTime? month;
    for (final e in evaluations) {
      if (month == null ||
          month.year != e.date.year ||
          month.month != e.date.month) {
        month = DateTime(e.date.year, e.date.month);
        items.add(month);
      }
      items.add(e);
    }

    return ListView.builder(
      physics:
          const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 120),
      itemCount: items.length + 1,
      itemBuilder: (context, i) {
        if (i == 0) return _RatingSummary(evaluations: evaluations);
        final item = items[i - 1];
        return _stagger(
          context,
          item is DateTime
              ? _MonthHeader(month: item)
              : _EvalCard(eval: item as EvaluationRecord),
          i,
        );
      },
    );
  }
}

/// شريط توزيع التقديرات + مفتاح بالأعداد (اللون ليس الدلالة الوحيدة).
class _RatingSummary extends StatelessWidget {
  final List<EvaluationRecord> evaluations;
  const _RatingSummary({required this.evaluations});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final t = context.textTheme;
    final counts = <EvaluationRating, int>{};
    for (final e in evaluations) {
      counts[e.rating] = (counts[e.rating] ?? 0) + 1;
    }
    final present = EvaluationRating.values.where((r) => counts[r] != null);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(context.l10n.assessments,
                    style: t.titleMedium?.copyWith(
                        color: c.textPrimary, fontWeight: FontWeight.w700)),
              ),
              Text('${evaluations.length}',
                  style: t.titleLarge?.copyWith(
                    color: c.textPrimary,
                    fontWeight: FontWeight.w800,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  )),
            ],
          ),
          const SizedBox(height: 12),
          ExcludeSemantics(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: SizedBox(
                height: 10,
                child: Row(
                  children: [
                    for (final r in present)
                      Expanded(
                        flex: counts[r]!,
                        child: Container(
                          margin: const EdgeInsetsDirectional.only(end: 2),
                          color: r.color(context),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 16,
            runSpacing: 8,
            children: [
              for (final r in present)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                          color: r.color(context), shape: BoxShape.circle),
                    ),
                    const SizedBox(width: 6),
                    Text(r.label,
                        style:
                            t.labelMedium?.copyWith(color: c.textSecondary)),
                    const SizedBox(width: 4),
                    Text('${counts[r]}',
                        style: t.labelMedium?.copyWith(
                          color: c.textPrimary,
                          fontWeight: FontWeight.w700,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        )),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MonthHeader extends StatelessWidget {
  final DateTime month;
  const _MonthHeader({required this.month});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(4, 20, 4, 10),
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

class _EvalCard extends StatelessWidget {
  final EvaluationRecord eval;
  const _EvalCard({required this.eval});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final t = context.textTheme;
    final date = DateFormat.MMMMEEEEd(AppLanguage.intlCode).format(eval.date);
    final comment = eval.teacherComment.trim();

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(eval.subject,
                        style: t.titleMedium?.copyWith(
                            color: c.textPrimary, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text(date,
                        style: t.bodySmall?.copyWith(color: c.textSecondary)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              RatingBadge(rating: eval.rating),
            ],
          ),
          if (comment.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: c.field,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.format_quote_rounded,
                          size: 16, color: c.primary),
                      const SizedBox(width: 4),
                      Text(context.l10n.teacherSNote,
                          style: t.labelMedium?.copyWith(
                              color: c.textSecondary,
                              fontWeight: FontWeight.w600)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(comment,
                      style: t.bodyMedium
                          ?.copyWith(color: c.textPrimary, height: 1.6)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
