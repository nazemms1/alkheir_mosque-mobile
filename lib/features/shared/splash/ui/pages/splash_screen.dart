import 'package:alkheir_mosque/app/core/l10n/l10n_gateway.dart';
import 'package:alkheir_mosque/app/core/session/auth_session.dart';
import 'package:alkheir_mosque/ui/app_routes.dart';
import 'package:alkheir_mosque/ui/font_size.dart';
import 'package:alkheir_mosque/ui/themes/app_style.dart';
import 'package:alkheir_mosque/ui/themes/theme_extension.dart';
import 'package:alkheir_mosque/ui/widgets/brand_logo.dart';
import 'package:alkheir_mosque/ui/widgets/geometric_pattern.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// شاشة البداية: لحظة هوية قصيرة تُغطّي استرجاع الجلسة، ثم تنتقل فور جاهزيتها.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  /// أقصر مدة تظهر فيها الهوية حتى لا تومض الشاشة عند سرعة الاسترجاع.
  static const _minBrandTime = Duration(seconds: 2);

  @override
  void initState() {
    super.initState();
    _boot();
  }

  Future<void> _boot() async {
    final minimum = Future<void>.delayed(_minBrandTime);
    final notifier = ref.read(authSessionProvider.notifier);
    // استرجاع الجلسة المحفوظة إلى المزوّد المركزي قبل الدخول للتطبيق
    final restored = await notifier.restore();
    // تحديث الصلاحيات من الخادم قبل فتح التطبيق؛ عند تعذّر الاتصال تبقى الجلسة المحفوظة.
    final token = restored == null ? null : await notifier.refreshFromServer();
    await minimum;
    if (!mounted) return;
    if (token != null) {
      context.go(AppRoutes.mainShellRoute, extra: token);
    } else {
      context.go(AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    // عند تفعيل "تقليل الحركة" تظهر العناصر في حالتها النهائية مباشرة.
    final still = MediaQuery.disableAnimationsOf(context);
    Animate enter(Widget child, Duration delay) => child
        .animate(autoPlay: !still, value: still ? 1 : 0)
        .fadeIn(delay: delay, duration: 500.ms, curve: Curves.easeOut)
        .slideY(
          begin: 0.15,
          end: 0,
          delay: delay,
          duration: 500.ms,
          curve: Curves.easeOutCubic,
        );

    return Scaffold(
      backgroundColor: colors.bgDeep,
      body: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    colors.surfaceBlackGreen,
                    colors.brandDeep,
                    colors.surfaceBlackGreen,
                  ],
                ),
              ),
            ),
          ),
          // النقش الهندسي — العنصر المميّز للهوية، ثابت وخافت.
          const Positioned.fill(child: GeometricPattern(opacity: 0.05)),
          // هالة ثابتة خلف الشعار بدل النبض المتكرر.
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, -0.12),
                  radius: 0.7,
                  colors: [
                    colors.primaryGlow.withValues(alpha: 0.28),
                    colors.primaryGlow.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const BrandLogo(size: 120)
                        .animate(autoPlay: !still, value: still ? 1 : 0)
                        .fadeIn(duration: 450.ms, curve: Curves.easeOut)
                        .scale(
                          begin: const Offset(0.9, 0.9),
                          end: const Offset(1, 1),
                          duration: 600.ms,
                          curve: Curves.easeOutBack,
                        ),
                    const SizedBox(height: 28),
                    enter(
                      Text(
                        context.l10n.alKhairMosque,
                        textAlign: TextAlign.center,
                        style: appTextStyle(
                          fontSize: FontSize.displayLarge,
                          fontWeight: FontWeight.w800,
                          color: colors.textOnDark,
                        ),
                      ),
                      200.ms,
                    ),
                    const SizedBox(height: 8),
                    enter(
                      Text(
                        context.l10n.educationalPortal,
                        textAlign: TextAlign.center,
                        style: appTextStyle(
                          fontSize: FontSize.bodyLarge,
                          fontWeight: FontWeight.w600,
                          color: colors.goldLight,
                          letterSpacing: 0.4,
                        ),
                      ),
                      320.ms,
                    ),
                  ],
                ),
              ),
            ),
          ),
          // مؤشر غير محدد يظهر فقط إن تأخّر الاسترجاع عن لحظة الهوية.
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: SafeArea(
              minimum: const EdgeInsets.only(bottom: 48),
              child: Center(
                child: SizedBox(
                  width: 96,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: LinearProgressIndicator(
                      minHeight: 3,
                      semanticsLabel: context.l10n.loading,
                      backgroundColor:
                          colors.glassBorder.withValues(alpha: 0.15),
                      valueColor: AlwaysStoppedAnimation(colors.gold),
                    ),
                  ),
                ).animate().fadeIn(delay: _minBrandTime, duration: 300.ms),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
