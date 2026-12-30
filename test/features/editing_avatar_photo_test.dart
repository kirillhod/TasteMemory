import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tastememory/core/files/photo_picker.dart';
import 'package:tastememory/core/models/models.dart';
import 'package:tastememory/core/sync_core/photo_archive.dart';
import 'package:tastememory/core/ui/profile_avatar.dart';
import 'package:tastememory/features/group/create_group_screen.dart';
import 'package:tastememory/features/group/group_page.dart';
import 'package:tastememory/features/manual/manual_add_screen.dart';
import 'package:tastememory/features/manual/product_edit_screen.dart';
import 'package:tastememory/features/settings/settings_screen.dart';
import 'package:tastememory/features/verdict/presentation/product_card_screen.dart';

import '../support/test_harness.dart';

const String pngBase64 =
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=';
const String avatarPng = 'data:image/png;base64,$pngBase64';
const String gtinYogurt = '04605825007430';

File writeTempPng() {
  final Directory dir = Directory.systemTemp.createTempSync('tastememory_widget_photo_');
  addTearDown(() {
    try {
      dir.deleteSync(recursive: true);
    } on Object {
      // Best-effort temp cleanup.
    }
  });
  final File file = File('${dir.path}${Platform.pathSeparator}product.png');
  file.writeAsBytesSync(base64Decode(pngBase64));
  return file;
}

