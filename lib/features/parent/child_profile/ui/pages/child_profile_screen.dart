import 'package:alkheir_mosque/app/core/l10n/l10n_gateway.dart';
import 'package:alkheir_mosque/ui/themes/theme_extension.dart';
import 'package:alkheir_mosque/ui/widgets/geometric_pattern.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:alkheir_mosque/ui/font_size.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:alkheir_mosque/app/core/config/support_contact.dart';
import 'package:alkheir_mosque/features/shared/students/domain/entities/student_entity.dart';
import 'package:alkheir_mosque/features/parent/child_profile/ui/providers/child_profile_controller.dart';

class ChildProfileScreen extends ConsumerWidget {
  final StudentModel student;
  final bool shrinkWrap;
  const ChildProfileScreen(
      {super.key, required this.student, this.shrinkWrap = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = childProfileControllerProvider(int.tryParse(student.id));
    final state = ref.watch(provider);
    final detail = state.valueOrNull;
    // بناء StudentModel من ChildDetail إذا كانت متاحة
    return RefreshIndicator(
      onRefresh: () => ref.refresh(provider.future),
      color: context.appColors.primary,
      child: _ChildProfileView(
          student: detail != null ? _buildStudentFromDetail(detail) : student,
          detail: detail,
          loading: state.isLoading,
          shrinkWrap: shrinkWrap),
    );
  }

  StudentModel _buildStudentFromDetail(ChildDetail d) => StudentModel(
        id: d.studentNumber,
        name: d.fullName,
        avatarInitials: d.avatarInitials,
        groupName: d.groupName,
        courseName: d.courseName,
        teacherName: d.teacherName,
        academicYear: d.gradeLevelName ?? '',
        enrollmentYear: d.joinedAt != null
            ? int.tryParse(d.joinedAt!.split('-').first) ?? DateTime.now().year
            : DateTime.now().year,
        phone: d.activeEnrollments.isNotEmpty
            ? d.activeEnrollments.first.group.teacherPhone
            : '',
        enrollmentId: d.activeEnrollments.isNotEmpty
            ? d.activeEnrollments.first.id
            : null,
      );
}

/// ظهور هادئ للأقسام بالتتابع، ويُلغى عند تفعيل "تقليل الحركة".
Widget _enter(BuildContext context, Widget child, int index) {
  if (MediaQuery.disableAnimationsOf(context)) return child;
  final delay = (60 * index).ms;
  return child.animate().fadeIn(delay: delay, duration: 280.ms).slideY(
      begin: 0.04,
      end: 0,
      delay: delay,
      duration: 280.ms,
      curve: Curves.easeOutCubic);
}

class _ChildProfileView extends StatelessWidget {
  final StudentModel student;
  final ChildDetail? detail;
  final bool loading;
  final bool shrinkWrap;

  const _ChildProfileView({
    required this.student,
    required this.detail,
    required this.loading,
    required this.shrinkWrap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final d = detail;
    final sections = <Widget>[
      _Section(
        title: l10n.enrollmentDetails,
        rows: [
          _Row(Icons.tag_rounded, l10n.studentNumber, student.id, isLtr: true),
          _Row(Icons.person_rounded, l10n.fullName, student.name),
          if (d != null) ...[
            _Row(Icons.cake_rounded, l10n.dateOfBirth, d.birthDate ?? '-',
                isLtr: true),
            _Row(Icons.school_rounded, l10n.school, d.schoolName ?? '-'),
            _Row(Icons.stairs_rounded, l10n.gradeLevel2,
                d.gradeLevelName ?? '-'),
          ],
          _Row(Icons.event_rounded, l10n.enrollmentYear,
              l10n.m(student.enrollmentYear)),
        ],
      ),
      _Section(
        title: l10n.groupDetails,
        rows: [
          _Row(Icons.groups_rounded, l10n.group2, student.groupName),
          _Row(Icons.menu_book_rounded, l10n.course3, student.courseName),
          _Row(Icons.record_voice_over_rounded, l10n.teacher,
              student.teacherName),
        ],
      ),
      _Section(
        title: l10n.contactDetails,
        rows: [
          _Row(Icons.phone_rounded, l10n.teacherSMobileNumber,
              student.phone.isEmpty ? '-' : student.phone,
              isLtr: true),
        ],
        footer: const _WhatsappAction(),
      ),
    ];

    return CustomScrollView(
      shrinkWrap: shrinkWrap,
      physics: shrinkWrap
          ? const NeverScrollableScrollPhysics()
          : const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics()),
      slivers: [
        SliverToBoxAdapter(
          child: _Header(student: student, detail: d, loading: loading),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
          sliver: SliverList.list(
            children: [
              for (var i = 0; i < sections.length; i++)
                _enter(context, sections[i], i + 1),
            ],
          ),
        ),
      ],
    );
  }
}

// ─── Header: هوية الطالب + بطاقة الإحصاءات العائمة ─────────────────────────
class _Header extends StatelessWidget {
  final StudentModel student;
  final ChildDetail? detail;
  final bool loading;
  const _Header(
      {required this.student, required this.detail, required this.loading});

  // ارتفاع الجزء المتداخل من بطاقة الإحصاءات فوق الخلفية الخضراء
  static const _overlap = 44.0;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final d = detail;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: _overlap),
          child: DecoratedBox(
            decoration: BoxDecoration(gradient: c.gradientHero),
            child: Stack(
              children: [
                const Positioned.fill(child: GeometricPattern(opacity: 0.05)),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 36, 24, _overlap + 24),
                  child: _Identity(student: student),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          left: 16,
          right: 16,
          bottom: 0,
          child: _enter(
            context,
            _StatsCard(
              loading: loading && d == null,
              juz: d?.quranCurrentJuz,
              pages: d?.memorizedPages,
              points: d?.points,
            ),
            0,
          ),
        ),
      ],
    );
  }
}

