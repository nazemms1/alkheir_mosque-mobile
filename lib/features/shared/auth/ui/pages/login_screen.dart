import 'package:alkheir_mosque/app/core/l10n/l10n_gateway.dart';
import 'package:alkheir_mosque/ui/app_routes.dart';
import 'package:go_router/go_router.dart';
import 'package:alkheir_mosque/ui/widgets/geometric_pattern.dart';
import 'package:alkheir_mosque/app/core/utils/reduced_motion.dart';
import 'package:alkheir_mosque/ui/themes/theme_extension.dart';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:alkheir_mosque/app/core/i18n/app_language.dart';
import 'package:alkheir_mosque/app/core/config/support_contact.dart';
import 'package:alkheir_mosque/ui/widgets/app_feedback.dart';
import 'package:alkheir_mosque/ui/widgets/brand_logo.dart';
import 'package:alkheir_mosque/features/shared/auth/ui/providers/login_controller.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _loginCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscure = true;
  bool _remember = false;

  late final AnimationController _bgCtrl;
  late final AnimationController _introCtrl;
  late final Animation<double> _fadeAnim;
  late final Animation<Offset> _slideAnim;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _bgCtrl.respectReducedMotion(context);
    if (MediaQuery.disableAnimationsOf(context)) _introCtrl.value = 1;
  }

  @override
  void initState() {
    super.initState();
    _bgCtrl =
        AnimationController(vsync: this, duration: const Duration(seconds: 8))
          ..repeat(reverse: true);
    _introCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 450))
      ..forward();
    _fadeAnim = CurvedAnimation(parent: _introCtrl, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.06), end: Offset.zero)
        .animate(
            CurvedAnimation(parent: _introCtrl, curve: Curves.easeOutCubic));
  }

  @override
  void dispose() {
    _bgCtrl.dispose();
    _introCtrl.dispose();
    _loginCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    // الزر يبقى مفعّلاً بصرياً أثناء التحميل، فنمنع الإرسال المزدوج هنا.
    if (ref.read(loginControllerProvider).isLoading) return;
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final controller = ref.read(loginControllerProvider.notifier);
    final token = await controller.login(
      login: _loginCtrl.text.trim(),
      password: _passCtrl.text,
      remember: _remember,
    );
    if (!mounted) return;
    if (token == null) {
      _showError(ref.read(loginControllerProvider).errorMessage ??
          L10nGateway.current.somethingWentWrongPleaseTry);
      return;
    }

    // التوجيه حسب الدور — MainShell يعرض الشاشات المناسبة لكل دور
    context.go(AppRoutes.mainShellRoute, extra: token);
  }

  void _showError(String message) =>
      showAppSnack(context, message, error: true);

  /// عنوان الخادم ثابت على خادم المسجد الرسمي ولا يُغيَّر من داخل التطبيق.
  /// (كان الحوار يعرض "تم الحفظ" دون أي تغيير فعلي، فاستُبدل بإشعار صريح.)
  void _showServerInfo() {
    showAppSnack(context, L10nGateway.current.serverAddressFixed);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return Scaffold(
      backgroundColor: context.appColors.bgDeep,
      body: Stack(
        children: [
          Positioned.fill(
              child: _AnimatedBackground(controller: _bgCtrl, size: size)),
          // bottom: false — اللوحة البيضاء تمتد تحت مؤشر الشاشة الرئيسية وتضيف الهامش بنفسها.
          SafeArea(
            bottom: false,
            child: CustomScrollView(
              physics: const ClampingScrollPhysics(),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              slivers: [
                SliverToBoxAdapter(
                  child: FadeTransition(
                      opacity: _fadeAnim, child: const _HeroSection()),
                ),
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: FadeTransition(
                    opacity: _fadeAnim,
                    child: SlideTransition(
                      position: _slideAnim,
                      child: _FormPanel(
                        formKey: _formKey,
                        loginCtrl: _loginCtrl,
                        passCtrl: _passCtrl,
                        obscure: _obscure,
                        loading: ref.watch(loginControllerProvider).isLoading,
                        remember: _remember,
                        onToggleObscure: () =>
                            setState(() => _obscure = !_obscure),
                        onRememberChanged: (v) =>
                            setState(() => _remember = v ?? false),
                        onLogin: _login,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // SafeArea(
          //   child: Align(
          //     alignment: AlignmentDirectional.topEnd,
          //     child: _TopActions(onServerTap: _showServerInfo),
          //   ),
          // ),
        ],
      ),
    );
  }
}

/// أزرار أعلى الشاشة: تغيير عنوان الخادم وتبديل اللغة.
class _TopActions extends ConsumerWidget {
  final VoidCallback onServerTap;
  const _TopActions({required this.onServerTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: context.l10n.changeServerAddress,
            icon: const Icon(Icons.dns_rounded, color: Colors.white70),
            onPressed: onServerTap,
          ),
          IconButton(
            tooltip: context.l10n.switchLanguage,
            icon: const Icon(Icons.translate_rounded, color: Colors.white70),
            onPressed: () =>
                ref.read(languageProvider.notifier).toggleLanguage(),
          ),
        ],
      ),
    );
  }
}

// ─── Animated Background ──────────────────────────────────────────────────────
class _AnimatedBackground extends StatelessWidget {
  final AnimationController controller;
  final Size size;
  const _AnimatedBackground({required this.controller, required this.size});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return AnimatedBuilder(
      animation: controller,
      builder: (_, __) {
        final t = controller.value;
        return Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [c.bgDeep, c.surfaceDeepGreen, c.bgDeep],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
            const Positioned.fill(child: GeometricPattern(opacity: 0.05)),
            PositionedDirectional(
              top: size.height * 0.02 + math.sin(t * math.pi) * 24,
              end: -size.width * 0.25,
              child: _GlowOrb(
                  size: size.width * 0.8,
                  color: c.primaryLight,
                  opacity: 0.18 + t * 0.07),
            ),
          ],
        );
      },
    );
  }
}

