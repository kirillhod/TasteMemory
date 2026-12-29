import 'package:flutter_test/flutter_test.dart';
import 'package:tastememory/core/app_info.dart';
import 'package:tastememory/core/files/external_link.dart';
import 'package:tastememory/features/settings/about_settings_screen.dart';
import 'package:tastememory/features/settings/settings_screen.dart';

import '../support/test_harness.dart';

void main() {
  setUpTestHarness();

  Future<void> openAbout(WidgetTester tester, TestHarness h) async {
    await tester.pumpWidget(wrapApp(h, const SettingsScreen()));
    await settleDatabase(tester);
    await tester.ensureVisible(find.text('About'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('About'));
    await tester.pumpAndSettle();
  }

  testWidgets('About shows the source repository link and opens it in the browser', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false);
    await openAbout(tester, h);

    expect(find.byType(AboutSettingsScreen), findsOneWidget);
    expect(find.text(kRepoUrl), findsOneWidget);

    final Finder tile = find.text('Source code');
    await tester.ensureVisible(tile);
    await tester.pumpAndSettle();
    await tester.tap(tile);
    await tester.pumpAndSettle();

    expect(h.externalLinks.openedUrls, <String>[kRepoUrl]);
    await unmountApp(tester);
  });

  testWidgets('About shows an error when the link cannot be opened', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false);
    h.externalLinks.nextError = const ExternalLinkUnavailableException();
    await openAbout(tester, h);

    final Finder tile = find.text('Source code');
    await tester.ensureVisible(tile);
    await tester.pumpAndSettle();
    await tester.tap(tile);
    await tester.pumpAndSettle();

    expect(find.text('Could not open the link'), findsOneWidget);
    await drainSnackBars(tester);
    await unmountApp(tester);
  });
}
