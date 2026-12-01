import 'package:alkheir_mosque/app/core/l10n/l10n_gateway.dart';

/// أدوار التطبيق — المكان الوحيد الذي تُترجم فيه أسماء الأدوار القادمة من الـ API
/// (بالعربية أو الإنجليزية) إلى قيم ثابتة يستخدمها بقية الكود.
///
/// لإضافة دور جديد:
/// 1. أضف قيمة جديدة إلى الـ enum واسمها المعروض في ملفات ARB و[displayName].
/// 2. أضف أسماءه القادمة من الـ API إلى [_apiAliases].
/// 3. أضفه إلى [staffRoles] إذا كان دوراً إشرافياً.
/// 4. اربطه بالتبويبات/الويدجتس المناسبة في tab_registry.dart و home_widget_registry.dart.
enum AppRole {
  parent,
  student,
  teacher,
  admin,
  supervisor,
  assistantSupervisor,
  reciter,
  trialExamSupervisor,
  finalExamSupervisor;

  /// الاسم المعروض للمستخدم (مترجم حسب اللغة الحالية).
  String get displayName {
    final l = L10nGateway.current;
    return switch (this) {
      parent => l.parent4,
      student => l.student2,
      teacher => l.roleTeacher,
      admin => l.roleAdmin,
      supervisor => l.roleSupervisor,
      assistantSupervisor => l.roleAssistantSupervisor,
      reciter => l.roleReciter,
      trialExamSupervisor => l.roleTrialExamSupervisor,
      finalExamSupervisor => l.roleFinalExamSupervisor,
    };
  }

  /// الأدوار الإشرافية (كل ما ليس ولي أمر / طالب).
  static const Set<AppRole> staffRoles = {
    admin,
    supervisor,
    assistantSupervisor,
    reciter,
    trialExamSupervisor,
    finalExamSupervisor,
    teacher,
  };

  /// خريطة أسماء الأدوار (بعد [_key]) → دور التطبيق.
  /// الأدوار المخصّصة يكتبها الإداري يدوياً والباك إند يحفظها عبر `Str::snake`
  /// فتصل بأشكال مختلفة: "مشرف-حلقة" أو "مشرفحلقة" (المسافات تُحذف) أو "group_supervisor".
  static const Map<String, AppRole> _apiAliases = {
    'parent': parent,
    'student': student,
    'teacher': teacher,
    // إداري (أدوار النظام غير المقيّدة: super_admin, admin, manager)
    'admin': admin,
    'manager': admin,
    'superadmin': admin,
    'مشرفإداري': admin,
    // مشرف حلقة — نفس الأسماء التي يعتمدها الباك إند في CurriculumAccessService
    'supervisor': supervisor,
    'مشرفحلقة': supervisor,
    'groupsupervisor': supervisor,
    'halaqasupervisor': supervisor,
    // مساعد مشرف حلقة
    'assistantsupervisor': assistantSupervisor,
    'مساعدمشرفحلقة': assistantSupervisor,
    'assistantgroupsupervisor': assistantSupervisor,
    'assistanthalaqasupervisor': assistantSupervisor,
    // مسمّع
    'reciter': reciter,
    'مسمع': reciter,
    // مشرف سبر تجريبي
    'trialexamsupervisor': trialExamSupervisor,
    'مشرفسبرتجريبي': trialExamSupervisor,
    // مشرف سبر نهائي ("سير" إملاء قديم قد يكون محفوظاً في القاعدة)
    'finalexamsupervisor': finalExamSupervisor,
    'مشرفسبرنهائي': finalExamSupervisor,
    'مشرفسيرنهائي': finalExamSupervisor,
  };

  /// يوحّد الاسم: أحرف صغيرة وبلا مسافات أو `-` أو `_`.
  static String _key(String apiRole) =>
      apiRole.toLowerCase().replaceAll(RegExp(r'[\s\-_]+'), '');

  /// تحويل قائمة أدوار الـ API إلى مجموعة أدوار التطبيق
  /// (الأسماء غير المعروفة تُتجاهل بدل أن تكسر التطبيق).
  static Set<AppRole> fromApiStrings(Iterable<String> apiRoles) =>
      apiRoles.map((r) => _apiAliases[_key(r)]).whereType<AppRole>().toSet();
}
