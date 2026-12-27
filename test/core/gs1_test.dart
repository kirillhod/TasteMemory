import 'package:flutter_test/flutter_test.dart';
import 'package:tastememory/core/gs1/gs1.dart';

void main() {
  group('parseGs1Gtin — real "Честный ЗНАК" payloads from the Phase 0 basket', () {
    test('extracts AI 01 from DataMatrix of a dairy pack (item 7)', () {
      const String raw =
          '0104605825007430215B,*Mecf2Hq.S\u001D91EE12\u001D92Ey/kYZFrpFzhMf49rS6LCx1cC0xV0Y2fRMrjy94DXNM=';
      expect(parseGs1Gtin(raw), '04605825007430');
    });

    test('extracts AI 01 and drops the serial (item 8)', () {
      const String raw = '0104607003121549215%*HTk.%r?8bm\u001D93S1bJ';
      expect(parseGs1Gtin(raw), '04607003121549');
    });

    test('extracts AI 01 from item 13 and item 15', () {
      expect(
        parseGs1Gtin('0104680019560953215kXU1*(_n&.J,\u001D93MWYG'),
        '04680019560953',
      );
      expect(
        parseGs1Gtin('0104610003252786215:e?O-\u001D937K6r'),
        '04610003252786',
      );
    });

    test('two packs with different serials give the same GTIN (test case 5)', () {
      const String packA = '0104605825007430215AAAA\u001D91EE12';
      const String packB = '0104605825007430215ZZZZ\u001D91FF34';
      expect(parseGs1Gtin(packA), parseGs1Gtin(packB));
      expect(parseGs1Gtin(packA), '04605825007430');
    });

    test('DataMatrix GTINs match the EAN-13 of the same goods from the basket', () {
      // Item 6: EAN-13 4605825007430 → GTIN-14 04605825007430.
      // Item 9: EAN-13 4607003121549 → GTIN-14 04607003121549.
      // Item 12: EAN-13 4680019560953 → GTIN-14 04680019560953.
      expect('4605825007430'.padLeft(14, '0'), parseGs1Gtin('0104605825007430215x'));
      expect('4607003121549'.padLeft(14, '0'), parseGs1Gtin('0104607003121549215y'));
      expect('4680019560953'.padLeft(14, '0'), parseGs1Gtin('0104680019560953215z'));
    });
  });

  group('parseGs1Gtin — edge cases', () {
    test('tolerates a leading FNC1 / group separator', () {
      expect(parseGs1Gtin('\u001D0104605825007430215ABC'), '04605825007430');
      expect(parseGs1Gtin('\u001D\u001D0104605825007430215ABC'), '04605825007430');
    });

    test('finds AI 01 after another element separator', () {
      expect(
        parseGs1Gtin('\u001D10LOT42\u001D0104605825007430\u001D21SERIAL'),
        '04605825007430',
      );
    });

    test('rejects an AI 01 with a wrong check digit', () {
      expect(parseGs1Gtin('0104605825007431215AAAA'), isNull);
    });

    test('rejects non-GTIN payloads', () {
      expect(parseGs1Gtin(''), isNull);
      expect(parseGs1Gtin('10LOT42\u001D21SERIAL'), isNull);
      expect(parseGs1Gtin('01046058250074'), isNull); // too short
      expect(parseGs1Gtin('01ABCDEFGHIJKLMN'), isNull); // not digits
      expect(parseGs1Gtin('https://team-clean.ru/products/vernel'), isNull);
      expect(parseGs1Gtin('4605825007430'), isNull); // plain EAN without AI
    });
  });

  group('parseGs1DigitalLinkGtin — GS1 Digital Link URIs', () {
    test('extracts GTIN-14 from the path on any domain', () {
      expect(
        parseGs1DigitalLinkGtin('https://id.gs1.org/01/04605825007430'),
        '04605825007430',
      );
      expect(
        parseGs1DigitalLinkGtin(
          'https://brand.example/01/05449000000996/10/BATCH42?foo=bar',
        ),
        '05449000000996',
      );
      expect(
        parseGs1DigitalLinkGtin('http://shop.example/x/01/04605825007430/'),
        '04605825007430',
      );
    });

    test('extracts GTIN from the query string', () {
      expect(
        parseGs1DigitalLinkGtin(
          'https://example.com/product?01=04605825007430&10=ABC',
        ),
        '04605825007430',
      );
    });

    test('normalizes GTIN-8 / GTIN-12 / GTIN-13 from a Digital Link', () {
      expect(
        parseGs1DigitalLinkGtin('https://id.gs1.org/01/96385074'),
        '00000096385074',
      );
      expect(
        parseGs1DigitalLinkGtin('https://id.gs1.org/01/036000291452'),
        '00036000291452',
      );
      expect(
        parseGs1DigitalLinkGtin('https://id.gs1.org/01/5449000000996'),
        '05449000000996',
      );
    });

    test('rejects non-Digital-Link URLs, missing AI 01 and bad check digits', () {
      expect(
        parseGs1DigitalLinkGtin('https://team-clean.ru/products/vernel'),
        isNull,
      );
      expect(
        parseGs1DigitalLinkGtin('https://example.com/10/ABC'),
        isNull,
      );
      expect(
        parseGs1DigitalLinkGtin('https://example.com/01/04605825007431'),
        isNull,
      );
      expect(
        parseGs1DigitalLinkGtin('https://example.com/01/12345'),
        isNull,
      );
      expect(
        parseGs1DigitalLinkGtin('ftp://example.com/01/04605825007430'),
        isNull,
      );
      expect(parseGs1DigitalLinkGtin('04605825007430'), isNull);
      expect(parseGs1DigitalLinkGtin(''), isNull);
    });
  });
}
