import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'dependencies.dart';

class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    return ref.watch(localDataSourceProvider).readThemeMode();
  }

  Future<void> set(ThemeMode mode) async {
    await ref.read(localDataSourceProvider).writeThemeMode(mode);
    state = mode;
  }
}

final themeModeNotifierProvider =
    NotifierProvider<ThemeModeNotifier, ThemeMode>(ThemeModeNotifier.new);
