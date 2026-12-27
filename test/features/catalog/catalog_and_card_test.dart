import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:tastememory/core/barcode/code_resolver.dart';
import 'package:tastememory/core/data/setting_keys.dart';
import 'package:tastememory/core/files/photo_picker.dart';
import 'package:tastememory/core/models/models.dart';
import 'package:tastememory/core/off/off_client.dart';
import 'package:tastememory/core/providers.dart';
import 'package:tastememory/core/ui/verdict_style.dart';
import 'package:tastememory/features/catalog/presentation/catalog_page.dart';
import 'package:tastememory/features/group/join_qr_screen.dart';
import 'package:tastememory/features/scanner/application/scanner_providers.dart';
import 'package:tastememory/features/scanner/presentation/unknown_product_screen.dart';
import 'package:tastememory/features/shell/home_tab.dart';
import 'package:tastememory/features/verdict/presentation/product_card_screen.dart';

import '../../support/test_harness.dart';

const String gtinYogurt = '04605825007430'; // EAN-13 4605825007430
const String gtinKefir = '04607003121549'; // EAN-13 4607003121549

Finder _rowDot(VerdictValue value) => find.descendant(
  of: find.byType(ListTile),
  matching: find.byWidgetPredicate((Widget w) => w is VerdictDot && w.value == value),
);

