import 'package:alkheir_mosque/app/core/rbac/app_role.dart';

class AuthUser {
  final int id;
  final String name;
  final String username;
  final List<String> roles;
  final List<String> permissions;

  /// معرّف المعلم المرتبط بهذا الحساب (من جدول teachers) — null لغير المعلمين.
  final int? teacherId;

  const AuthUser({
    required this.id,
    required this.name,
    required this.username,
    required this.roles,
    required this.permissions,
    this.teacherId,
  });
}

class AuthToken {
  final String token;
  final String tokenType;
  final AuthUser? user;
  final List<String> abilities;

  const AuthToken({
    required this.token,
    required this.tokenType,
    this.user,
    this.abilities = const [],
  });

  String get authorizationHeader => '$tokenType $token';

  // ─── Role helpers ─────────────────────────────────────────────────────────
  // ترجمة أسماء الأدوار تتم مركزياً في AppRole (core/rbac/app_role.dart) —
  // لا تضف مقارنة نصية لدور هنا؛ أضف الاسم الجديد إلى AppRole._apiAliases.
  List<String> get roles => user?.roles ?? const [];

  /// أدوار الحساب بعد ترجمتها من نصوص الـ API.
  Set<AppRole> get appRoles => AppRole.fromApiStrings(roles);

  bool hasRole(AppRole role) => appRoles.contains(role);

  bool get isParent => hasRole(AppRole.parent);
  bool get isStudent => hasRole(AppRole.student);
  bool get isTeacher => hasRole(AppRole.teacher);
  bool get isAdmin => hasRole(AppRole.admin);
  bool get isSupervisor => hasRole(AppRole.supervisor);
  bool get isAssistantSupervisor => hasRole(AppRole.assistantSupervisor);
  bool get isReciter => hasRole(AppRole.reciter);
  bool get isTrialExamSupervisor => hasRole(AppRole.trialExamSupervisor);
  bool get isFinalExamSupervisor => hasRole(AppRole.finalExamSupervisor);

  /// أي دور إشرافي (ليس والد/طالب)
  bool get isAnyStaff => appRoles.any(AppRole.staffRoles.contains);

  /// واجهة ولي الأمر/الطالب — فقط لمن ليس له دور إشرافي، لأن الباك إند
  /// يضع teacher وما فوقه أعلى من parent/student (RoleRegistry::defaultLevels).
  bool get isFamilyAccount => (isParent || isStudent) && !isAnyStaff;

  /// الاسم المعروض للدور — عند تعدد الأدوار يُعرض الأعلى صلاحيةً أولاً.
  static const List<AppRole> _displayPriority = [
    AppRole.admin,
    AppRole.supervisor,
    AppRole.assistantSupervisor,
    AppRole.reciter,
    AppRole.trialExamSupervisor,
    AppRole.finalExamSupervisor,
    AppRole.teacher,
    AppRole.parent,
    AppRole.student,
  ];

  String get displayRole {
    for (final role in _displayPriority) {
      if (hasRole(role)) return role.displayName;
    }
    return roles.join(', ');
  }

  bool hasPermission(String permission) =>
      user?.permissions.contains(permission) ?? false;

  /// معرّف المعلم الفعلي (من جدول teachers) — null إن لم يكن الحساب معلماً.
  int? get teacherId => user?.teacherId;
}
