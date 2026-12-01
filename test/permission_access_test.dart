import 'package:flutter_test/flutter_test.dart';

import 'package:alkheir_mosque/app/core/navigation/tab_registry.dart';
import 'package:alkheir_mosque/app/core/rbac/app_role.dart';
import 'package:alkheir_mosque/app/core/rbac/permissions.dart';
import 'package:alkheir_mosque/features/admin/management/ui/pages/management_hub_tab.dart';
import 'package:alkheir_mosque/features/admin/dashboard/data/apis/admin_apis.dart';
import 'package:alkheir_mosque/features/admin/dashboard/domain/repository/admin_repository.dart';
import 'package:alkheir_mosque/features/shared/auth/domain/entities/auth_token.dart';
import 'package:alkheir_mosque/ui/themes/app_color.dart';

/// حساب بأدوار وصلاحيات محددة — الصلاحيات هي المصدر الوحيد لما يظهر.
AuthToken _account(List<String> roles, List<String> permissions) {
  return AuthToken(
    token: 'test-token',
    tokenType: 'Bearer',
    user: AuthUser(
      id: 1,
      name: 'مستخدم',
      username: 'user',
      roles: roles,
      permissions: permissions,
    ),
  );
}

List<String> _tabIds(AuthToken token) =>
    tabsFor(token).map((tab) => tab.id).toList();

/// وحدات الإدارة التي تظهر للحساب في صفحة الملف الشخصي.
List<String> _profileModules(AuthToken token) => [
      for (final section
          in managementSections(AppColors.light(), token, (_, __, {extra}) {}))
        for (final entry in section.entries) entry.title,
    ];

/// واجهة API تسجّل المسارات المطلوبة دون شبكة.
class _RecordingApi implements AdminApis {
  final List<String> paths = [];

  @override
  Future<dynamic> count(String path, Map<String, dynamic> query) async {
    paths.add(path);
    return {'total': 3};
  }

  @override
  dynamic noSuchMethod(Invocation invocation) {
    paths.add('${invocation.memberName}');
    return Future<dynamic>.value({'total': 3});
  }
}

void main() {
  group('تبويبات الحساب تتبع صلاحياته لا دوره', () {
    test('مشرف يملك صلاحية الحضور فقط يرى تبويب الحضور ولا غيره', () {
      final token = _account(
        ['supervisor'],
        [Permissions.attendanceStudentTake],
      );
      expect(_tabIds(token), ['sup-home', 'sup-attendance']);
    });

    test('معلم يملك صلاحية التقارير يراها (لم تعد محصورة بالمشرف)', () {
      final token = _account(['teacher'], [Permissions.reportsView]);
      expect(_tabIds(token), ['sup-home', 'sup-reports']);
      // الوحدات الإدارية للطاقم في صفحة الملف الشخصي لا في الشريط السفلي.
      expect(_profileModules(token), isNotEmpty);
    });

    test('حساب بلا دور إشرافي يرى تبويب الإدارة فقط إذا كانت له وحدة', () {
      final withModule = _account([], [Permissions.groupsView]);
      expect(_tabIds(withModule), ['management']);

      final withoutModule = _account([], []);
      expect(_tabIds(withoutModule), isEmpty);
    });

    test(
        'إداري يملك طلبات السحب فقط: يرى المالية في الإدارة ولا يرى الطلاب أو الحلقات',
        () {
      final token = _account(['admin'], [Permissions.financePullRequestsView]);
      expect(_tabIds(token), ['admin-home']);
      expect(_profileModules(token), isNotEmpty);
    });
  });

  group('إحصاءات لوحة الإداري', () {
    test('لا تطلب إلا ما تسمح به صلاحيات الحساب', () async {
      final api = _RecordingApi();
      final repo = AdminRepositoryImpl(api);
      final token = _account(
        ['admin'],
        [Permissions.studentsView, Permissions.invoicesView],
      );

      final stats = await repo.fetchStats(token);

      expect(api.paths, unorderedEquals(['students', 'invoices']));
      expect(stats.totalStudents, 3);
      expect(stats.totalInvoices, 3);
      expect(stats.totalGroups, 0);
      expect(stats.totalEnrollments, 0);
    });

    test('بلا أي صلاحية لا يُرسل أي طلب للخادم', () async {
      final api = _RecordingApi();
      final repo = AdminRepositoryImpl(api);

      final dashboard = await repo.fetchDashboard(_account(['admin'], []));

      expect(api.paths, isEmpty);
      expect(dashboard.groups, isEmpty);
      expect(dashboard.students, isEmpty);
    });
  });

  group('role names from /auth/token', () {
    test('backend spellings of custom roles map to the same AppRole', () {
      for (final name in [
        'مشرف-حلقة',
        'مشرفحلقة',
        'مشرف حلقة',
        'group_supervisor'
      ]) {
        expect(AppRole.fromApiStrings([name]), {AppRole.supervisor},
            reason: name);
      }
      expect(AppRole.fromApiStrings(['مشرفسبرنهائي']),
          {AppRole.finalExamSupervisor});
      expect(
          AppRole.fromApiStrings(['super_admin', 'unknown']), {AppRole.admin});
    });

    test('staff role wins over parent for multi-role accounts', () {
      final token = _account(['teacher', 'parent'], const []);
      expect(token.isFamilyAccount, isFalse);
      expect(_tabIds(token), contains('sup-home'));
      expect(_account(['parent'], const []).isFamilyAccount, isTrue);
    });
  });
}
