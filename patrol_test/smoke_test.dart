import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:patrol/patrol.dart';
import 'package:tastememory/main.dart' as app;

/// Live-device Patrol smoke test (run with patrol_cli on a connected phone).
void main() {
  patrolTest('cold launch reaches the app UI', ($) async {
    await app.main();
    await $.pumpAndSettle();
    expect(find.byType(Scaffold), findsWidgets);
  });
}
