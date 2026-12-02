part of '../pages/points_screen.dart';

// ─── قائمة من PointRecord (قديمة / fallback) ─────────────────────────────────
class _PointsList extends StatelessWidget {
  final List<PointRecord> records;
  const _PointsList({required this.records});

  @override
  Widget build(BuildContext context) {
    if (records.isEmpty) {
      return _ScrollableEmpty(
          icon: Icons.star_border_rounded, text: context.l10n.noPointsYet);
    }
    return ListView.builder(
      physics:
          const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 120),
      itemCount: records.length,
      itemBuilder: (context, i) {
        final r = records[i];
        final color =
            r.isBonus ? context.appColors.gold : context.appColors.primaryLight;
        return _stagger(
          context,
          _PointRow(
            icon: r.isBonus ? Icons.card_giftcard_rounded : Icons.star_rounded,
            color: color,
            title: r.reason,
            date: r.date,
            tag: r.isBonus ? context.l10n.bonus : context.l10n.save,
            points: r.points,
          ),
          i,
        );
      },
    );
  }
}

// ─── قائمة من PointEntry (من الـ API) ────────────────────────────────────────
class _PointEntriesList extends StatelessWidget {
  final List<PointEntry> entries;
  const _PointEntriesList({required this.entries});

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) {
      return _ScrollableEmpty(
          icon: Icons.star_border_rounded, text: context.l10n.noPointsYet);
    }
    final c = context.appColors;
    final l = context.l10n;
    final styles = {
      'memorization': (c.primaryLight, l.save, Icons.menu_book_rounded),
      'assessment': (c.info, l.evaluation, Icons.quiz_rounded),
      'system': (c.success, l.system2, Icons.check_circle_rounded),
      'manual': (c.gold, l.manual, Icons.card_giftcard_rounded),
    };
    return ListView.builder(
      physics:
          const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 120),
      itemCount: entries.length,
      itemBuilder: (context, i) {
        final e = entries[i];
        final s = styles[e.pointTypeCategory] ??
            (c.gold, e.pointTypeName, Icons.star_rounded);
        return _stagger(
          context,
          _PointRow(
            icon: s.$3,
            color: s.$1,
            title: e.notes ?? e.pointTypeName,
            date: e.enteredAt,
            tag: s.$2,
            extra: e.policyName,
            points: e.points,
          ),
          i,
        );
      },
    );
  }
}

/// صف نقطة واحد — مشترك بين مصدري البيانات.
class _PointRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final DateTime date;
  final String tag;
  final String? extra;
  final int points;
  const _PointRow({
    required this.icon,
    required this.color,
    required this.title,
    required this.date,
    required this.tag,
    required this.points,
    this.extra,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final t = context.textTheme;
    final ink = context.onTint(color);
    final dateStr = DateFormat('d MMM yyyy', AppLanguage.intlCode).format(date);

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
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: ink, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: t.titleSmall?.copyWith(
                        color: c.textPrimary, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(tag,
                          style: t.labelSmall?.copyWith(
                              color: ink, fontWeight: FontWeight.w700)),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        extra == null ? dateStr : '$dateStr · $extra',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.bodySmall?.copyWith(color: c.textSecondary),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            points >= 0 ? '+$points' : '$points',
            textDirection: TextDirection.ltr,
            style: t.titleLarge?.copyWith(
              color: points >= 0 ? ink : context.onTint(c.error),
              fontSize: FontSize.headline,
              fontWeight: FontWeight.w800,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
