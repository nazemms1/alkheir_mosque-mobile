import 'package:alkheir_mosque/app/core/l10n/l10n_gateway.dart';
import 'package:alkheir_mosque/ui/app_routes.dart';
import 'package:go_router/go_router.dart';
import 'package:alkheir_mosque/ui/font_size.dart';
import 'package:alkheir_mosque/ui/themes/theme_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:percent_indicator/percent_indicator.dart';
import 'package:alkheir_mosque/app/core/navigation/app_tab.dart';
import 'package:alkheir_mosque/ui/widgets/geometric_pattern.dart';
import 'package:alkheir_mosque/features/shared/students/domain/entities/student_entity.dart';
import 'package:alkheir_mosque/features/shared/main/ui/providers/home_widget_registry.dart';

part '../widgets/home_hero_card.dart';
part '../widgets/home_quick_stats.dart';
part '../widgets/home_memorization_card.dart';

/// ويدجتس الشاشة الرئيسية لولي الأمر/الطالب — مرتّبة حسب ظهورها.
/// لإضافة ويدجت جديد: أنشئ الويدجت ثم أضف HomeWidgetDef هنا فقط.
final List<HomeWidgetDef<TabContext>> parentHomeWidgets = [
  // البطاقة الترحيبية العلوية
  HomeWidgetDef(
    id: 'parent-hero',
    slivers: (context, ctx) => [
      SliverToBoxAdapter(
        child: _HeroCard(ctx: ctx)
            .animate()
            .fadeIn(duration: 500.ms, curve: Curves.easeOut)
            .slideY(begin: -0.04, end: 0, duration: 500.ms),
      ),
      // يغطي الكارد العائم (bottom: -48) + نفس المسافة الموحّدة 12 بين الكاردات
      const SliverToBoxAdapter(child: SizedBox(height: 60)),
    ],
  ),
  // بطاقة تقدم الحفظ
  HomeWidgetDef(
    id: 'parent-memorization',
    slivers: (context, ctx) => [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
        sliver: SliverToBoxAdapter(
          child: _MemorizationCard(
                  child: ctx.activeChild, onTap: () => ctx.openTab(3))
              .animate()
              .fadeIn(delay: 120.ms, duration: 450.ms)
              .slideY(begin: 0.06, end: 0, delay: 120.ms, duration: 450.ms),
        ),
      ),
    ],
  ),
  // صف الإحصائيات السريعة
  HomeWidgetDef(
    id: 'parent-quick-stats',
    slivers: (context, ctx) => [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 120),
        sliver: SliverToBoxAdapter(
          child: _QuickStatsRow(
                  child: ctx.activeChild, openTab: ctx.openTab)
              .animate()
              .fadeIn(delay: 220.ms, duration: 450.ms)
              .slideY(begin: 0.06, end: 0, delay: 220.ms, duration: 450.ms),
        ),
      ),
    ],
  ),
];

class HomeScreen extends StatelessWidget {
  final TabContext ctx;

  const HomeScreen({super.key, required this.ctx});

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: ctx.onRefresh,
      color: context.appColors.primaryLight,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics()),
        slivers: buildHomeSlivers(
          context: context,
          token: ctx.token,
          registry: parentHomeWidgets,
          data: ctx,
        ),
      ),
    );
  }
}
