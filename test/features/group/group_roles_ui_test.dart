import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tastememory/core/models/models.dart';
import 'package:tastememory/core/sync_core/invite.dart';
import 'package:tastememory/features/group/family_page.dart';

import '../../support/test_harness.dart';

void main() {
  setUpAll(setUpTestHarness);

  testWidgets('group panel: owner changes member role, leaves with badge and rejoins', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final TestHarness alice = TestHarness();
    addTearDown(alice.close);
    await alice.onboard(name: 'Алиса', withFamily: true);
    final GroupManifest group = await alice.repo.createGroup(name: 'Семья');

    final TestHarness bob = TestHarness();
    addTearDown(bob.close);
    await bob.onboard(name: 'Боб');
    await bob.repo.joinGroup(Invite.fromManifest(group));
    final String bobId = (await bob.repo.myProfile())!.id;
    await alice.repo.importBundle(await bob.repo.buildAuthorExportBundle());

    await tester.pumpWidget(wrapApp(alice, const FamilyPage()));
    await settleDatabase(tester);

    expect(find.text('Боб'), findsOneWidget);
    expect(find.text('редактор'), findsOneWidget);

    // Change Bob's role to viewer via the owner's menu.
    await tester.tap(find.byIcon(Icons.manage_accounts_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.text('читатель').last);
    await tester.pumpAndSettle();
    expect((await alice.repo.readManifest())!.memberById(bobId)!.role, MemberRole.viewer);
    expect(find.text('читатель'), findsOneWidget);
    await drainSnackBars(tester);

    // Owner removes Bob: confirmation, member disappears, verdicts deleted.
    await tester.tap(find.byIcon(Icons.manage_accounts_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Удалить из группы').last);
    await tester.pumpAndSettle();
    expect(find.text('Удалить участника?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Удалить из группы'));
    await tester.pumpAndSettle();
    expect((await alice.repo.readManifest())!.memberById(bobId)!.removedAt, isNotNull);
    expect(find.text('Боб'), findsNothing);
    expect(find.byIcon(Icons.manage_accounts_outlined), findsNothing);
    await drainSnackBars(tester);

    // Leave the group: badge + data stays + rejoin action appears.
    await tester.tap(find.text('Выйти из группы'));
    await tester.pumpAndSettle();
    expect(find.text('Выйти из группы?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Выйти'));
    await tester.pumpAndSettle();
    final String aliceId = (await alice.repo.myProfile())!.id;
    expect((await alice.repo.readManifest())!.memberById(aliceId)!.leftAt, isNotNull);
    expect(find.text('вышел'), findsOneWidget);
    expect(find.text('Вернуться в группу'), findsOneWidget);
    await drainSnackBars(tester);

    // Rejoin clears the badge.
    await tester.tap(find.text('Вернуться в группу'));
    await tester.pumpAndSettle();
    expect((await alice.repo.readManifest())!.memberById(aliceId)!.leftAt, isNull);
    expect(find.text('вышел'), findsNothing);
    expect(find.text('Выйти из группы'), findsOneWidget);
    await drainSnackBars(tester);

    await unmountApp(tester);
  });
}
