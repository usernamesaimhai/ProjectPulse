import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/project_provider.dart';
import 'screens/dashboard_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProjectPulseApp());
}

class ProjectPulseApp extends StatelessWidget {
  const ProjectPulseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ProjectProvider()..fetchProjects(),
      child: Consumer<ProjectProvider>(
        builder: (context, provider, _) {
          return MaterialApp(
            title: 'ProjectPulse',
            debugShowCheckedModeBanner: false,
            themeMode: provider.themeMode,
            theme: ThemeData(
              brightness: Brightness.light,
              scaffoldBackgroundColor: const Color(0xFFF1F5F9),
              colorScheme: ColorScheme.fromSeed(
                seedColor: provider.accentColor,
                brightness: Brightness.light,
              ),
              useMaterial3: true,
            ),
            darkTheme: ThemeData(
              brightness: Brightness.dark,
              scaffoldBackgroundColor: const Color(0xFF0B1120),
              colorScheme: ColorScheme.fromSeed(
                seedColor: provider.accentColor,
                brightness: Brightness.dark,
              ),
              useMaterial3: true,
            ),
            home: const DashboardScreen(),
          );
        },
      ),
    );
  }
}
