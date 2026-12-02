part of '../pages/home_screen.dart';

class _MemorizationCard extends StatelessWidget {
  final ChildData child;
  final VoidCallback onTap;
  const _MemorizationCard({required this.child, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final p = child.memorizationProgress;
    final pct = p.percentage.clamp(0.0, 1.0);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              context.appColors.surfaceDeepGreen,
              context.appColors.brandMid,
              Color(0xFF1A6622)
            ],
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
          ),
          borderRadius: BorderRadius.circular(26),
          boxShadow: [
            BoxShadow(
              color: context.appColors.brandPrimary.withValues(alpha: 0.25),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned.fill(
                child: GeometricPattern(
                    color: context.appColors.gold, opacity: 0.08)),
            Column(
              children: [
                _MemCardHeader(p: p, pct: pct),
                if (p.sections.isNotEmpty) _MemCardLastSection(p: p),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MemCardHeader extends StatelessWidget {
  final MemorizationProgress p;
  final double pct;
  const _MemCardHeader({required this.p, required this.pct});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: context.appColors.gold.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: context.appColors.gold.withValues(alpha: 0.4)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.auto_awesome_rounded,
                        color: context.appColors.gold, size: 12),
                    const SizedBox(width: 5),
                    Text(context.l10n.memorizationProgress,
                        style: TextStyle(
                          color: context.appColors.goldLight,
                          fontSize: FontSize.caption,
                          fontWeight: FontWeight.w700,
                          fontFamily: 'Dubai',
                        )),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Text(p.currentSurah,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: FontSize.headline,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'Dubai',
                  )),
              const SizedBox(height: 4),
              Text(
                context.l10n.juzOfPages(
                    p.currentJuz, p.totalPagesMemorized, p.totalQuranPages),
                style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.65),
                    fontSize: FontSize.caption,
                    fontFamily: 'Dubai'),
              ),
              const SizedBox(height: 18),
              _GlowProgressBar(pct: pct),
              const SizedBox(height: 8),
              Text(context.l10n.ofTheHolyQuran((pct * 100).toStringAsFixed(1)),
                  style: TextStyle(
                    color: context.appColors.goldLight,
                    fontSize: FontSize.caption,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Dubai',
                  )),
            ],
          ),
        ),
        const SizedBox(width: 20),
        _MemCircularIndicator(pct: pct),
      ],
    );
  }
}

class _GlowProgressBar extends StatelessWidget {
  final double pct;
  const _GlowProgressBar({required this.pct});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          height: 10,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(5),
          ),
        ),
        FractionallySizedBox(
          widthFactor: pct,
          child: Container(
            height: 10,
            decoration: BoxDecoration(
              gradient: context.appColors.gradientGold,
              borderRadius: BorderRadius.circular(5),
              boxShadow: [
                BoxShadow(
                    color: context.appColors.gold.withValues(alpha: 0.7),
                    blurRadius: 10)
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _MemCircularIndicator extends StatelessWidget {
  final double pct;
  const _MemCircularIndicator({required this.pct});

  @override
  Widget build(BuildContext context) {
    return CircularPercentIndicator(
      radius: 52,
      lineWidth: 8,
      percent: pct,
      center: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('${(pct * 100).toStringAsFixed(0)}%',
              style: const TextStyle(
                color: Colors.white,
                fontSize: FontSize.bodyLarge,
                fontWeight: FontWeight.w800,
                fontFamily: 'Dubai',
              )),
          Text(context.l10n.completed,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.55),
                fontSize: FontSize.caption,
                fontFamily: 'Dubai',
              )),
        ],
      ),
      progressColor: context.appColors.gold,
      backgroundColor: Colors.white.withValues(alpha: 0.12),
      circularStrokeCap: CircularStrokeCap.round,
    );
  }
}

class _MemCardLastSection extends StatelessWidget {
  final MemorizationProgress p;
  const _MemCardLastSection({required this.p});

  @override
  Widget build(BuildContext context) {
    // Find the most recent section that has recited pages
    final active = p.sections.lastWhere(
      (s) => s.sessions.isNotEmpty,
      orElse: () => p.sections.last,
    );
    final lastSession =
        active.sessions.isNotEmpty ? active.sessions.last : null;
    return Column(
      children: [
        const SizedBox(height: 16),
        Container(height: 1, color: Colors.white.withValues(alpha: 0.1)),
        const SizedBox(height: 14),
        Row(
          children: [
            Icon(Icons.history_rounded,
                color: Colors.white.withValues(alpha: 0.55), size: 14),
            const SizedBox(width: 6),
            Text(context.l10n.lastRecitation,
                style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.55),
                    fontSize: FontSize.caption,
                    fontFamily: 'Dubai')),
            Expanded(
              child: Text(
                lastSession != null
                    ? context.l10n.p4(lastSession.fromPage, lastSession.toPage,
                        active.juzName)
                    : active.juzName,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: FontSize.caption,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Dubai',
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            // دلالة أن البطاقة قابلة للضغط.
            Icon(Icons.arrow_forward_ios_rounded,
                color: context.appColors.goldLight, size: 14),
          ],
        ),
      ],
    );
  }
}