class _GlowOrb extends StatelessWidget {
  final double size;
  final Color color;
  final double opacity;
  const _GlowOrb(
      {required this.size, required this.color, required this.opacity});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [color.withValues(alpha: opacity), Colors.transparent],
        ),
      ),
    );
  }
}

// ─── Hero Section ─────────────────────────────────────────────────────────────
class _HeroSection extends StatelessWidget {
  const _HeroSection();

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 40, 32, 36),
      child: Column(
        children: [
          const BrandLogo(size: 96),
          const SizedBox(height: 20),
          Semantics(
            header: true,
            child: Text(
              context.l10n.alKhairMosque,
              textAlign: TextAlign.center,
              style: text.displayMedium?.copyWith(
                color: c.textOnDark,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 12),
          // اللمسة الذهبية الوحيدة في الشاشة — هوية المسجد (أخضر + ذهبي).
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: c.goldLight.withValues(alpha: 0.45)),
              color: c.gold.withValues(alpha: 0.12),
            ),
            child: Text(
              context.l10n.educationalPortal,
              style: text.titleSmall?.copyWith(
                color: c.goldLight,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Form Panel ───────────────────────────────────────────────────────────────
class _FormPanel extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController loginCtrl, passCtrl;
  final bool obscure, loading, remember;
  final VoidCallback onToggleObscure;
  final ValueChanged<bool?> onRememberChanged;
  final VoidCallback onLogin;

  const _FormPanel({
    required this.formKey,
    required this.loginCtrl,
    required this.passCtrl,
    required this.obscure,
    required this.loading,
    required this.remember,
    required this.onToggleObscure,
    required this.onRememberChanged,
    required this.onLogin,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final text = Theme.of(context).textTheme;
    final l10n = context.l10n;
    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      ),
      padding: EdgeInsets.fromLTRB(
          24, 32, 24, 24 + MediaQuery.paddingOf(context).bottom),
      child: AutofillGroup(
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(
                  l10n.signIn,
                  style: text.headlineLarge?.copyWith(
                    color: c.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.enterYourDetailsToFollow,
                style: text.bodyMedium?.copyWith(color: c.textSecondary),
              ),
              const SizedBox(height: 28),

              // البريد / اسم المستخدم / الهاتف
              TextFormField(
                controller: loginCtrl,
                textDirection: TextDirection.ltr,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.username],
                autocorrect: false,
                enableSuggestions: false,
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? L10nGateway.current.thisFieldIsRequired
                    : null,
                decoration: InputDecoration(
                  labelText: l10n.emailUsernamePhone,
                  hintText: l10n.enterYourEmailUsernameOr,
                  prefixIcon: const Icon(Icons.person_outline_rounded),
                ),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: passCtrl,
                obscureText: obscure,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.password],
                autocorrect: false,
                enableSuggestions: false,
                onFieldSubmitted: (_) => onLogin(),
                validator: (v) {
                  if (v == null || v.isEmpty) {
                    return L10nGateway.current.pleaseEnterYourPassword;
                  }
                  if (v.length < 4) {
                    return L10nGateway.current.passwordIsTooShort;
                  }
                  return null;
                },
                decoration: InputDecoration(
                  labelText: l10n.password,
                  prefixIcon: const Icon(Icons.lock_outline_rounded),
                  suffixIcon: IconButton(
                    tooltip: obscure ? l10n.showPassword : l10n.hidePassword,
                    icon: Icon(
                      obscure
                          ? Icons.visibility_rounded
                          : Icons.visibility_off_rounded,
                      size: 20,
                    ),
                    onPressed: onToggleObscure,
                  ),
                ),
              ),
              const SizedBox(height: 8),

              Row(
                children: [
                  Expanded(
                    child: MergeSemantics(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: () => onRememberChanged(!remember),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Checkbox(
                              value: remember,
                              onChanged: onRememberChanged,
                              activeColor: c.primary,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(4)),
                            ),
                            Flexible(
                              child: Text(
                                l10n.rememberMe,
                                style: text.bodyMedium?.copyWith(
                                  color: c.textSecondary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => _showForgotPasswordDialog(context),
                    style: TextButton.styleFrom(foregroundColor: c.primary),
                    child: Text(
                      l10n.forgotPassword,
                      style: text.bodyMedium?.copyWith(
                        color: c.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              _SignInButton(loading: loading, onTap: onLogin),

              const SizedBox(height: 24),
              const Spacer(),
              const _SupportHint(),
            ],
          ),
        ),
      ),
    );
  }
}

class _SignInButton extends StatelessWidget {
  final bool loading;
  final VoidCallback onTap;
  const _SignInButton({required this.loading, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return FilledButton(
      onPressed: onTap,
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(56),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 150),
        child: loading
            ? SizedBox(
                key: const ValueKey('loading'),
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  color: c.onPrimary,
                  strokeWidth: 2.5,
                  semanticsLabel: context.l10n.signIn,
                ),
              )
            : Row(
                key: const ValueKey('idle'),
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.login_rounded, size: 20),
                  const SizedBox(width: 10),
                  Text(context.l10n.signIn),
                ],
              ),
      ),
    );
  }
}

/// حوار "نسيت كلمة المرور": لا توجد خدمة استعادة ذاتية، فيُوجَّه المستخدم لإدارة المسجد.
void _showForgotPasswordDialog(BuildContext context) {
  final l10n = context.l10n;
  showDialog<void>(
    context: context,
    builder: (ctx) {
      final c = ctx.appColors;
      final text = Theme.of(ctx).textTheme;
      return AlertDialog(
        icon: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: c.primary.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.lock_reset_rounded, size: 28, color: c.primary),
        ),
        title: Text(
          l10n.forgotPassword,
          textAlign: TextAlign.center,
          style: text.headlineSmall?.copyWith(
            color: c.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          l10n.resetPasswordViaWhatsapp,
          textAlign: TextAlign.center,
          style: text.bodyMedium?.copyWith(color: c.textSecondary, height: 1.6),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
        // الإجراء الأساسي فوق بعرض كامل — النص العربي الطويل لا ينكسر بجانب "إلغاء".
        actions: [
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FilledButton.icon(
                onPressed: () {
                  Navigator.pop(ctx);
                  openSupportWhatsApp(
                    context,
                    message: l10n.forgotPasswordWhatsappMessage,
                  );
                },
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                icon: const Icon(Icons.chat_rounded, size: 20),
                label: Text(l10n.contactViaWhatsapp),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                style: TextButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                  foregroundColor: c.textSecondary,
                ),
                child: Text(l10n.cancel),
              ),
            ],
          ),
        ],
      );
    },
  );
}

class _SupportHint extends StatelessWidget {
  const _SupportHint();

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final text = Theme.of(context).textTheme;
    final radius = BorderRadius.circular(14);
    return Semantics(
      button: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: radius,
          onTap: () => openSupportWhatsApp(context),
          child: Ink(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: c.glassGreen,
              borderRadius: radius,
              border: Border.all(color: c.primaryLight.withValues(alpha: 0.2)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: c.whatsapp.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.chat_rounded, color: c.whatsapp, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.l10n.needHelp,
                        style: text.titleSmall?.copyWith(
                          color: c.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        context.l10n.contactTheMosqueAdministrationVia,
                        style: text.bodySmall?.copyWith(color: c.textSecondary),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.arrow_forward_ios_rounded,
                    size: 14, color: c.textMuted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