class _Identity extends StatelessWidget {
  final StudentModel student;
  const _Identity({required this.student});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return SizedBox(
      width: double.infinity,
      child: Column(
        children: [
          Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: c.gradientGold,
              border: Border.all(color: c.glassBorder, width: 3),
            ),
            alignment: Alignment.center,
            child: Text(
              student.avatarInitials,
              style: TextStyle(
                color: c.textOnDark,
                fontSize: FontSize.display,
                fontWeight: FontWeight.w800,
                fontFamily: 'Dubai',
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            student.name,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: c.textOnDark,
              fontSize: FontSize.headline,
              fontWeight: FontWeight.w800,
              fontFamily: 'Dubai',
              height: 1.3,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              if (student.groupName.isNotEmpty)
                _HeroChip(icon: Icons.groups_rounded, label: student.groupName),
              if (student.teacherName.isNotEmpty)
                _HeroChip(
                    icon: Icons.record_voice_over_rounded,
                    label: student.teacherName),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _HeroChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: c.glassWhite,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.glassBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: c.goldLight, size: 14),
          const SizedBox(width: 6),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 160),
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: c.textOnDark,
                fontSize: FontSize.caption,
                fontWeight: FontWeight.w600,
                fontFamily: 'Dubai',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatsCard extends StatelessWidget {
  final bool loading;
  final int? juz, pages, points;
  const _StatsCard({required this.loading, this.juz, this.pages, this.points});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final l10n = context.l10n;
    Widget divider() => Container(width: 1, height: 36, color: c.divider);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.border),
        boxShadow: [
          BoxShadow(
            color: c.brandPrimary.withValues(alpha: 0.12),
            blurRadius: 24,
            spreadRadius: -6,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            _Stat(
                icon: Icons.menu_book_rounded,
                color: c.primary,
                value: juz?.toString(),
                label: l10n.currentJuz,
                loading: loading),
            divider(),
            _Stat(
                icon: Icons.auto_stories_rounded,
                color: c.primary,
                value: pages?.toString(),
                label: l10n.savedPages,
                loading: loading),
            divider(),
            // الذهبي مخصّص للإنجاز (النقاط)
            _Stat(
                icon: Icons.star_rounded,
                color: c.goldText,
                value: points?.toString(),
                label: l10n.points,
                loading: loading),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String? value;
  final String label;
  final bool loading;
  const _Stat({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
    required this.loading,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return Expanded(
      child: Semantics(
        container: true,
        label: '$label: ${value ?? '-'}',
        excludeSemantics: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: color, size: 18),
                const SizedBox(width: 6),
                if (loading && value == null)
                  SizedBox(
                    width: 14,
                    height: 14,
                    child:
                        CircularProgressIndicator(strokeWidth: 2, color: color),
                  )
                else
                  Text(
                    value ?? '-',
                    style: TextStyle(
                      color: c.textPrimary,
                      fontSize: FontSize.headline,
                      fontWeight: FontWeight.w800,
                      fontFamily: 'Dubai',
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              style: TextStyle(
                color: c.textSecondary,
                fontSize: FontSize.caption,
                fontWeight: FontWeight.w600,
                fontFamily: 'Dubai',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Section: عنوان خارجي + قائمة مجمّعة ─────────────────────────────────────
class _Row {
  final IconData icon;
  final String label, value;
  final bool isLtr;
  const _Row(this.icon, this.label, this.value, {this.isLtr = false});
}

class _Section extends StatelessWidget {
  final String title;
  final List<_Row> rows;
  final Widget? footer;
  const _Section({required this.title, required this.rows, this.footer});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 4, bottom: 8),
            child: Semantics(
              header: true,
              child: Text(
                title,
                style: TextStyle(
                  color: c.textSecondary,
                  fontSize: FontSize.label,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'Dubai',
                ),
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: c.card,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: c.border),
            ),
            child: Column(
              children: [
                for (var i = 0; i < rows.length; i++) ...[
                  if (i > 0)
                    Divider(
                        height: 1,
                        thickness: 1,
                        color: c.divider,
                        indent: 64,
                        endIndent: 16),
                  _RowTile(row: rows[i]),
                ],
                if (footer != null) ...[
                  Divider(height: 1, thickness: 1, color: c.divider),
                  footer!,
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RowTile extends StatelessWidget {
  final _Row row;
  const _RowTile({required this.row});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: c.primary.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(row.icon, color: c.primary, size: 18),
          ),
          const SizedBox(width: 14),
          Expanded(
            flex: 2,
            child: Text(
              row.label,
              style: TextStyle(
                color: c.textSecondary,
                fontSize: FontSize.body,
                fontFamily: 'Dubai',
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 3,
            child: Text(
              row.value,
              textAlign: TextAlign.end,
              // الأرقام والتواريخ تُعرض LTR مع بقاء محاذاتها لطرف السطر
              textDirection: row.isLtr ? TextDirection.ltr : null,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: c.textPrimary,
                fontSize: FontSize.body,
                fontWeight: FontWeight.w700,
                fontFamily: 'Dubai',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── تواصل مع الإدارة عبر واتساب ─────────────────────────────────────────────
class _WhatsappAction extends StatelessWidget {
  const _WhatsappAction();

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.l10n.viaWhatsappToInquireAbout,
            style: TextStyle(
              color: c.textMuted,
              fontSize: FontSize.caption,
              fontFamily: 'Dubai',
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () => openSupportWhatsApp(context),
            icon: const Icon(Icons.chat_rounded, size: 18),
            label: Text(context.l10n.contactViaWhatsapp),
          ),
        ],
      ),
    );
  }
}
