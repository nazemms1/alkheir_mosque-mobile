import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// يطبع الصفحات التي ندخلها ونخرج منها في الـ console (وضع debug فقط).
class RouteLogger extends NavigatorObserver {
  static String _name(Route<dynamic>? r) =>
      r == null ? '-' : (r.settings.name ?? r.runtimeType.toString());

  void _log(String action, Route<dynamic>? route, Route<dynamic>? other) {
    if (kDebugMode) {
      debugPrint('🧭 [Route] $action ${_name(route)}  (from/to: ${_name(other)})');
    }
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _log('➡️ PUSH   ', route, previousRoute);

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _log('⬅️ POP    ', route, previousRoute);

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _log('🗑️ REMOVE ', route, previousRoute);

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) =>
      _log('🔁 REPLACE', newRoute, oldRoute);
}
