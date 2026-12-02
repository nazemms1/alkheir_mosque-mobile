part of '../pages/attendance_screen.dart';

/// رأس الشاشة: حلقة ذهبية واحدة للنسبة، وعدد أيام الحضور بجانبها.
/// تفصيل الحالات يظهر في شرائح الفلترة أسفله فلا يتكرر هنا.
class _SummaryHero extends StatelessWidget {
  final int present, total;
  final double rate;
  const _SummaryHero(
      {required this.present, required this.total, required this.rate});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final t = context.textTheme;
    return Container(
      decoration: BoxDecoration(gradient: c.gradientHero),
      child: Stack(
        children: [
          const Positioned.fill(child: GeometricPattern(opacity: 0.05)),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
            child: Row(
              children: [
                _ArcProgress(rate: rate),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(context.l10n.attendanceDays,
                          style:
                              t.labelMedium?.copyWith(color: c.textOnDarkSub)),
                      const SizedBox(height: 2),
                      Text(
                        '$present',
                        style: t.displaySmall?.copyWith(
                          color: c.textOnDark,
                          fontSize: FontSize.displayLarge,
                          fontWeight: FontWeight.w800,
                          height: 1.15,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(context.l10n.outOfSchoolDays(total),
                          style: t.bodySmall?.copyWith(color: c.textOnDarkSub)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ArcProgress extends StatelessWidget {
  final double rate;
  const _ArcProgress({required this.rate});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final pct = (rate * 100).round();
    return Semantics(
      label: '${context.l10n.attendanceRate} $pct%',
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: 104,
        child: CustomPaint(
          painter: _ArcPainter(
            rate: rate.clamp(0.0, 1.0),
            track: c.glassWhite,
            gold: c.gold,
            goldLight: c.goldLight,
          ),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('$pct%',
                    style: context.textTheme.titleLarge?.copyWith(
                      color: c.textOnDark,
                      fontSize: FontSize.headlineLarge,
                      fontWeight: FontWeight.w800,
                      height: 1.1,
                    )),
                Text(context.l10n.attendance,
                    style: context.textTheme.bodySmall
                        ?.copyWith(color: c.textOnDarkSub)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ArcPainter extends CustomPainter {
  final double rate;
  final Color track, gold, goldLight;
  const _ArcPainter({
    required this.rate,
    required this.track,
    required this.gold,
    required this.goldLight,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 9.0;
    final center = size.center(Offset.zero);
    final radius = size.width / 2 - stroke / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, paint..color = track);
    if (rate > 0) {
      canvas.drawArc(
        rect,
        -math.pi / 2,
        2 * math.pi * rate,
        false,
        paint
          ..shader =
              LinearGradient(colors: [gold, goldLight]).createShader(rect),
      );
    }
  }

  @override
  bool shouldRepaint(_ArcPainter old) =>
      old.rate != rate ||
      old.track != track ||
      old.gold != gold ||
      old.goldLight != goldLight;
}
