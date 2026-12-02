part of '../pages/points_screen.dart';

/// رأس الشاشة: المجموع الذهبي هو العنصر الأبرز، وتحته تفصيل مختصر.
class _PointsHero extends StatelessWidget {
  final int total;
  final List<PointRecord> records;
  const _PointsHero({required this.total, required this.records});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final t = context.textTheme;
    final bonus =
        records.where((r) => r.isBonus).fold<int>(0, (s, r) => s + r.points);
    final earned =
        records.where((r) => !r.isBonus).fold<int>(0, (s, r) => s + r.points);

    return Container(
      decoration: BoxDecoration(gradient: c.gradientHero),
      child: Stack(
        children: [
          const Positioned.fill(child: GeometricPattern(opacity: 0.05)),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: c.gradientGold,
                        boxShadow: [
                          BoxShadow(
                              color: c.gold.withValues(alpha: 0.35),
                              blurRadius: 18),
                        ],
                      ),
                      child: const Icon(Icons.star_rounded,
                          color: Colors.white, size: 30),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Semantics(
                        label: '${context.l10n.totalPoints} $total',
                        excludeSemantics: true,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(context.l10n.totalPoints,
                                style: t.labelMedium
                                    ?.copyWith(color: c.textOnDarkSub)),
                            Text(
                              '$total',
                              style: t.displaySmall?.copyWith(
                                color: c.goldLight,
                                fontSize: FontSize.displayLarge,
                                fontWeight: FontWeight.w800,
                                height: 1.15,
                                fontFeatures: const [
                                  FontFeature.tabularFigures()
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _MiniStat(
                        icon: Icons.menu_book_rounded,
                        label: context.l10n.memorizationPoints,
                        value: earned,
                        color: c.primaryGlow),
                    const SizedBox(width: 8),
                    _MiniStat(
                        icon: Icons.card_giftcard_rounded,
                        label: context.l10n.bonusPoints,
                        value: bonus,
                        color: c.goldLight),
                    const SizedBox(width: 8),
                    _MiniStat(
                        icon: Icons.receipt_long_rounded,
                        label: context.l10n.numberOfEntries,
                        value: records.length,
                        color: c.textOnDark),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final IconData icon;
  final String label;
  final int value;
  final Color color;
  const _MiniStat(
      {required this.icon,
      required this.label,
      required this.value,
      required this.color});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final t = context.textTheme;
    return Expanded(
      child: Semantics(
        label: '$label $value',
        excludeSemantics: true,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
          decoration: BoxDecoration(
            color: c.glassWhite,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: c.glassBorder),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, color: color, size: 16),
                  const SizedBox(width: 6),
                  Text('$value',
                      style: t.titleLarge?.copyWith(
                        color: c.textOnDark,
                        fontWeight: FontWeight.w800,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      )),
                ],
              ),
              const SizedBox(height: 2),
              Text(label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: t.bodySmall?.copyWith(color: c.textOnDarkSub)),
            ],
          ),
        ),
      ),
    );
  }
}