void main() {
  setUpAll(setUpTestHarness);

  group('product photo source', () {
    testWidgets('manual add offers camera and gallery; a camera photo is attached', (
      WidgetTester tester,
    ) async {
      useTallViewport(tester);
      final TestHarness h = TestHarness();
      addTearDown(h.close);
      await h.onboard(withFamily: false);
      final File photo = writeTempPng();
      h.photos.nextPath = photo.path;

      await tester.pumpWidget(wrapApp(h, const ManualAddScreen()));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, 'Йогурт домашний');
      await tester.pump();

      await tester.tap(find.text('Choose photo'));
      await tester.pumpAndSettle();
      expect(find.text('Where should the photo come from?'), findsOneWidget);
      expect(find.text('Take a photo'), findsOneWidget);
      expect(find.text('Choose from gallery'), findsOneWidget);

      await tester.tap(find.text('Take a photo'));
      await tester.pumpAndSettle();
      expect(h.photos.calls, 1);
      expect(h.photos.lastSource, PhotoSource.camera);
      expect(find.text('Replace photo'), findsOneWidget);
      expect(find.text('Remove photo'), findsOneWidget);

      await tester.tap(find.text('Add product'));
      await tester.pumpAndSettle();
      await settleDatabase(tester);
      final List<Product> products = await repoProducts(tester, h);
      expect(products.single.name, 'Йогурт домашний');
      expect(products.single.photoPath, photo.path);
      await drainSnackBars(tester);
      await unmountApp(tester);
    });
  });

  group('product editing', () {
    testWidgets('edit product: change name, brand and photo (gallery); verdicts stay', (
      WidgetTester tester,
    ) async {
      useTallViewport(tester);
      final TestHarness h = TestHarness();
      addTearDown(h.close);
      await h.onboard(withFamily: false);
      final Product product = await h.repo.quickAddProduct(
        gtin14: gtinYogurt,
        name: 'Товар 7430',
      );
      await h.repo.putVerdict(
        productRef: product.ref,
        space: Space.personal,
        value: VerdictValue.buy,
        note: 'любимый',
      );
      final File photo = writeTempPng();
      h.photos.nextPath = photo.path;

      await tester.pumpWidget(wrapApp(h, ProductCardScreen(productRef: product.ref)));
      await settleDatabase(tester);
      expect(find.text('Товар 7430'), findsOneWidget);

      await tester.tap(find.byTooltip('Edit product'));
      await tester.pumpAndSettle();
      await settleDatabase(tester);
      expect(find.byType(ProductEditScreen), findsOneWidget);
      expect(find.text('Edit product'), findsOneWidget);
      final List<TextField> fields = tester.widgetList<TextField>(find.byType(TextField)).toList();
      expect(fields, hasLength(8));
      expect(fields[0].controller!.text, 'Товар 7430');
      expect(fields[1].controller!.text, isEmpty);
      for (final TextField detail in fields.skip(2)) {
        expect(detail.controller!.text, isEmpty);
      }

      await tester.enterText(find.byType(TextField).at(0), 'Йогурт клубничный');
      await tester.enterText(find.byType(TextField).at(1), 'Молочная ферма');
      await tester.pump();

      await tester.tap(find.text('Choose photo'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Choose from gallery'));
      await tester.pumpAndSettle();
      expect(h.photos.lastSource, PhotoSource.gallery);
      expect(find.text('Replace photo'), findsOneWidget);

      await tester.tap(find.text('Save changes'));
      await tester.pumpAndSettle();
      await settleDatabase(tester);

      expect(find.byType(ProductEditScreen), findsNothing);
      expect(find.byType(ProductCardScreen), findsOneWidget);
      expect(find.text('Йогурт клубничный'), findsOneWidget);
      expect(find.text('Молочная ферма'), findsOneWidget);
      expect(find.text('My verdict'), findsOneWidget);

      final Product saved = (await h.repo.productByRef(product.ref))!;
      expect(saved.name, 'Йогурт клубничный');
      expect(saved.brand, 'Молочная ферма');
      expect(saved.photoPath, photo.path);
      final List<Verdict> verdicts = await repoVerdicts(tester, h);
      expect(verdicts.single.note, 'любимый');
      expect(find.text('Product saved'), findsOneWidget);

      await drainSnackBars(tester);
      await unmountApp(tester);
    });
  });

  group('avatar from gallery / camera', () {
    testWidgets('settings profile: take a photo as avatar, save, then remove it', (
      WidgetTester tester,
    ) async {
      useTallViewport(tester);
      final TestHarness h = TestHarness();
      addTearDown(h.close);
      await h.onboard(withFamily: true, name: 'Me', emoji: '🙂');
      await h.repo.createGroup(name: 'Друзья');
      h.photos.nextAvatar = avatarPng;

      await tester.pumpWidget(wrapApp(h, const SettingsScreen()));
      await settleDatabase(tester);
      expect(find.text('Choose photo'), findsNWidgets(2));
      expect(find.byType(ProfileAvatar), findsNWidgets(2));

      await tester.tap(find.text('Choose photo').first);
      await tester.pumpAndSettle();
      expect(find.text('Where should the photo come from?'), findsOneWidget);
      await tester.tap(find.text('Take a photo'));
      await tester.pumpAndSettle();
      expect(h.photos.avatarCalls, 1);
      expect(h.photos.lastAvatarSource, PhotoSource.camera);
      expect(find.byTooltip('Remove photo'), findsOneWidget);
      expect(tester.widget<ProfileAvatar>(find.byType(ProfileAvatar).first).avatar, avatarPng);

      await tester.tap(find.widgetWithText(FilledButton, 'Save profile'));
      await tester.pumpAndSettle();
      await settleDatabase(tester);
      expect((await h.repo.myProfile())!.avatar, avatarPng);
      expect((await h.repo.readManifest())!.members.single.avatar, avatarPng);

      await tester.tap(find.byTooltip('Remove photo'));
      await tester.pumpAndSettle();
      expect(tester.widget<ProfileAvatar>(find.byType(ProfileAvatar).first).avatar, isNull);
      await tester.tap(find.widgetWithText(FilledButton, 'Save profile'));
      await tester.pumpAndSettle();
      await settleDatabase(tester);
      expect((await h.repo.myProfile())!.avatar, isNull);
      expect((await h.repo.readManifest())!.members.single.avatar, isNull);

      await drainSnackBars(tester);
      await unmountApp(tester);
    });

    testWidgets(
      'create group: the avatar picker sets the group avatar and leaves my profile avatar alone',
      (WidgetTester tester) async {
        useTallViewport(tester);
        final TestHarness h = TestHarness();
        addTearDown(h.close);
        await h.onboard(withFamily: true, name: 'Me', emoji: '🙂');
        const String profileAvatar = 'data:image/png;base64,AAAA';
        await h.repo.updateProfile(name: 'Me', emoji: '🙂', avatar: profileAvatar);
        h.photos.nextAvatar = avatarPng;

        await tester.pumpWidget(wrapApp(h, const CreateGroupScreen()));
        await tester.pumpAndSettle();

        expect(find.text('Choose photo'), findsOneWidget);
        expect(find.text('Replace photo'), findsNothing);
        await tester.tap(find.text('Choose photo'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Choose from gallery'));
        await tester.pumpAndSettle();
        expect(h.photos.lastAvatarSource, PhotoSource.gallery);
        expect(find.text('Replace photo'), findsOneWidget);
        expect(
          find.byWidgetPredicate(
            (Widget w) => w is ProfileAvatar && w.avatar == avatarPng && w.emoji == '👥',
          ),
          findsOneWidget,
        );

        await tester.tap(find.text('Create and show invite'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('I understand that this data will be available to the group members'));
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(FilledButton, 'Continue'));
        await tester.pumpAndSettle();

        final GroupManifest manifest = (await h.repo.readManifest())!;
        expect(manifest.avatar, avatarPng);
        expect(manifest.emoji, kDefaultGroupEmoji);
        expect(manifest.members.single.avatar, profileAvatar);
        expect((await h.repo.myProfile())!.avatar, profileAvatar);
        await unmountApp(tester);
      },
    );

    testWidgets('export with photos produces a ZIP with JSON + content-addressed photo', (
      WidgetTester tester,
    ) async {
      useTallViewport(tester);
      final TestHarness h = TestHarness();
      addTearDown(h.close);
      await h.onboard(withFamily: true);
      await h.repo.createGroup(name: 'Group');
      final File photo = writeTempPng();
      final Product product = await h.repo.createManualProduct(name: 'Йогурт', photoPath: photo.path);
      await h.repo.putVerdict(productRef: product.ref, space: Space.group, value: VerdictValue.buy);
      h.files.exportResult = 'saved.zip';

      await tester.pumpWidget(wrapApp(h, const GroupPage()));
      await settleDatabase(tester);
      await tester.tap(find.byTooltip('Share and export'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save to files'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('With photos (ZIP)'));
      await tester.pumpAndSettle();
      await settleDatabase(tester);

      expect(h.files.lastExportedName, startsWith('tastememory-group-'));
      expect(h.files.lastExportedName, endsWith('-with-photos.zip'));
      expect(h.files.lastExportedMime, 'application/zip');
      final Uint8List bytes = h.files.lastExportedBytes!;
      final DecodedExportArchive decoded = decodeExportBytes(bytes);
      expect(decoded.bundle.products.single.photoHash, product.photoHash);
      expect(decoded.bundle.products.single.photoHash, isNotNull);
      expect(decoded.photos[product.photoHash], base64Decode(pngBase64));

      await drainSnackBars(tester);
      await unmountApp(tester);
    });

    testWidgets('import a with-photos ZIP: preview shows photos, local photo is attached', (
      WidgetTester tester,
    ) async {
      useTallViewport(tester);
      final TestHarness source = TestHarness();
      addTearDown(source.close);
      await source.onboard(withFamily: true);
      await source.repo.createGroup(name: 'Group');
      final File photo = writeTempPng();
      final Product product = await source.repo.createManualProduct(name: 'Йогурт', photoPath: photo.path);
      await source.repo.putVerdict(productRef: product.ref, space: Space.group, value: VerdictValue.buy);
      final ExportBundle bundle = await source.repo.buildGroupExportBundle();
      final Uint8List zip = encodeExportZip(
        bundle,
        source.repo.collectPhotoBytes(bundle.products),
      );

      final TestHarness h = TestHarness();
      addTearDown(h.close);
      await h.onboard(withFamily: false);
      h.files.nextImportBytes = zip;
      h.files.nextImportName = 'group-with-photos.zip';

      await tester.pumpWidget(wrapApp(h, const GroupPage()));
      await settleDatabase(tester);
      await tester.tap(find.text('Import file'));
      await tester.pumpAndSettle();
      expect(find.text('Import preview'), findsOneWidget);
      expect(find.text('Photos in archive: 1'), findsOneWidget);

      await tester.tap(find.text('Import'));
      await tester.pumpAndSettle();
      await settleDatabase(tester);
      expect(find.text('Import complete'), findsOneWidget);
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      await settleDatabase(tester);

      final List<Product> products = await repoProducts(tester, h);
      expect(products.single.photoHash, product.photoHash);
      expect(products.single.photoPath, isNotNull);
      expect(File(products.single.photoPath!).readAsBytesSync(), base64Decode(pngBase64));
      await unmountApp(tester);
    });

    testWidgets('group page renders a custom avatar photo for a member', (
      WidgetTester tester,
    ) async {
      useTallViewport(tester);
      final TestHarness h = TestHarness();
      addTearDown(h.close);
      await h.onboard(withFamily: true, name: 'Me', emoji: '🙂');
      await h.repo.createGroup(name: 'Group');
      await h.repo.updateProfile(name: 'Me', emoji: '🙂', avatar: avatarPng);

      await tester.pumpWidget(wrapApp(h, const GroupPage()));
      await settleDatabase(tester);
      expect(find.text('Group'), findsWidgets);
      expect(
        find.byWidgetPredicate((Widget w) => w is ProfileAvatar && w.avatar == avatarPng),
        findsWidgets,
      );
      expect(find.byType(Image), findsWidgets);
      await unmountApp(tester);
    });
  });
}
