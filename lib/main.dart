import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'features/scanner/application/scanner_providers.dart';

void main() {
  // Warm-up timing starts before any framework work (see CameraMetrics).
  final Stopwatch stopwatch = Stopwatch()..start();
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ProviderScope(
      overrides: [appStartStopwatchProvider.overrideWithValue(stopwatch)],
      child: const MyTasteApp(),
    ),
  );
}
