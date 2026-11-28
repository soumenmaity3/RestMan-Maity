import 'package:restman_maity/core/constants/app_constants.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:window_manager/window_manager.dart';

import 'features/monitoring/presentation/screens/dashboard_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (!kIsWeb) {
    final window = WindowManager.instance.getCurrent();
    if (window != null) {
      window.setSize(const Size(1200, 800).toNative(), false);
      window.minimumSize = const Size(350, 600).toNative();
      window.center();
      window.show();
      window.focus();
    }
  }
  runApp(const ProviderScope(child: RestManMaityApp()));
}

class RestManMaityApp extends StatelessWidget {
  const RestManMaityApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'restman_maity',
      scrollBehavior: const MaterialScrollBehavior().copyWith(scrollbars: false),
      themeMode: ThemeMode.system,
      darkTheme: darkTheme,
      theme: lightTheme,
      debugShowCheckedModeBanner: false,
      home: DashboardScreen(),
    );
  }
}

