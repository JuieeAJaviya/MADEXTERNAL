import 'package:flutter/material.dart';
import '../screens/splash_screen.dart';
import '../screens/home_screen.dart';
import '../screens/event_setup_screen.dart';

class AppRoutes {
  static const String splash = '/';
  static const String home = '/home';
  static const String setup = '/setup';

  static Map<String, WidgetBuilder> getRoutes() {
    return {
      splash: (context) => const SplashScreen(),
      home: (context) => const HomeScreen(),
      setup: (context) => const EventSetupScreen(),
    };
  }
}
