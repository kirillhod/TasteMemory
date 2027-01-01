import 'package:flutter_test/flutter_test.dart';
import 'package:tastememory/core/models/models.dart';
import 'package:tastememory/core/sync_core/invite.dart';

import '../support/test_harness.dart';

void main() {
  setUpTestHarness();

  test('member profile changes propagate to peers and are not reverted by stale bundles', () async {
    final TestHarness alice = TestHarness();
    addTearDown(alice.close);
    await alice.onboard(name: 'Alice', withFamily: true);
    final GroupManifest group = await alice.repo.createGroup(name: 'Family');

    final TestHarness bob = TestHarness();
    addTearDown(bob.close);
    await bob.onboard(name: 'Bob');
    await bob.repo.joinGroup(Invite.fromManifest(group));
    final String bobId = (await bob.repo.myProfile())!.id;
    await alice.repo.importBundle(await bob.repo.buildAuthorExportBundle());
    expect((await alice.repo.readManifest())!.memberById(bobId)!.name, 'Bob');

    final ExportBundle staleAlice = await alice.repo.buildAuthorExportBundle();

    await bob.repo.updateProfile(name: 'Bobby', emoji: 'b');
    // A stale bundle from Alice must not undo Bob's newer local profile.
    await bob.repo.importBundle(staleAlice);
    final GroupMember atBob = (await bob.repo.readManifest())!.memberById(bobId)!;
    expect(atBob.name, 'Bobby');
    expect(atBob.emoji, 'b');

    // And the new name reaches Alice on the next sync.
    await alice.repo.importBundle(await bob.repo.buildAuthorExportBundle());
    final GroupMember atAlice = (await alice.repo.readManifest())!.memberById(bobId)!;
    expect(atAlice.name, 'Bobby');
    expect(atAlice.emoji, 'b');
  });
}
