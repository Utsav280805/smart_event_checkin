import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'data/datasources/local_data_source.dart';
import 'presentation/providers/dependencies.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final local = LocalDataSource();
  await local.init();

  runApp(
    ProviderScope(
      overrides: [
        localDataSourceProvider.overrideWithValue(local),
      ],
      child: const SmartEventApp(),
    ),
  );
}
