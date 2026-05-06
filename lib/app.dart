import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/theme.dart';
import 'presentation/router/app_router.dart';
import 'presentation/widgets/connectivity_sync_listener.dart';
import 'presentation/providers/theme_mode_notifier.dart';

class SmartEventApp extends ConsumerWidget {
  const SmartEventApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(goRouterProvider);
    final themeMode = ref.watch(themeModeNotifierProvider);

    return ConnectivitySyncListener(
      child: MaterialApp.router(
        title: 'Smart Event Check-in',
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: themeMode,
        routerConfig: router,
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
