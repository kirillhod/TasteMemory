import 'package:flutter_test/flutter_test.dart';
import 'package:tastememory/core/data/tastememory_repository.dart';
import 'package:tastememory/core/models/models.dart';
import 'package:tastememory/core/sync_core/invite.dart';

import '../support/test_harness.dart';

const String _gtinA = '04605825007430';

void main() {
  setUpTestHarness();

  test('preview resolves the same non-active group as import', () async {
    final TestHarness source = TestHarness();
    addTearDown(source.close);
    await source.onboard(name: 'Source', withFamily: true);
    final GroupManifest groupB = await source.repo.createGroup(name: 'Group B');
    final Product p = await source.repo.quickAddProduct(gtin14: _gtinA, name: 'Milk');
    await source.repo.putVerdict(productRef: p.ref, space: Space.group, value: VerdictValue.buy);
    final ExportBundle bundleB = await source.repo.buildGroupExportBundle();

    final TestHarness target = TestHarness();
    addTearDown(target.close);
    await target.onboard(name: 'Target', withFamily: true);
    await target.repo.joinGroup(Invite.fromManifest(groupB));
    final GroupManifest groupA = await target.repo.createGroup(name: 'Group A');
    await target.repo.setActiveGroup(groupA.groupId);
    await target.repo.setActiveSpace(Space.group);
    await target.repo.importBundle(bundleB);

    final ImportPreview preview = await target.repo.previewImportBundle(bundleB);
    expect(preview.createsGroup, isFalse);
    expect(preview.mergesForeignGroup, isFalse);
    expect(preview.newProducts, 0);
    expect(preview.newVerdicts, 0);
    expect(preview.updatedVerdicts, 0);
    expect(preview.unchangedVerdicts, 1);
  });

  test('preview of a personal backup with another owner remaps the current author', () async {
    final DateTime t0 = DateTime.utc(2026, 12, 24, 12);
    final TestHarness oldPhone = TestHarness();
    addTearDown(oldPhone.close);
    oldPhone.setClock(t0);
    await oldPhone.onboard(name: 'Old', withFamily: false);
    final Product oldProduct = await oldPhone.repo.quickAddProduct(gtin14: _gtinA, name: 'Milk');
    await oldPhone.repo.putVerdict(
      productRef: oldProduct.ref,
      space: Space.personal,
      value: VerdictValue.buy,
      stars: 4,
      note: 'good',
    );
    final ExportBundle backup = await oldPhone.repo.buildPersonalBackupBundle();

    final TestHarness newPhone = TestHarness();
    addTearDown(newPhone.close);
    newPhone.setClock(t0);
    await newPhone.onboard(name: 'New', withFamily: false);
    final Product newProduct = await newPhone.repo.quickAddProduct(gtin14: _gtinA, name: 'Milk');
    await newPhone.repo.putVerdict(
      productRef: newProduct.ref,
      space: Space.personal,
      value: VerdictValue.buy,
      stars: 4,
      note: 'good',
    );

    final ImportPreview preview = await newPhone.repo.previewImportBundle(backup);
    expect(preview.newVerdicts, 0);
    expect(preview.unchangedVerdicts, 1);
    expect(preview.newAuthors, 0);
  });

  test('group freshness only refreshes authors whose data arrived in the bundle', () async {
    final DateTime t0 = DateTime.utc(2026, 12, 24, 12);
    final TestHarness alice = TestHarness();
    addTearDown(alice.close);
    alice.setClock(t0);
    await alice.onboard(name: 'Alice', withFamily: true);
    final GroupManifest group = await alice.repo.createGroup(name: 'Family');
    final Product p = await alice.repo.quickAddProduct(gtin14: _gtinA, name: 'Milk');

    final TestHarness bob = TestHarness();
    addTearDown(bob.close);
    await bob.onboard(name: 'Bob');
    await bob.repo.joinGroup(Invite.fromManifest(group));
    final String bobId = (await bob.repo.myProfile())!.id;
    await alice.repo.importBundle(await bob.repo.buildAuthorExportBundle());

    final TestHarness carol = TestHarness();
    addTearDown(carol.close);
    await carol.onboard(name: 'Carol');
    await carol.repo.joinGroup(Invite.fromManifest(group));
    final String carolId = (await carol.repo.myProfile())!.id;
    await carol.repo.importBundle(await alice.repo.buildGroupExportBundle());
    await carol.repo.putVerdict(productRef: p.ref, space: Space.group, value: VerdictValue.buy);
    await alice.repo.importBundle(await carol.repo.buildAuthorExportBundle());

    final DateTime t1 = t0.add(const Duration(hours: 1));
    alice.setClock(t1);
    final Map<String, Map<String, DateTime>> before = await alice.repo.watchGroupFreshness().first;
    expect(before[group.groupId]?[carolId], isNotNull);
    expect(before[group.groupId]?[bobId], isNull);

    // Bob syncs later with his own verdict; Carol's manifest entry rides along
    // in the manifest but she sent no data.
    await bob.repo.importBundle(await alice.repo.buildGroupExportBundle());
    await bob.repo.putVerdict(productRef: p.ref, space: Space.group, value: VerdictValue.never);
    final DateTime t2 = t0.add(const Duration(hours: 3));
    alice.setClock(t2);
    await alice.repo.importBundle(await bob.repo.buildAuthorExportBundle());

    final Map<String, Map<String, DateTime>> after = await alice.repo.watchGroupFreshness().first;
    expect(after[group.groupId]?[bobId], t2);
    expect(after[group.groupId]?[carolId], before[group.groupId]?[carolId]);
  });
}
