import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tastememory/core/files/photo_picker.dart';
import 'package:tastememory/core/models/models.dart';
import 'package:tastememory/core/ui/profile_avatar.dart';
import 'package:tastememory/features/group/group_page.dart';
import 'package:tastememory/features/group/group_profile_screen.dart';
import 'package:tastememory/features/settings/settings_screen.dart';

import '../../support/test_harness.dart';

const String avatarPng =
    'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=';

void main() {
  setUpAll(setUpTestHarness);

  testWidgets('group profile edit: avatar photo, emoji and name are saved and shown everywhere', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: true, name: 'Я', emoji: '🙂');
    final GroupManifest created = await h.repo.createGroup(name: 'Семья');
    h.photos.nextAvatar = avatarPng;

    await tester.pumpWidget(wrapApp(h, const GroupPage()));
    await settleDatabase(tester);
    expect(find.byTooltip('Изменить группу'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (Widget w) => w is ProfileAvatar && w.emoji == kDefaultGroupEmoji && w.avatar == null,
      ),
      findsWidgets,
    );

    await tester.tap(find.byTooltip('Изменить группу'));
    await tester.pumpAndSettle();
    expect(find.byType(GroupProfileScreen), findsOneWidget);
    expect(find.text('Профиль группы'), findsOneWidget);
    expect(find.byType(TextField), findsNWidgets(2));

    // Pick a custom photo avatar from the gallery.
    await tester.tap(find.text('Выбрать фото'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Выбрать из галереи'));
    await tester.pumpAndSettle();
    expect(h.photos.avatarCalls, 1);
    expect(h.photos.lastAvatarSource, PhotoSource.gallery);
    expect(find.text('Заменить фото'), findsOneWidget);
    expect(find.byTooltip('Убрать фото'), findsOneWidget);
    expect(tester.widget<ProfileAvatar>(find.byType(ProfileAvatar)).avatar, avatarPng);

    // Name + emoji field (no bulky emoji chips).
    expect(find.byType(ChoiceChip), findsNothing);
    await tester.enterText(find.byType(TextField).first, 'Друзья');
    await tester.enterText(find.byType(TextField).at(1), '🎉');
    await tester.pump();
    final FilledButton save = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Сохранить группу'),
    );
    expect(save.onPressed, isNotNull);
    await tester.tap(find.widgetWithText(FilledButton, 'Сохранить группу'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);

    final GroupManifest updated = (await h.repo.readManifest())!;
    expect(updated.groupId, created.groupId);
    expect(updated.name, 'Друзья');
    expect(updated.emoji, '🎉');
    expect(updated.avatar, avatarPng);
    expect(updated.profileUpdatedAt, isNotNull);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    expect(find.byType(GroupProfileScreen), findsNothing);
    expect(find.text('Друзья'), findsWidgets);
    expect(
      find.byWidgetPredicate((Widget w) => w is ProfileAvatar && w.avatar == avatarPng),
      findsWidgets,
    );

    await drainSnackBars(tester);
    await unmountApp(tester);
  });

  testWidgets('group profile edit guards unsaved changes on Back', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: true, name: 'Я', emoji: '🙂');
    await h.repo.createGroup(name: 'Семья');

    await tester.pumpWidget(wrapApp(h, const GroupPage()));
    await settleDatabase(tester);
    await tester.tap(find.byTooltip('Изменить группу'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(1), '🏠');
    await tester.pump();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Есть несохранённые изменения'), findsOneWidget);
    await tester.tap(find.text('Остаться'));
    await tester.pumpAndSettle();
    expect(find.byType(GroupProfileScreen), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Не сохранять'));
    await tester.pumpAndSettle();
    expect(find.byType(GroupProfileScreen), findsNothing);
    expect((await h.repo.readManifest())!.emoji, kDefaultGroupEmoji);
    await unmountApp(tester);
  });

  testWidgets('settings group section uses the same unified avatar/emoji fields', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: true, name: 'Я', emoji: '🙂');
    final GroupManifest created = await h.repo.createGroup(name: 'Семья');

    await tester.pumpWidget(wrapApp(h, const SettingsScreen()));
    await settleDatabase(tester);
    expect(find.text('Выбрать фото'), findsNWidgets(2));
    expect(find.byType(ProfileAvatar), findsNWidgets(2));
    expect(find.text('Эмодзи'), findsOneWidget);
    expect(find.text('Эмодзи группы'), findsOneWidget);
    expect(find.byType(ChoiceChip), findsNothing);
    expect(find.textContaining('ID группы: ${created.groupId}'), findsOneWidget);
    final List<TextField> fields = tester.widgetList<TextField>(find.byType(TextField)).toList();
    expect(fields, hasLength(4));
    expect(fields[2].controller!.text, 'Семья');
    expect(fields[3].controller!.text, '👥');

    await tester.ensureVisible(find.byType(TextField).at(2));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(2), 'Друзья');
    await tester.enterText(find.byType(TextField).at(3), '🎉');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Сохранить группу'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    final GroupManifest renamed = (await h.repo.readManifest())!;
    expect(renamed.emoji, '🎉');
    expect(renamed.name, 'Друзья');
    expect(renamed.groupId, created.groupId);
    expect(renamed.key, created.key);
    expect(renamed.nameUpdatedAt, isNotNull);
    expect(find.text('Группа сохранена'), findsOneWidget);

    await drainSnackBars(tester);
    await unmountApp(tester);
  });
}
