import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:shelf/shelf.dart' show Request, Response;
import 'package:tastememory/core/data/tastememory_repository.dart';
import 'package:tastememory/core/db/app_database.dart';
import 'package:tastememory/core/models/models.dart';
import 'package:tastememory/core/sync_core/invite.dart';
import 'package:tastememory/core/sync_core/lan_sync.dart';

const String pngBase64 =
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=';
final Uint8List pngBytes = base64Decode(pngBase64);

class _Peer {
  _Peer(this.docsDir) {
    db = AppDatabase.memory();
    repo = TasteMemoryRepository(
      db,
      clock: () => now,
      docsDirectory: () async => docsDir,
    );
  }

  final Directory docsDir;
  late final AppDatabase db;
  late final TasteMemoryRepository repo;
  DateTime now = DateTime.utc(2026, 12, 24, 12);

  Future<void> start(String name, {bool withFamily = false}) =>
      repo.completeOnboarding(name: name, emoji: '🙂', withFamily: withFamily);

  Future<void> close() => db.close();
}

Directory tempDocs(String prefix) {
  final Directory dir = Directory.systemTemp.createTempSync(prefix);
  addTearDown(() {
    try {
      dir.deleteSync(recursive: true);
    } on Object {
      // best-effort cleanup
    }
  });
  return dir;
}

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  test('background LAN nodes advertise a distinct mDNS instance name', () {
    expect(
      lanNodeInstanceName('0123456789abcdef'),
      'TasteMemory-01234567',
    );
    expect(
      lanNodeInstanceName('0123456789abcdef', suffix: '-bg'),
      'TasteMemory-01234567-bg',
    );
  });

  test('joinGroup creates a new group with me as editor, supports multiple groups, and rejoin clears leftAt',
      () async {
    final _Peer alice = _Peer(tempDocs('tm_join_alice_'));
    addTearDown(alice.close);
    await alice.start('Алиса', withFamily: true);
    final GroupManifest created = await alice.repo.createGroup(name: 'Семья');
    final Invite invite = Invite.fromManifest(created);

    final _Peer bob = _Peer(tempDocs('tm_join_bob_'));
    addTearDown(bob.close);
    await bob.start('Боб');
    final GroupManifest joined = await bob.repo.joinGroup(invite);
    expect(joined.groupId, created.groupId);
    expect(joined.key, created.key);
    expect(joined.name, 'Семья');
    expect(joined.memberById((await bob.repo.myProfile())!.id)!.role, MemberRole.editor);
    expect(joined.members, hasLength(1));

    // Rejoin after leaving clears the "left" badge.
    final String bobId = (await bob.repo.myProfile())!.id;
    await bob.repo.setSetting(
      'group_manifests',
      jsonEncode(<String, Object>{
        joined.groupId: joined
            .copyWith(
              members: <GroupMember>[
                joined.memberById(bobId)!.copyWith(leftAt: DateTime.utc(2026, 12, 24, 13)),
              ],
            )
            .toJson(),
      }),
    );
    final GroupManifest rejoined = await bob.repo.joinGroup(invite);
    expect(rejoined.memberById(bobId)!.leftAt, isNull);

    // A second, different group is added; both groups stay available and the
    // joined group becomes active.
    final Invite other = Invite(groupId: 'other', groupName: 'Друзья', key: 'abcd');
    final GroupManifest second = await bob.repo.joinGroup(other);
    expect(second.groupId, 'other');
    expect(second.name, 'Друзья');
    expect((await bob.repo.readManifests()).map((GroupManifest m) => m.groupId), containsAll(<String>['other', created.groupId]));
    expect((await bob.repo.readManifest())!.groupId, 'other');
  });

  test('LAN server rejects oversized bundle and photo bodies with 413', () async {
    final _Peer alice = _Peer(tempDocs('tm_lan_limits_'));
    addTearDown(alice.close);
    await alice.start('Alice', withFamily: true);
    final GroupManifest group = await alice.repo.createGroup(name: 'Group');
    final LanSyncServer server = LanSyncServer(
      alice.repo,
      maxBundleBytes: 64,
      maxPhotoBytes: 64,
    );

    Future<int> post(String path, List<int> body) async {
      final Response response = await server.handle(
        Request(
          'POST',
          Uri.parse('http://127.0.0.1$path'),
          headers: <String, String>{kLanKeyHeader: group.key},
          body: Stream<List<int>>.value(body),
        ),
      );
      return response.statusCode;
    }

    expect(await post('/bundle', List<int>.filled(100, 65)), 413);
    expect(
      await post(
        '/photos/aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa',
        List<int>.filled(100, 1),
      ),
      413,
    );
  });

  test('connection refused is reported as LanSyncUnreachableException', () async {
    final _Peer alice = _Peer(tempDocs('tm_lan_unreachable_'));
    addTearDown(alice.close);
    await alice.start('Алиса', withFamily: true);
    await alice.repo.createGroup(name: 'Семья');
    const LanPeer stalePeer = LanPeer(
      authorId: 'gone',
      authorName: 'Гость',
      host: '127.0.0.1',
      port: 1,
    );
    await expectLater(
      exchangeWithPeer(repo: alice.repo, peer: stalePeer),
      throwsA(isA<LanSyncUnreachableException>()),
    );
  });

  test('editor-created unrated group product travels to the owner via author bundle', () async {
    final _Peer alice = _Peer(tempDocs('tm_lan_unrated_alice_'));
    final _Peer bob = _Peer(tempDocs('tm_lan_unrated_bob_'));
    addTearDown(alice.close);
    addTearDown(bob.close);

    await alice.start('Алиса', withFamily: true);
    final GroupManifest group = await alice.repo.createGroup(name: 'Семья');
    await bob.start('Боб');
    await bob.repo.joinGroup(Invite.fromManifest(group));
    await bob.repo.setActiveSpace(Space.group);
    final Product bread = await bob.repo.createManualProduct(name: 'Хлеб без оценки');

    final ExportBundle bobBundle = await bob.repo.buildAuthorExportBundle();
    expect(bobBundle.verdicts, isEmpty);
    expect(bobBundle.products.any((Product p) => p.ref == bread.ref), isTrue);

    await alice.repo.importBundle(bobBundle);
    expect(await alice.repo.productByRef(bread.ref), isNotNull);
    final Map<String, Set<({Space space, String groupId})>> origins =
        await alice.repo.watchProductOrigins().first;
    expect(
      origins[bread.ref],
      contains((space: Space.group, groupId: group.groupId)),
    );

    // Personal bundle also keeps unrated personal products (no verdict yet).
    await alice.repo.setActiveSpace(Space.personal);
    final Product note = await alice.repo.createManualProduct(name: 'Заметка');
    final ExportBundle personal = await alice.repo.buildPersonalBackupBundle();
    expect(personal.products.any((Product p) => p.ref == note.ref), isTrue);
  });

  test('LAN exchange merges author bundles both ways, transfers photos, keeps personal private and is idempotent',
      () async {
    final Directory aliceDocs = tempDocs('tm_lan_alice_');
    final Directory bobDocs = tempDocs('tm_lan_bob_');
    final _Peer alice = _Peer(aliceDocs);
    final _Peer bob = _Peer(bobDocs);
    addTearDown(alice.close);
    addTearDown(bob.close);

    await alice.start('Алиса', withFamily: true);
    final GroupManifest group = await alice.repo.createGroup(name: 'Семья');
    final File photoFile = File('${aliceDocs.path}/source.png')..writeAsBytesSync(pngBytes);
    final Product shared = await alice.repo.createManualProduct(
      name: 'Йогурт',
      photoPath: photoFile.path,
    );
    await alice.repo.bindCode(
      code: '2010003007911',
      productRef: shared.ref,
      kind: CodeKind.weight,
    );
    await alice.repo.putVerdict(
      productRef: shared.ref,
      space: Space.group,
      value: VerdictValue.buy,
      stars: 5,
    );
    await alice.repo.setActiveSpace(Space.personal);
    final Product privateProduct = await alice.repo.createManualProduct(name: 'Personal');
    await alice.repo.putVerdict(
      productRef: privateProduct.ref,
      space: Space.personal,
      value: VerdictValue.never,
    );
    await alice.repo.setActiveSpace(Space.group);

    await bob.start('Боб');
    await bob.repo.joinGroup(Invite.fromManifest(group));
    final Product bobProduct = await bob.repo.createManualProduct(name: 'Хлеб');
    await bob.repo.putVerdict(
      productRef: bobProduct.ref,
      space: Space.group,
      value: VerdictValue.neutral,
    );

    final ExportBundle aliceBefore = await alice.repo.buildAuthorExportBundle();
    expect(aliceBefore.products.single.photoHash, shared.photoHash);
    expect(await alice.repo.storedPhotoBytes(shared.photoHash!), pngBytes);

    final LanSyncServer aliceServer = LanSyncServer(alice.repo);
    addTearDown(aliceServer.stop);
    await aliceServer.start(address: InternetAddress.loopbackIPv4);
    final LanPeer alicePeer = LanPeer(
      authorId: (await alice.repo.myProfile())!.id,
      authorName: 'Алиса',
      host: InternetAddress.loopbackIPv4.address,
      port: aliceServer.port!,
    );

    final LanSyncResult result = await exchangeWithPeer(repo: bob.repo, peer: alicePeer);
    expect(result.photosReceived, 1);
    expect(result.verdictsAdded, 1);
    expect(result.hasChanges, isTrue);

    final String aliceId = (await alice.repo.myProfile())!.id;
    final String bobId = (await bob.repo.myProfile())!.id;

    // Bob got Alice's group verdict and photo; Alice got Bob's verdict and membership.
    final Product bobShared = (await bob.repo.productByRef(shared.ref))!;
    expect(bobShared.photoHash, shared.photoHash);
    expect(bobShared.photoPath, startsWith(bobDocs.path));
    expect(File(bobShared.photoPath!).readAsBytesSync(), pngBytes);
    final List<Verdict> bobVerdicts = await bob.repo.watchVerdicts().first;
    expect(
      bobVerdicts.any(
        (Verdict v) => v.authorId == aliceId && v.productRef == shared.ref && v.space == Space.group,
      ),
      isTrue,
    );
    final List<Verdict> aliceVerdicts = await alice.repo.watchVerdicts().first;
    expect(
      aliceVerdicts.any(
        (Verdict v) => v.authorId == bobId && v.productRef == bobProduct.ref && v.space == Space.group,
      ),
      isTrue,
    );

    // Freshness becomes real: peer data arrival updates per-group freshness.
    final Map<String, Map<String, DateTime>> bobFreshness =
        await bob.repo.watchGroupFreshness().first;
    expect(bobFreshness[group.groupId]?[aliceId], isNotNull);
    final Map<String, Map<String, DateTime>> aliceFreshness =
        await alice.repo.watchGroupFreshness().first;
    expect(aliceFreshness[group.groupId]?[bobId], isNotNull);

    // Manifest merge: creator stays owner, joiner is editor on both devices.
    final GroupManifest aliceManifest = (await alice.repo.readManifest())!;
    final GroupManifest bobManifest = (await bob.repo.readManifest())!;
    expect(aliceManifest.memberById(aliceId)!.role, MemberRole.owner);
    expect(aliceManifest.memberById(bobId)!.role, MemberRole.editor);
    expect(bobManifest.memberById(aliceId)!.role, MemberRole.owner);
    expect(bobManifest.memberById(bobId)!.role, MemberRole.editor);

    // Invariant 2: personal rows never travel.
    expect(await bob.repo.productByRef(privateProduct.ref), isNull);

    // Invariant 1: author bundle contains only own group verdicts.
    final ExportBundle aliceBundle = await alice.repo.buildAuthorExportBundle();
    expect(aliceBundle.verdicts.every((Verdict v) => v.authorId == aliceId), isTrue);
    expect(aliceBundle.verdicts.every((Verdict v) => v.space == Space.group), isTrue);
    expect(aliceBundle.verdicts, hasLength(1));
    final ExportBundle bobBundle = await bob.repo.buildAuthorExportBundle();
    expect(bobBundle.verdicts.every((Verdict v) => v.authorId == bobId), isTrue);

    // Second exchange is idempotent: already stored photos are not fetched and
    // do not count as changes.
    final LanSyncResult again = await exchangeWithPeer(repo: bob.repo, peer: alicePeer);
    expect(again.verdictsAdded, 0);
    expect(again.verdictsUpdated, 0);
    expect(again.productsAdded, 0);
    expect(again.productsUpdated, 0);
    expect(again.photosReceived, 0);
    expect(again.authorsAdded, 0);
    expect(again.aliasesChanged, 0);
    expect(again.groupMerged, isFalse);
    expect(again.hasChanges, isFalse);

    // Re-syncing must not leave either phone with a foreign/stale photo path.
    final Product bobAgain = (await bob.repo.productByRef(shared.ref))!;
    expect(bobAgain.photoHash, shared.photoHash);
    expect(bobAgain.photoPath, startsWith(bobDocs.path));
    expect(File(bobAgain.photoPath!).readAsBytesSync(), pngBytes);
    final Product aliceAgain = (await alice.repo.productByRef(shared.ref))!;
    expect(aliceAgain.photoHash, shared.photoHash);
    expect(aliceAgain.photoPath, startsWith(aliceDocs.path));
    expect(File(aliceAgain.photoPath!).readAsBytesSync(), pngBytes);
  });
}