void main() {
  setUpAll(setUpTestHarness);

  group('catalog (S1 / S5)', () {
    testWidgets('personal space: banner, my dots, search, filters, opening the card', (
      WidgetTester tester,
    ) async {
      final TestHarness h = TestHarness();
      addTearDown(h.close);
      await h.onboard(withFamily: false);
      await seedPersonalVerdict(
        h,
        gtin: gtinYogurt,
        name: 'Йогурт клубничный',
        value: VerdictValue.buy,
        stars: 5,
        note: 'вкусно',
      );
      await seedPersonalVerdict(h, gtin: gtinKefir, name: 'Кефир', value: VerdictValue.never);

      await tester.pumpWidget(wrapApp(h, const CatalogPage()));
      await settleDatabase(tester);

      // S5: rows with my dots.
      expect(find.text('Йогурт клубничный'), findsOneWidget);
      expect(find.text('Кефир'), findsOneWidget);
      expect(_rowDot(VerdictValue.buy), findsOneWidget);
      expect(_rowDot(VerdictValue.never), findsOneWidget);

      // Filter "Не беру": only "Кефир" remains.
      await tester.tap(find.text('Не беру'));
      await tester.pumpAndSettle();
      expect(find.text('Кефир'), findsOneWidget);
      expect(find.text('Йогурт клубничный'), findsNothing);

      // Filter "Все" again.
      await tester.tap(find.text('Все'));
      await tester.pumpAndSettle();
      expect(find.text('Йогурт клубничный'), findsOneWidget);
      expect(find.text('Кефир'), findsOneWidget);

      // Search by name.
      await tester.enterText(find.byType(TextField), 'йогурт');
      await tester.pumpAndSettle();
      expect(find.text('Йогурт клубничный'), findsOneWidget);
      expect(find.text('Кефир'), findsNothing);

      // Search with no matches shows the honest "nothing found" state.
      await tester.enterText(find.byType(TextField), 'нет такого');
      await tester.pumpAndSettle();
      expect(find.text('Ничего не найдено'), findsOneWidget);

      // Clear restores both rows.
      await tester.tap(find.byTooltip('Очистить'));
      await tester.pumpAndSettle();
      expect(find.text('Йогурт клубничный'), findsOneWidget);
      expect(find.text('Кефир'), findsOneWidget);

      // Tapping a row opens the product card.
      await tester.tap(find.text('Йогурт клубничный'));
      await tester.pumpAndSettle();
      await settleDatabase(tester);
      expect(find.byType(ProductCardScreen), findsOneWidget);
      expect(find.text('Мой вердикт'), findsOneWidget);
      expect(find.text('Беру — понравилось'), findsOneWidget);

      await unmountApp(tester);
    });

    testWidgets('choosing "Семья" without a group shows S6.0 instead of the list', (
      WidgetTester tester,
    ) async {
      final TestHarness h = TestHarness();
      addTearDown(h.close);
      await h.onboard(withFamily: false);
      await seedPersonalVerdict(h, gtin: gtinYogurt, name: 'Йогурт', value: VerdictValue.buy);

      await tester.pumpWidget(wrapApp(h, const CatalogPage()));
      await settleDatabase(tester);
      expect(find.byType(SegmentedButton<Space>), findsNothing);

      final ProviderContainer container = ProviderScope.containerOf(
        tester.element(find.byType(CatalogPage)),
      );
      container.read(spaceSelectionProvider.notifier).select(Space.group);
      await tester.pumpAndSettle();

      expect(find.text('Групповая база'), findsOneWidget);
      expect(find.text('Создать группу'), findsOneWidget);
      expect(find.text('Импорт файла'), findsOneWidget);
      expect(find.text('Присоединиться'), findsOneWidget);
      // Personal verdicts are not shown in the family space.
      expect(find.text('Йогурт'), findsNothing);

      await tester.tap(find.text('Присоединиться'));
      await tester.pumpAndSettle();
      expect(find.byType(JoinQrScreen), findsOneWidget);
      expect(find.text('Присоединиться к группе'), findsOneWidget);
      await tester.tap(find.text('Сканировать камерой'));
      await tester.pumpAndSettle();
      expect(find.byType(JoinQrScreen), findsNothing);
      expect(container.read(homeTabProvider), HomeTab.scan);
      expect(container.read(scannerPurposeProvider), ScannerPurpose.invite);
      await unmountApp(tester);
    });

    testWidgets('family space: my dot + family aggregate; switching to personal shows only personal', (
      WidgetTester tester,
    ) async {
      useTallViewport(tester);
      final TestHarness h = TestHarness();
      addTearDown(h.close);
      await h.onboard(withFamily: true);
      await h.repo.createGroup(name: 'Семья');
      final Product p = await h.repo.quickAddProduct(gtin14: gtinYogurt, name: 'Йогурт');
      await h.repo.putVerdict(productRef: p.ref, space: Space.group, value: VerdictValue.buy, note: 'мой');
      await seedFamilyOpinion(
        h,
        productRef: p.ref,
        productName: 'Йогурт',
        value: VerdictValue.never,
        note: 'маме не зашло',
        receivedAgo: const Duration(hours: 2),
      );

      await tester.pumpWidget(wrapApp(h, const CatalogPage()));
      await settleDatabase(tester);

      // Default space is "Семья" after onboarding "С семьёй" + created group.
      expect(find.textContaining('никогда не покидают телефон'), findsNothing);
      expect(find.text('Йогурт'), findsOneWidget);
      expect(_rowDot(VerdictValue.buy), findsOneWidget); // my dot only
      expect(_rowDot(VerdictValue.never), findsOneWidget); // mom's aggregate
      expect(find.descendant(of: find.byType(ListTile), matching: find.text('1')), findsOneWidget);

      // The only space switcher is the app bar context switcher.
      expect(find.byType(SegmentedButton<Space>), findsNothing);
      await tester.tap(find.byIcon(Icons.arrow_drop_down));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Личное'));
      await tester.pumpAndSettle();
      expect(find.text('Йогурт'), findsNothing);
      expect(find.text('Пока пусто'), findsOneWidget);

      // The product card also shows the current target space without a
      // second switcher.
      await tester.tap(find.byIcon(Icons.arrow_drop_down));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Семья'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Йогурт'));
      await tester.pumpAndSettle();
      await settleDatabase(tester);
      expect(find.byType(ProductCardScreen), findsOneWidget);
      expect(find.byType(SegmentedButton<Space>), findsNothing);
      expect(find.text('Пишу в: Семья'), findsOneWidget);

      await unmountApp(tester);
    });

    testWidgets('a product added without a verdict stays in the catalog (all filter)', (
      WidgetTester tester,
    ) async {
      final TestHarness h = TestHarness();
      addTearDown(h.close);
      await h.onboard(withFamily: false);
      await h.repo.quickAddProduct(gtin14: gtinYogurt, name: 'Йогурт без вердикта');

      await tester.pumpWidget(wrapApp(h, const CatalogPage()));
      await settleDatabase(tester);
      expect(find.text('Йогурт без вердикта'), findsOneWidget);

      // Verdict filters exclude it, "Все" shows it again.
      await tester.tap(find.text('Не беру'));
      await tester.pumpAndSettle();
      expect(find.text('Йогурт без вердикта'), findsNothing);
      await tester.tap(find.text('Все'));
      await tester.pumpAndSettle();
      expect(find.text('Йогурт без вердикта'), findsOneWidget);

      // Opening the row shows the no-verdict card; back without a verdict keeps
      // the product in the list.
      await tester.tap(find.text('Йогурт без вердикта'));
      await tester.pumpAndSettle();
      await settleDatabase(tester);
      expect(find.byType(ProductCardScreen), findsOneWidget);
      expect(find.text('Вашего вердикта пока нет'), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await settleDatabase(tester);
      expect(find.text('Йогурт без вердикта'), findsOneWidget);

      await unmountApp(tester);
    });
  });

  group('product card (S3)', () {
    testWidgets('one tap writes a verdict; change value, stars, note, try queue, delete (D3)', (
      WidgetTester tester,
    ) async {
      useTallViewport(tester);
      final TestHarness h = TestHarness();
      addTearDown(h.close);
      await h.onboard(withFamily: false);
      final Product p = await h.repo.quickAddProduct(gtin14: gtinYogurt, name: 'Йогурт клубничный');

      await tester.pumpWidget(wrapApp(h, ProductCardScreen(productRef: p.ref)));
      await settleDatabase(tester);

      // State (b): no verdict yet.
      expect(find.text('Вашего вердикта пока нет'), findsOneWidget);
      expect(find.text('Оцените товар — один тап, работает офлайн'), findsOneWidget);

      // One tap → verdict written instantly, offline.
      await tester.tap(find.text('Беру'));
      await settleDatabase(tester);
      Verdict verdict = (await repoVerdicts(tester, h)).single;
      expect(verdict.value, VerdictValue.buy);
      final int startVersion = verdict.version;
      expect(startVersion, greaterThan(1)); // epoch-ms floor, ADR-048
      expect(verdict.space, Space.personal);
      expect(verdict.authorId, await h.myId());
      expect(find.text('Мой вердикт'), findsOneWidget);
      expect(find.text('Беру — понравилось'), findsOneWidget);

      // Change verdict value.
      await tester.tap(find.text('Не беру'));
      await settleDatabase(tester);
      verdict = (await repoVerdicts(tester, h)).single;
      expect(verdict.value, VerdictValue.never);
      expect(verdict.version, startVersion + 1);
      expect(find.text('Не беру'), findsWidgets);

      // Stars: tap the 4th star.
      await tester.tap(find.byIcon(Icons.star_border_rounded).at(3));
      await settleDatabase(tester);
      verdict = (await repoVerdicts(tester, h)).single;
      expect(verdict.stars, 4);
      expect(verdict.version, startVersion + 2);
      expect(find.byIcon(Icons.star_rounded), findsNWidgets(4));

      // Note.
      await tester.enterText(find.byType(TextField), 'приторный');
      await tester.tap(find.text('Сохранить заметку'));
      await settleDatabase(tester);
      verdict = (await repoVerdicts(tester, h)).single;
      expect(verdict.note, 'приторный');
      expect(verdict.version, startVersion + 3);

      // "На пробу" toggle.
      await tester.tap(find.text('На пробу'));
      await settleDatabase(tester);
      expect((await repoTryItems(tester, h)).single.status, TryStatus.pending);
      expect(find.text('Убрать из «На пробу»'), findsOneWidget);
      await tester.tap(find.text('Убрать из «На пробу»'));
      await settleDatabase(tester);
      expect(await repoTryItems(tester, h), isEmpty);

      // D3: delete → confirmation → tombstone, UI returns to state (b).
      await tester.tap(find.text('Удалить вердикт'));
      await tester.pumpAndSettle();
      expect(find.text('Удалить вердикт?'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Удалить'));
      await settleDatabase(tester);
      verdict = (await repoVerdicts(tester, h)).single;
      expect(verdict.deleted, isTrue);
      expect(verdict.version, startVersion + 4);
      expect(find.text('Вашего вердикта пока нет'), findsOneWidget);
      expect(find.text('Беру — понравилось'), findsNothing);

      await drainSnackBars(tester);
      await unmountApp(tester);
    });

    testWidgets('delete verdict keeps the catalog row; delete product removes it via edit screen', (
      WidgetTester tester,
    ) async {
      useTallViewport(tester);
      final TestHarness h = TestHarness();
      addTearDown(h.close);
      await h.onboard(withFamily: false);
      final Product p = await h.repo.quickAddProduct(gtin14: gtinYogurt, name: 'Йогурт клубничный');
      await h.repo.putVerdict(
        productRef: p.ref,
        space: Space.personal,
        value: VerdictValue.buy,
        stars: 5,
        note: 'вкусно',
      );

      await tester.pumpWidget(wrapApp(h, const CatalogPage()));
      await settleDatabase(tester);
      expect(find.text('Йогурт клубничный'), findsOneWidget);

      // Open the card and delete only my verdict.
      await tester.tap(find.text('Йогурт клубничный'));
      await tester.pumpAndSettle();
      await settleDatabase(tester);
      await tester.tap(find.text('Удалить вердикт'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Удалить'));
      await settleDatabase(tester);
      expect(find.text('Вашего вердикта пока нет'), findsOneWidget);

      // Back in the catalog the product remains, without my dot.
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await settleDatabase(tester);
      expect(find.text('Йогурт клубничный'), findsOneWidget);
      expect(_rowDot(VerdictValue.buy), findsNothing);
      expect(_rowDot(VerdictValue.never), findsNothing);

      // Edit pencil → "Удалить товар" with confirmation removes the product.
      await tester.tap(find.text('Йогурт клубничный'));
      await tester.pumpAndSettle();
      await settleDatabase(tester);
      await tester.tap(find.byTooltip('Редактировать товар'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Удалить товар'));
      await tester.tap(find.text('Удалить товар'));
      await tester.pumpAndSettle();
      expect(find.text('Удалить товар?'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Удалить'));
      await settleDatabase(tester);
      await tester.pumpAndSettle();

      expect(await h.repo.productByRef(p.ref), isNull);
      expect(find.byType(ProductCardScreen), findsNothing);
      expect(find.text('Йогурт клубничный'), findsNothing);
      expect(find.text('Пока пусто'), findsOneWidget);

      await drainSnackBars(tester);
      await unmountApp(tester);
    });

    testWidgets('lock in the group space: D2 only the first time, then personal copy + group tombstone', (
      WidgetTester tester,
    ) async {
      useTallViewport(tester);
      final TestHarness h = TestHarness();
      addTearDown(h.close);
      await h.onboard(withFamily: true);
      await h.repo.createGroup(name: 'Семья');
      final Product p = await h.repo.quickAddProduct(gtin14: gtinYogurt, name: 'Йогурт');
      await h.repo.putVerdict(
        productRef: p.ref,
        space: Space.group,
        value: VerdictValue.buy,
        stars: 5,
        note: 'клубничный',
      );

      await tester.pumpWidget(wrapApp(h, ProductCardScreen(productRef: p.ref)));
      await settleDatabase(tester);
      expect(find.text('Беру — понравилось'), findsOneWidget);
      expect(find.text('Мнения группы'), findsOneWidget);
      expect(find.text('Других мнений пока нет — пригласите участников в группу.'), findsOneWidget);

      // First lock: D2 is shown; cancel changes nothing.
      await tester.tap(find.text('Только для меня'));
      await tester.pumpAndSettle();
      expect(find.text('Нельзя развидеть'), findsOneWidget);
      expect(find.textContaining('гарантировать, что он нигде не остался, нельзя'), findsOneWidget);
      await tester.tap(find.text('Отмена'));
      await tester.pumpAndSettle();

      List<Verdict> rows = await repoVerdicts(tester, h);
      expect(rows.single.space, Space.group);
      expect(rows.single.deleted, isFalse);
      final int groupVersion = rows.single.version;
      expect(await h.repo.getSetting(SettingKeys.lockWarned), isNull);

      // Confirm: personal copy + group tombstone + warning remembered.
      await tester.tap(find.text('Только для меня'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Всё равно скрыть'));
      await settleDatabase(tester);

      rows = await repoVerdicts(tester, h);
      final Verdict personal = rows.singleWhere((Verdict v) => v.space == Space.personal);
      final Verdict group = rows.singleWhere((Verdict v) => v.space == Space.group);
      expect(personal.value, VerdictValue.buy);
      expect(personal.stars, 5);
      expect(personal.note, 'клубничный');
      expect(personal.deleted, isFalse);
      expect(group.deleted, isTrue);
      expect(group.version, groupVersion + 1);
      expect(await h.repo.getSetting(SettingKeys.lockWarned), '1');
      // The card is still in the group space: my group verdict is gone.
      expect(find.text('Вашего вердикта пока нет'), findsOneWidget);
      expect(find.text('Беру — понравилось'), findsNothing);

      await drainSnackBars(tester);
      await unmountApp(tester);
    });

    testWidgets('family opinions: author, stars, note, "left" badge and the >24 h freshness line', (
      WidgetTester tester,
    ) async {
      useTallViewport(tester);
      final TestHarness h = TestHarness();
      addTearDown(h.close);
      await h.onboard(withFamily: true);
      await h.repo.createGroup(name: 'Семья');
      final Product p = await h.repo.quickAddProduct(gtin14: gtinKefir, name: 'Кефир');
      await seedFamilyOpinion(
        h,
        productRef: p.ref,
        productName: 'Кефир',
        value: VerdictValue.buy,
        stars: 4,
        note: 'детям нравится',
        receivedAgo: const Duration(hours: 25),
        left: true,
      );

      await tester.pumpWidget(wrapApp(h, ProductCardScreen(productRef: p.ref)));
      await settleDatabase(tester);

      expect(find.text('Мнения группы'), findsOneWidget);
      expect(find.text('Мама'), findsOneWidget);
      expect(find.text('вышел'), findsOneWidget);
      expect(find.text('★★★★☆'), findsOneWidget);
      expect(find.text('«детям нравится»'), findsOneWidget);
      expect(find.textContaining('Данные от Мама получены больше 24 часов назад'), findsOneWidget);

      await unmountApp(tester);
    });

    testWidgets('fresh family data (< 24 h) shows no freshness line and no "left" badge', (
      WidgetTester tester,
    ) async {
      useTallViewport(tester);
      final TestHarness h = TestHarness();
      addTearDown(h.close);
      await h.onboard(withFamily: true);
      await h.repo.createGroup(name: 'Семья');
      final Product p = await h.repo.quickAddProduct(gtin14: gtinKefir, name: 'Кефир');
      await seedFamilyOpinion(
        h,
        productRef: p.ref,
        productName: 'Кефир',
        authorId: 'dad',
        authorName: 'Папа',
        emoji: '👨',
        value: VerdictValue.never,
        note: 'кислый',
        receivedAgo: const Duration(hours: 2),
      );

      await tester.pumpWidget(wrapApp(h, ProductCardScreen(productRef: p.ref)));
      await settleDatabase(tester);

      expect(find.text('Папа'), findsOneWidget);
      expect(find.text('«кислый»'), findsOneWidget);
      expect(find.text('вышел'), findsNothing);
      expect(find.textContaining('получены больше 24 часов назад'), findsNothing);
      expect(find.text('Данные от Папа получены больше 24 часов назад'), findsNothing);

      await unmountApp(tester);
    });
  });

  group('unknown product (S3c / D5)', () {
    testWidgets('product card expands OFF details: ingredients, allergens, weight, category, manufacturer, origin', (
      WidgetTester tester,
    ) async {
      useTallViewport(tester);
      final TestHarness h = TestHarness();
      addTearDown(h.close);
      await h.onboard(withFamily: false);
      final Product p = await h.repo.quickAddProduct(gtin14: gtinYogurt, name: 'Йогурт');
      await h.repo.applyOffEnrichment(
        ref: p.ref,
        brand: 'Бренд',
        ingredients: 'Молоко, закваска',
        allergens: 'молоко',
        quantity: '500 г',
        categories: 'Йогурты',
        manufacturer: 'Молочная ферма',
        origin: 'Россия, Москва',
        overwriteName: false,
      );

      await tester.pumpWidget(wrapApp(h, ProductCardScreen(productRef: p.ref)));
      await settleDatabase(tester);

      expect(find.text('Состав и характеристики'), findsOneWidget);
      // Collapsed by default; details are revealed on tap.
      expect(find.text('Молоко, закваска'), findsNothing);
      await tester.tap(find.text('Состав и характеристики'));
      await tester.pumpAndSettle();

      expect(find.text('Состав'), findsOneWidget);
      expect(find.text('Молоко, закваска'), findsOneWidget);
      expect(find.text('Аллергены'), findsOneWidget);
      expect(find.text('молоко'), findsOneWidget);
      expect(find.text('Вес'), findsOneWidget);
      expect(find.text('500 г'), findsOneWidget);
      expect(find.text('Категория'), findsOneWidget);
      expect(find.text('Йогурты'), findsOneWidget);
      expect(find.text('Производитель'), findsOneWidget);
      expect(find.text('Молочная ферма'), findsOneWidget);
      expect(find.text('Место производства'), findsOneWidget);
      expect(find.text('Россия, Москва'), findsOneWidget);
      await unmountApp(tester);
    });

    testWidgets('quick add with a name: product is created and the card opens; OFF fills brand async', (
      WidgetTester tester,
    ) async {
      final TestHarness h = TestHarness();
      addTearDown(h.close);
      await h.onboard(withFamily: false);
      h.off.result = const OffProduct(name: 'Йогурт из OFF', brand: 'Бренд OFF');

      await tester.pumpWidget(
        wrapApp(
          h,
          const UnknownProductScreen(
            code: GtinProductCode(gtinYogurt, sourceFormat: BarcodeFormat.ean13),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Новый товар'), findsOneWidget);
      expect(find.text('Штрихкод: 04605825007430'), findsOneWidget);
      expect(find.text('Добавить товар'), findsOneWidget);
      expect(find.text('Добавить с фото…'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Йогурт клубничный');
      await tester.tap(find.text('Добавить товар'));
      await tester.pumpAndSettle();
      await settleDatabase(tester);

      // Product exists immediately with the user's name.
      final Product product = (await h.repo.productByRef(gtinYogurt))!;
      expect(product.name, 'Йогурт клубничный');
      expect(product.gtin, gtinYogurt);
      // OFF ran asynchronously and filled the brand without overwriting the name.
      expect(h.off.calls, 1);
      expect(h.off.lastGtin, gtinYogurt);
      final Product enriched = (await h.repo.productByRef(gtinYogurt))!;
      expect(enriched.brand, 'Бренд OFF');
      expect(enriched.name, 'Йогурт клубничный');
      // The card replaced the quick-add screen.
      expect(find.byType(ProductCardScreen), findsOneWidget);
      expect(find.text('Йогурт клубничный'), findsOneWidget);
      expect(find.text('Вашего вердикта пока нет'), findsOneWidget);

      await drainSnackBars(tester);
      await unmountApp(tester);
    });

    testWidgets('add with photo picks the photo immediately and opens the form with it attached', (
      WidgetTester tester,
    ) async {
      useTallViewport(tester);
      final TestHarness h = TestHarness();
      addTearDown(h.close);
      await h.onboard(withFamily: false);
      h.photos.nextPath = 'picked-photo.webp';

      await tester.pumpWidget(
        wrapApp(
          h,
          const UnknownProductScreen(
            code: GtinProductCode(gtinYogurt, sourceFormat: BarcodeFormat.ean13),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Йогурт с фото');

      await tester.tap(find.text('Добавить с фото…'));
      await tester.pumpAndSettle();
      expect(find.text('Откуда взять фото?'), findsOneWidget);
      await tester.tap(find.text('Сделать фото'));
      await tester.pumpAndSettle();

      // Photo was picked before the form opened; no second "Choose photo" tap.
      expect(h.photos.calls, 1);
      expect(h.photos.lastSource, PhotoSource.camera);
      expect(find.text('Заменить фото'), findsOneWidget);
      expect(find.text('Убрать фото'), findsOneWidget);
      expect(find.text('Выбрать фото'), findsNothing);
      expect(tester.widgetList<TextField>(find.byType(TextField)).first.controller!.text, 'Йогурт с фото');

      await tester.tap(find.text('Добавить товар'));
      await tester.pumpAndSettle();
      await settleDatabase(tester);

      final Product product = (await h.repo.productByRef(gtinYogurt))!;
      expect(product.name, 'Йогурт с фото');
      expect(product.gtin, gtinYogurt);
      expect(product.photoPath, 'picked-photo.webp');
      expect(find.byType(ProductCardScreen), findsOneWidget);
      await drainSnackBars(tester);
      await unmountApp(tester);
    });

    testWidgets('quick add without a name: fallback name first, then OFF name replaces it', (
      WidgetTester tester,
    ) async {
      final TestHarness h = TestHarness();
      addTearDown(h.close);
      await h.onboard(withFamily: false);
      h.off.result = const OffProduct(name: 'Йогурт из OFF', brand: 'Бренд OFF');

      await tester.pumpWidget(
        wrapApp(
          h,
          const UnknownProductScreen(
            code: GtinProductCode(gtinYogurt, sourceFormat: BarcodeFormat.ean13),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Добавить товар'));
      await tester.pumpAndSettle();
      await settleDatabase(tester);

      final Product product = (await h.repo.productByRef(gtinYogurt))!;
      expect(product.name, 'Йогурт из OFF');
      expect(product.brand, 'Бренд OFF');
      expect(find.text('Йогурт из OFF'), findsOneWidget);

      await drainSnackBars(tester);
      await unmountApp(tester);
    });

    testWidgets('weighted code offers binding to an existing product or creating a new one', (
      WidgetTester tester,
    ) async {
      final TestHarness h = TestHarness();
      addTearDown(h.close);
      await h.onboard(withFamily: false);
      final Product existing = await h.repo.createManualProduct(name: 'Бананы');

      await tester.pumpWidget(
        wrapApp(
          h,
          const UnknownProductScreen(
            code: WeightProductCode('2010003007911', sourceFormat: BarcodeFormat.ean13),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Весовой код'), findsOneWidget);
      expect(find.textContaining('Код 2010003007911 — весовой (префикс 2)'), findsOneWidget);
      expect(find.text('Создать новый товар'), findsOneWidget);
      expect(find.text('Привязать к существующему'), findsOneWidget);

      // Bind to the existing product through the picker sheet.
      await tester.tap(find.text('Привязать к существующему'));
      await tester.pumpAndSettle();
      expect(find.text('Найти товар по названию'), findsOneWidget);
      await tester.tap(find.text('Бананы').last);
      await tester.pumpAndSettle();
      await settleDatabase(tester);

      expect(await h.repo.lookupProductRef('2010003007911'), existing.ref);
      expect(find.byType(ProductCardScreen), findsOneWidget);
      expect(find.text('Бананы'), findsOneWidget);
      expect(find.textContaining('2010003007911 · весовой'), findsOneWidget);

      await drainSnackBars(tester);
      await unmountApp(tester);
    });
  });
}
