import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'app.dart';
import 'core/app_license.dart';
import 'core/db/app_database.dart';
import 'core/providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  registerAppLicenses();
  final Directory docs = await getApplicationDocumentsDirectory();
  final AppDatabase db = AppDatabase(
    openAppDatabaseFile(File(p.join(docs.path, 'tastememory.sqlite'))),
  );
  runApp(
    ProviderScope(
      overrides: [databaseProvider.overrideWithValue(db)],
      child: const TasteMemoryApp(),
    ),
  );
}
