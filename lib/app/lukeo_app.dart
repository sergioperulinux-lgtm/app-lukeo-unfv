// lib/app/lukeo_app.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/app_theme.dart';
import '../core/widgets/offline_connection_badge.dart';
import 'app_router.dart';

class LukeoApp extends ConsumerWidget {
  const LukeoApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'Lukeo UNFV',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      // ThemeMode.system = respeta la preferencia del teléfono del estudiante
      themeMode: ThemeMode.system,
      routerConfig: router,
      builder: (context, child) {
        return Stack(
          children: [
            child ?? const SizedBox.shrink(),
            const OfflineConnectionBadge(),
          ],
        );
      },
    );
  }
}