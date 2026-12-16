import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/settings/app_settings.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/dashboard_repository.dart';
import 'features/dashboard/dashboard_screen.dart';

class WiremitApp extends StatelessWidget {
  const WiremitApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<DashboardRepository>(create: (_) => MockDashboardRepository()),
        ChangeNotifierProvider<AppSettings>(
          create: (_) => AppSettings()..load(),
        ),
      ],
      child: Consumer<AppSettings>(
        builder: (context, settings, _) => MaterialApp(
          title: 'Wiremit',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: settings.themeMode,
          home: const DashboardScreen(),
        ),
      ),
    );
  }
}
