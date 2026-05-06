import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../models/checkin_model.dart';
import '../models/event_model.dart';

/// Hive boxes and lightweight key-value settings (active event, theme).
class LocalDataSource {
  static const String eventBoxName = 'events';
  static const String checkInBoxName = 'checkins';
  static const String settingsBoxName = 'settings';
  static const String keyActiveEventId = 'active_event_id';
  static const String keyThemeMode = 'theme_mode';

  Box<dynamic>? _settings;

  Future<void> init() async {
    await Hive.initFlutter();
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(EventModelAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(CheckInModelAdapter());
    }
    await Hive.openBox<EventModel>(eventBoxName);
    await Hive.openBox<CheckInModel>(checkInBoxName);
    _settings = await Hive.openBox(settingsBoxName);
  }

  Box<EventModel> getEventBox() => Hive.box<EventModel>(eventBoxName);

  Box<CheckInModel> getCheckInBox() => Hive.box<CheckInModel>(checkInBoxName);

  Box<dynamic> get _settingsBox {
    final s = _settings;
    if (s == null) {
      throw StateError('LocalDataSource.init() must be called first');
    }
    return s;
  }

  String? getActiveEventId() => _settingsBox.get(keyActiveEventId) as String?;

  Future<void> setActiveEventId(String? id) async {
    if (id == null || id.isEmpty) {
      await _settingsBox.delete(keyActiveEventId);
    } else {
      await _settingsBox.put(keyActiveEventId, id);
    }
  }

  ThemeMode readThemeMode() {
    final v = _settingsBox.get(keyThemeMode) as String?;
    return switch (v) {
      'dark' => ThemeMode.dark,
      'light' => ThemeMode.light,
      _ => ThemeMode.system,
    };
  }

  Future<void> writeThemeMode(ThemeMode mode) async {
    final v = switch (mode) {
      ThemeMode.dark => 'dark',
      ThemeMode.light => 'light',
      _ => 'system',
    };
    await _settingsBox.put(keyThemeMode, v);
  }

  Future<void> clearAllData() async {
    await getCheckInBox().clear();
    await getEventBox().clear();
    await _settingsBox.clear();
  }
}
