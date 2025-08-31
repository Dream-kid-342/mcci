import 'package:flutter/material.dart';
import '../presentation/livestream_screen/livestream_screen.dart';
import '../presentation/login_screen/login_screen.dart';
import '../presentation/profile_screen/profile_screen.dart';
import '../presentation/home_screen/home_screen.dart';
import '../presentation/registration_screen/registration_screen.dart';
import '../presentation/admin_dashboard/admin_dashboard.dart';

class AppRoutes {
  // TODO: Add your routes here
  static const String initial = '/';
  static const String livestream = '/livestream-screen';
  static const String login = '/login-screen';
  static const String profile = '/profile-screen';
  static const String home = '/home-screen';
  static const String registration = '/registration-screen';
  static const String adminDashboard = '/admin-dashboard';

  static Map<String, WidgetBuilder> routes = {
    initial: (context) => const LoginScreen(),
    livestream: (context) => const LivestreamScreen(),
    login: (context) => const LoginScreen(),
    profile: (context) => const ProfileScreen(),
    home: (context) => const HomeScreen(),
    registration: (context) => const RegistrationScreen(),
    adminDashboard: (context) => const AdminDashboard(),
    // TODO: Add your other routes here
  };
}
