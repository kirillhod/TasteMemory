import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tastememory/core/data/setting_keys.dart';
import 'package:tastememory/core/data/tastememory_repository.dart';
import 'package:tastememory/core/models/models.dart';
import 'package:tastememory/core/providers.dart';

import '../support/test_harness.dart';

class _ControlledRepo extends TasteMemoryRepository {
  _ControlledRepo(super.db, {super.clock});

  final List<Completer<void>> _gates = <Completer<void>>[];
  bool failNext = false;

  Completer<void> blockNext() {
    final Completer<void> gate = Completer<void>();
    _gates.add(gate);
    return gate;
  }

  @override
  Future<void> setActiveSpace(Space space) async {
    if (failNext) {
      failNext = false;
      throw StateError('write failed');
    }
    if (_gates.isNotEmpty) {
      await _gates.removeAt(0).future;
    }
    await super.setActiveSpace(space);
  }
}

Future<ProviderContainer> _pumpContainer(
  WidgetTester tester,
  _ControlledRepo repo,
) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: <Override>[repositoryProvider.overrideWithValue(repo)],
      child: const SizedBox.shrink(),
    ),
  );
  await settleDatabase(tester);
  final ProviderContainer container = ProviderScope.containerOf(
    tester.element(find.byType(SizedBox)),
  );
  final ProviderSubscription<Space?> sub = container.listen(
    spaceSelectionProvider,
    (Space? _, Space? _) {},
  );
  addTearDown(sub.close);
  await settleDatabase(tester);
  return container;
}

void main() {
  setUpTestHarness();

  testWidgets('space selection survives a settings write before persisting', (
    WidgetTester tester,
  ) async {
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard();
    final _ControlledRepo repo = _ControlledRepo(
      h.db,
      clock: () => h.clock(),
    );
    final ProviderContainer container = await _pumpContainer(tester, repo);
    expect(container.read(spaceSelectionProvider), isNull);

    final Completer<void> gate = repo.blockNext();
    final Future<void> selecting = container
        .read(spaceSelectionProvider.notifier)
        .select(Space.group);
    expect(container.read(spaceSelectionProvider), Space.group);

    // Another settings write emits the old active_space before ours commits.
    await h.repo.setSetting(SettingKeys.appLanguage, 'ru');
    await settleDatabase(tester);
    expect(container.read(spaceSelectionProvider), Space.group);

    gate.complete();
    await selecting;
    await settleDatabase(tester);
    expect(container.read(spaceSelectionProvider), Space.group);
    expect(await h.repo.getSetting(SettingKeys.activeSpace), Space.group.name);
    await unmountApp(tester);
  });

  testWidgets('failed space write restores the persisted selection', (
    WidgetTester tester,
  ) async {
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard();
    final _ControlledRepo repo = _ControlledRepo(
      h.db,
      clock: () => h.clock(),
    );
    final ProviderContainer container = await _pumpContainer(tester, repo);
    expect(container.read(activeSpaceProvider), Space.personal);

    repo.failNext = true;
    await container.read(spaceSelectionProvider.notifier).select(Space.group);
    expect(container.read(spaceSelectionProvider), isNull);
    expect(container.read(activeSpaceProvider), Space.personal);
    await unmountApp(tester);
  });
}
