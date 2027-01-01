import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:tastememory/core/barcode/code_resolver.dart';
import 'package:tastememory/core/sync_core/invite.dart';

void main() {
  group('resolveBarcode — linear codes', () {
    test('EAN-13 becomes a normalized GTIN-14', () {
      final ResolvedCode code =
          resolveBarcode(rawValue: '5449000000996', format: BarcodeFormat.ean13);
      expect(code, isA<GtinProductCode>());
      expect((code as GtinProductCode).gtin14, '05449000000996');
      expect(code.sourceFormat, BarcodeFormat.ean13);
    });

    test('EAN-8 and UPC-A are left-padded to GTIN-14', () {
      expect(
        (resolveBarcode(rawValue: '96385074', format: BarcodeFormat.ean8)
                as GtinProductCode)
            .gtin14,
        '00000096385074',
      );
      expect(
        (resolveBarcode(rawValue: '036000291452', format: BarcodeFormat.upcA)
                as GtinProductCode)
            .gtin14,
        '00036000291452',
      );
    });

    test('UPC-E is expanded to UPC-A and normalized (all four branches)', () {
      // Branch d6 in 0..2 → 01234505 → 012000003455
      expect(expandUpcEToUpcA('01234505'), '012000003455');
      // Branch d6 == 3 → 01234531 → 012300000451
      expect(expandUpcEToUpcA('01234531'), '012300000451');
      // Branch d6 == 4 → 01234543 → 012340000053
      expect(expandUpcEToUpcA('01234543'), '012340000053');
      // Branch d6 in 5..9 → classic 01234565 → 012345000065
      expect(expandUpcEToUpcA('01234565'), '012345000065');
      for (final String upcE in <String>['01234505', '01234531', '01234543', '01234565']) {
        final String upcA = expandUpcEToUpcA(upcE)!;
        expect(upcA, hasLength(12));
        expect(
          resolveBarcode(rawValue: upcA, format: BarcodeFormat.upcA),
          isA<GtinProductCode>(),
          reason: 'expanded $upcE → $upcA must pass the GS1 check digit',
        );
      }

      final ResolvedCode code =
          resolveBarcode(rawValue: '01234565', format: BarcodeFormat.upcE);
      expect(code, isA<GtinProductCode>());
      expect((code as GtinProductCode).gtin14, '00012345000065');
      expect(code.sourceFormat, BarcodeFormat.upcE);
    });

    test('UPC-E with another number system or bad length is rejected', () {
      expect(expandUpcEToUpcA('21234569'), isNull);
      expect(expandUpcEToUpcA('1234569'), isNull);
      final ResolvedCode code =
          resolveBarcode(rawValue: '21234569', format: BarcodeFormat.upcE);
      expect(code, isA<UnknownCode>());
      expect((code as UnknownCode).reason, UnknownReason.notDigits);
    });

    test('a broken check digit is reported as such, not silently accepted', () {
      final ResolvedCode code =
          resolveBarcode(rawValue: '5449000000995', format: BarcodeFormat.ean13);
      expect(code, isA<UnknownCode>());
      expect((code as UnknownCode).reason, UnknownReason.badCheckDigit);
    });

    test('non-digit EAN is rejected', () {
      final ResolvedCode code =
          resolveBarcode(rawValue: '54490000009O6', format: BarcodeFormat.ean13);
      expect(code, isA<UnknownCode>());
      expect((code as UnknownCode).reason, UnknownReason.notDigits);
    });
  });

  group('resolveBarcode — weighted codes (prefix 2)', () {
    test('EAN-13 starting with 2 is a weight code, not a GTIN', () {
      final ResolvedCode code = resolveBarcode(
        rawValue: '2010003007911',
        format: BarcodeFormat.ean13,
      );
      expect(code, isA<WeightProductCode>());
      expect((code as WeightProductCode).code, '2010003007911');
      expect(code.lookupKey, '2010003007911');
    });

    test('another weight code from the Phase 0 basket', () {
      expect(
        resolveBarcode(rawValue: '2010001896913', format: BarcodeFormat.ean13),
        isA<WeightProductCode>(),
      );
    });

    test('weight code with a broken check digit is still rejected', () {
      expect(
        resolveBarcode(rawValue: '2010003007912', format: BarcodeFormat.ean13),
        isA<UnknownCode>(),
      );
    });

    test('GS1 GTIN-14 with indicator 2 is a weight code too', () {
      final ResolvedCode code = resolveBarcode(
        rawValue: '25449000000990',
        format: null,
      );
      expect(code, isA<WeightProductCode>());
      expect((code as WeightProductCode).code, '25449000000990');
    });
  });

  group('resolveBarcode — DataMatrix "Честный ЗНАК"', () {
    test('maps any serial to the same GTIN product code', () {
      final ResolvedCode a = resolveBarcode(
        rawValue: '0104605825007430215AAAA\u001D91EE12',
        format: BarcodeFormat.dataMatrix,
      );
      final ResolvedCode b = resolveBarcode(
        rawValue: '0104605825007430215ZZZZ\u001D91FF34',
        format: BarcodeFormat.dataMatrix,
      );
      expect(a, isA<GtinProductCode>());
      expect((a as GtinProductCode).gtin14, '04605825007430');
      expect((b as GtinProductCode).gtin14, '04605825007430');
      expect(a.sourceFormat, BarcodeFormat.dataMatrix);
    });

    test('plain GTIN digits inside a DataMatrix are accepted', () {
      final ResolvedCode code = resolveBarcode(
        rawValue: '04605825007430',
        format: BarcodeFormat.dataMatrix,
      );
      expect((code as GtinProductCode).gtin14, '04605825007430');
    });

    test('DataMatrix without AI 01 is not a product code', () {
      final ResolvedCode code = resolveBarcode(
        rawValue: '10LOT42\u001D21SERIAL',
        format: BarcodeFormat.dataMatrix,
      );
      expect(code, isA<UnknownCode>());
      expect((code as UnknownCode).reason, UnknownReason.unsupportedPayload);
      expect(code.rawValue, '10LOT42\u001D21SERIAL');
    });
  });

  group('resolveBarcode — QR', () {
    test('group invite QR resolves to InviteQrCode, never to a product', () {
      const Invite invite = Invite(
        groupId: 'g-123',
        groupName: 'Наша семья',
        key: 'k-secret',
      );
      final String payload = invite.toWebUri().toString();
      expect(payload, startsWith('https://kirillhod.github.io/TasteMemory/#'));
      expect(payload, isNot(contains('?v=1')));
      expect(payload, contains('key=k-secret'));

      final ResolvedCode code =
          resolveBarcode(rawValue: payload, format: BarcodeFormat.qrCode);
      expect(code, isA<InviteQrCode>());
      final Invite parsed = (code as InviteQrCode).invite;
      expect(parsed.groupId, 'g-123');
      expect(parsed.groupName, 'Наша семья');
      expect(parsed.key, 'k-secret');
    });

    test('legacy custom-scheme invite QR still resolves (backward compatible)', () {
      const Invite invite = Invite(
        groupId: 'g-123',
        groupName: 'Наша семья',
        key: 'k-secret',
      );
      final String payload = invite.toUri().toString();
      expect(payload, startsWith('tastememory://invite?'));
      final ResolvedCode code =
          resolveBarcode(rawValue: payload, format: BarcodeFormat.qrCode);
      expect(code, isA<InviteQrCode>());
      expect((code as InviteQrCode).invite.key, 'k-secret');
    });

    test('URL QR from a package (team-clean.ru) is not a product code', () {
      final ResolvedCode code = resolveBarcode(
        rawValue: 'https://team-clean.ru/products/vernel',
        format: BarcodeFormat.qrCode,
      );
      expect(code, isA<UnknownCode>());
      expect((code as UnknownCode).reason, UnknownReason.unsupportedPayload);
    });

    test('GS1 element string in a QR resolves to the GTIN (serial dropped)', () {
      final ResolvedCode code = resolveBarcode(
        rawValue: '0104605825007430215AAAA\u001D91EE12',
        format: BarcodeFormat.qrCode,
      );
      expect(code, isA<GtinProductCode>());
      expect((code as GtinProductCode).gtin14, '04605825007430');
      expect(code.sourceFormat, BarcodeFormat.qrCode);
    });

    test('GS1 Digital Link QR resolves to the same product key as EAN-13', () {
      final ResolvedCode link = resolveBarcode(
        rawValue: 'https://id.gs1.org/01/05449000000996/10/BATCH',
        format: BarcodeFormat.qrCode,
      );
      final ResolvedCode ean = resolveBarcode(
        rawValue: '5449000000996',
        format: BarcodeFormat.ean13,
      );
      expect(link, isA<GtinProductCode>());
      expect((link as GtinProductCode).gtin14, '05449000000996');
      expect(link.gtin14, (ean as GtinProductCode).gtin14);
    });

    test('GS1 Digital Link in a query string resolves to the product', () {
      final ResolvedCode code = resolveBarcode(
        rawValue: 'https://shop.example/p?01=04605825007430&10=ABC',
        format: BarcodeFormat.qrCode,
      );
      expect((code as GtinProductCode).gtin14, '04605825007430');
    });

    test('numeric QR with a valid GTIN resolves to the product', () {
      final ResolvedCode code = resolveBarcode(
        rawValue: '5449000000996',
        format: BarcodeFormat.qrCode,
      );
      expect((code as GtinProductCode).gtin14, '05449000000996');
    });

    test('invite parser rejects other schemes and incomplete links', () {
      expect(Invite.tryParse('https://tastememory.example/invite?group_id=g&key=k'), isNull);
      expect(Invite.tryParse('https://kirillhod.github.io/Other/#group_id=g&key=k'), isNull);
      expect(Invite.tryParse('https://kirillhod.github.io/TasteMemory/#group_id=g'), isNull);
      expect(Invite.tryParse('http://kirillhod.github.io/TasteMemory/#group_id=g&key=k'), isNull);
      // A subpath under the landing page is accepted like the native App Links
      // guard does (payload still lives in the fragment).
      expect(
        Invite.tryParse(
          'https://kirillhod.github.io/TasteMemory/join/#v=1&group_id=g&key=k',
        )?.groupId,
        'g',
      );
      expect(Invite.tryParse('tastememory://invite?group_id=g'), isNull);
      expect(Invite.tryParse('tastememory://invite?key=k'), isNull);
      expect(Invite.tryParse('tastememory://other?group_id=g&key=k'), isNull);
      expect(Invite.tryParse('just text'), isNull);
    });

    test('HTTPS invite link round-trips and parses from a shared message', () {
      const Invite invite = Invite(
        groupId: 'g-123',
        groupName: 'Наша семья',
        key: '0123456789abcdef0123456789abcdef',
      );
      final String link = invite.toWebUri().toString();
      final Invite? parsed = Invite.tryParse(link);
      expect(parsed, isNotNull);
      expect(parsed!.groupId, invite.groupId);
      expect(parsed.groupName, invite.groupName);
      expect(parsed.key, invite.key);
      expect(parsed.version, invite.version);

      final Invite? fromMessage = Invite.tryParseText(
        'Приглашаю в группу «Наша семья» в TasteMemory.\n\n$link',
      );
      expect(fromMessage?.groupId, invite.groupId);
      expect(fromMessage?.key, invite.key);
      expect(Invite.tryParseText('$link.'), isNotNull);
      expect(Invite.tryParseText('($link)'), isNotNull);

      final Invite? legacy = Invite.tryParse(invite.toUri().toString());
      expect(legacy?.groupId, invite.groupId);
      expect(legacy?.key, invite.key);
    });

    test('invite file JSON parses back to the same invite', () {
      const Invite invite = Invite(
        groupId: 'g-123',
        groupName: 'Наша семья',
        key: '0123456789abcdef0123456789abcdef',
      );
      final String json = jsonEncode(invite.toJson());
      final Invite? parsed = Invite.tryParse(json);
      expect(parsed, isNotNull);
      expect(parsed!.groupId, invite.groupId);
      expect(parsed.groupName, invite.groupName);
      expect(parsed.key, invite.key);
      expect(Invite.tryParse('{"format":"tastememory.export"}'), isNull);
      expect(Invite.tryParse('{"group_id":"g"}'), isNull);
      expect(Invite.tryParse('{broken'), isNull);
    });

    test('invite without a name keeps the name empty for the UI fallback', () {
      final Invite? legacy = Invite.tryParse(
        'tastememory://invite?group_id=g&key=k',
      );
      expect(legacy, isNotNull);
      expect(legacy!.groupName, '');
      final Invite? json = Invite.tryParse('{"group_id":"g","key":"k"}');
      expect(json, isNotNull);
      expect(json!.groupName, '');
    });
  });

  group('resolveBarcode — manual entry', () {
    test('a validated GTIN-14 becomes a product code', () {
      final ResolvedCode code =
          resolveBarcode(rawValue: '05449000000996', format: null);
      expect((code as GtinProductCode).gtin14, '05449000000996');
      expect(code.sourceFormat, isNull);
    });

    test('invalid manual input is rejected', () {
      final ResolvedCode code = resolveBarcode(rawValue: '123', format: null);
      expect(code, isA<UnknownCode>());
      expect((code as UnknownCode).reason, UnknownReason.notDigits);
      expect(
        (resolveBarcode(rawValue: '05449000000995', format: null)
                as UnknownCode)
            .reason,
        UnknownReason.badCheckDigit,
      );
    });
  });
}
