import 'package:flutter/material.dart';

import '../presentation/main_navigation/main_shell.dart';

/// Most navigation in the app is either tab switching inside [MainShell]
/// (no routes involved, so the back button always behaves) or a plain
/// `Navigator.push(MaterialPageRoute(...))` for detail screens.
class AppRoutes {
  AppRoutes._();

  static const String initial = '/';
  static const String main = '/main';

  static Map<String, WidgetBuilder> routes = {
    main: (context) => const MainShell(),
  };
}
