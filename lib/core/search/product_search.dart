import '../models/models.dart';

/// Searches [products] with [query] and returns the matches ranked by score,
/// with a stable name tie-breaker. [includeDetails] is forwarded to
/// [ProductSearchQuery.scoreProduct].
List<Product> searchProducts(
  Iterable<Product> products,
  String query, {
  bool includeDetails = true,
}) {
  int byName(Product a, Product b) =>
      a.name.toLowerCase().compareTo(b.name.toLowerCase());
  final ProductSearchQuery search = ProductSearchQuery.parse(query);
  final List<Product> all = products.toList(growable: false);
  if (search.isEmpty) {
    return all..sort(byName);
  }
  final List<({Product product, int score})> hits =
      <({Product product, int score})>[];
  for (final Product product in all) {
    final int? score = search.scoreProduct(
      product,
      includeDetails: includeDetails,
    );
    if (score != null) {
      hits.add((product: product, score: score));
    }
  }
  hits.sort((({Product product, int score}) a, ({Product product, int score}) b) {
    final int byScore = b.score.compareTo(a.score);
    return byScore != 0 ? byScore : byName(a.product, b.product);
  });
  return <Product>[for (final ({Product product, int score}) hit in hits) hit.product];
}

/// Offline, deterministic product search shared by the catalog and pickers.
///
/// Search keys are derived from the current product fields and are never
/// persisted: names, brands and exports stay exactly as the user or a peer
/// wrote them. A query is split into words; every word must match at least one
/// field. Words match by exact token, transliteration/phonetic spelling,
/// Russian stem, a small built-in synonym dictionary, prefix or one typo.
class ProductSearchQuery {
  ProductSearchQuery._(this._phrase, this._joined, this._tokens);

  factory ProductSearchQuery.parse(String raw) {
    final String normalized = _normalizeText(raw);
    if (normalized.isEmpty) {
      return ProductSearchQuery._('', '', const <_QueryToken>[]);
    }
    final List<String> parts = normalized.split(' ');
    return ProductSearchQuery._(normalized, parts.join(), <_QueryToken>[
      for (final String part in parts) _QueryToken(part),
    ]);
  }

  final String _phrase;
  final String _joined;
  final List<_QueryToken> _tokens;

  bool get isEmpty => _tokens.isEmpty;

  /// Relevance score for [product], or `null` when not every query word
  /// matches. Higher scores are better. [note] is the active space's note.
  /// Set [includeDetails] to false for duplicate-name suggestions that should
  /// only look at the product's identity (name and brand).
  int? scoreProduct(
    Product product, {
    String? note,
    bool includeDetails = true,
  }) {
    if (isEmpty) {
      return 0;
    }
    final _FieldIndex name = _FieldIndex.parse(product.name);
    final _FieldIndex brand = _FieldIndex.parse(product.brand);
    final _FieldIndex manufacturer = includeDetails
        ? _FieldIndex.parse(product.manufacturer)
        : _FieldIndex.empty;
    final _FieldIndex noteField = includeDetails
        ? _FieldIndex.parse(note)
        : _FieldIndex.empty;
    final List<String> codes = <String>[
      if (includeDetails) ...<String>[
        if (product.gtin != null) product.gtin!,
        _normalizeText(product.localId).replaceAll(' ', ''),
      ],
    ];

    int total = 0;
    for (final _QueryToken token in _tokens) {
      int? best;
      best = _higher(best, _matchField(token, name, _nameWeight));
      best = _higher(best, _matchField(token, brand, _brandWeight));
      if (includeDetails) {
        best = _higher(
          best,
          _matchField(token, manufacturer, _manufacturerWeight),
        );
        best = _higher(best, _matchField(token, noteField, _noteWeight));
        best = _higher(best, _matchCode(token, codes));
      }
      if (best == null) {
        return null;
      }
      total += best;
    }

    if (name.normalized == _phrase) {
      total += 300;
    } else if (name.normalized.startsWith(_phrase)) {
      total += 150;
    }
    if (name.joined.isNotEmpty && name.joined == _joined) {
      total += 220;
    }
    return total;
  }
}

const int _nameWeight = 100;
const int _brandWeight = 80;
const int _manufacturerWeight = 45;
const int _noteWeight = 35;
const int _codeWeight = 90;

const int _exactPoints = 120;
const int _variantPoints = 95;
const int _prefixPoints = 80;
const int _fuzzyPoints = 55;

int _weighted(int points, int weight) => points * weight ~/ 100;

int? _higher(int? current, int? candidate) {
  if (candidate == null) {
    return current;
  }
  if (current == null || candidate > current) {
    return candidate;
  }
  return current;
}

int? _matchCode(_QueryToken token, List<String> codes) {
  if (codes.isEmpty ||
      !_digitsOnly.hasMatch(token.raw) ||
      token.raw.length < 3) {
    return null;
  }
  for (final String code in codes) {
    if (code == token.raw) {
      return _weighted(_exactPoints, _codeWeight);
    }
  }
  for (final String code in codes) {
    if (code.contains(token.raw)) {
      return _weighted(_prefixPoints, _codeWeight);
    }
  }
  return null;
}

int? _matchField(_QueryToken query, _FieldIndex field, int weight) {
  if (field.isEmpty) {
    return null;
  }
  if (field.rawTokens.contains(query.raw)) {
    return _weighted(_exactPoints, weight);
  }
  final bool digitsQuery = query.index.digitsOnly;
  if (!digitsQuery) {
    if (field.joined == query.raw || field.pairJoins.contains(query.raw)) {
      return _weighted(_variantPoints, weight);
    }
    for (final _TokenIndex token in field.tokens) {
      if (_variantMatch(query.index, token)) {
        return _weighted(_variantPoints, weight);
      }
    }
  }
  for (final String raw in field.rawTokens) {
    // Prefix search works from 3 characters on ("choc" -> "Chocolate",
    // "шоко" -> "Шоколад"); two-character queries still need a close match to
    // avoid matching almost everything.
    if (query.raw.length >= 2 &&
        raw.length > query.raw.length &&
        raw.startsWith(query.raw) &&
        (query.raw.length >= 3 || raw.length - query.raw.length <= 2)) {
      return _weighted(_prefixPoints, weight);
    }
  }
  if (!digitsQuery) {
    // Joined forms catch "cocacola" -> "Coca-Cola" and "lays" -> "Lay's".
    if (query.raw.length >= 5 &&
        field.joined.length >= query.raw.length &&
        field.joined.startsWith(query.raw)) {
      return _weighted(_prefixPoints, weight);
    }
    for (final _TokenIndex token in field.tokens) {
      if (_fuzzyMatch(query.index, token)) {
        return _weighted(_fuzzyPoints, weight);
      }
    }
  }
  return null;
}

bool _variantMatch(_TokenIndex query, _TokenIndex field) {
  if (query.digitsOnly || query.raw == field.raw) {
    return false;
  }
  if (query.hasCyrillic && field.hasCyrillic) {
    // Same-script words only need their own spelling, stem and synonyms.
    return query.baseKeys.any(field.baseKeys.contains);
  }
  return query.keys.any(field.keys.contains);
}

bool _fuzzyMatch(_TokenIndex query, _TokenIndex field) {
  for (final String queryKey in query.fuzzy) {
    if (queryKey.isEmpty) {
      continue;
    }
    final String firstChar = queryKey[0];
    for (final String fieldKey in field.fuzzy) {
      if (fieldKey.isEmpty ||
          fieldKey[0] != firstChar ||
          (fieldKey.length - queryKey.length).abs() > 1) {
        continue;
      }
      if (_withinOneEdit(queryKey, fieldKey)) {
        return true;
      }
    }
  }
  return false;
}

bool _withinOneEdit(String a, String b) {
  if (a == b) {
    return false;
  }
  final int lengthA = a.length;
  final int lengthB = b.length;
  final int longest = lengthA > lengthB ? lengthA : lengthB;
  if ((lengthA - lengthB).abs() > 1 || longest < 4) {
    return false;
  }
  if (longest == 4 && (a.isEmpty || b.isEmpty || a[0] != b[0])) {
    return false;
  }
  if (lengthA == lengthB) {
    int differences = 0;
    for (int i = 0; i < lengthA; i++) {
      if (a.codeUnitAt(i) != b.codeUnitAt(i)) {
        differences++;
        if (differences > 1) {
          return false;
        }
      }
    }
    return differences == 1;
  }
  final String shorter = lengthA < lengthB ? a : b;
  final String longer = lengthA < lengthB ? b : a;
  int i = 0;
  int j = 0;
  int skipped = 0;
  while (i < shorter.length && j < longer.length) {
    if (shorter.codeUnitAt(i) == longer.codeUnitAt(j)) {
      i++;
      j++;
    } else {
      skipped++;
      j++;
      if (skipped > 1) {
        return false;
      }
    }
  }
  return true;
}

class _QueryToken {
  _QueryToken(this.raw) : index = _tokenIndex(raw);

  final String raw;
  final _TokenIndex index;
}

class _FieldIndex {
  _FieldIndex._({
    required this.normalized,
    required this.rawTokens,
    required this.tokens,
    required this.pairJoins,
    required this.joined,
  });

  factory _FieldIndex.parse(String? value) {
    final String normalized = _normalizeText(value ?? '');
    if (normalized.isEmpty) {
      return _FieldIndex.empty;
    }
    final List<String> rawTokens = normalized.split(' ');
    final List<_TokenIndex> tokens = <_TokenIndex>[
      for (final String token in rawTokens)
        if (!_digitsOnly.hasMatch(token)) _tokenIndex(token),
    ];
    final List<String> pairJoins = <String>[
      for (int i = 0; i + 1 < rawTokens.length; i++)
        rawTokens[i] + rawTokens[i + 1],
    ];
    return _FieldIndex._(
      normalized: normalized,
      rawTokens: rawTokens,
      tokens: tokens,
      pairJoins: pairJoins,
      joined: rawTokens.join(),
    );
  }

  static final _FieldIndex empty = _FieldIndex._(
    normalized: '',
    rawTokens: const <String>[],
    tokens: const <_TokenIndex>[],
    pairJoins: const <String>[],
    joined: '',
  );

  final String normalized;
  final List<String> rawTokens;
  final List<_TokenIndex> tokens;
  final List<String> pairJoins;
  final String joined;

  bool get isEmpty => rawTokens.isEmpty;
}

final Map<String, _TokenIndex> _tokenCache = <String, _TokenIndex>{};

_TokenIndex _tokenIndex(String raw) {
  final _TokenIndex? cached = _tokenCache[raw];
  if (cached != null) {
    return cached;
  }
  final _TokenIndex index = _TokenIndex(raw);
  if (_tokenCache.length >= 8192) {
    _tokenCache.clear();
  }
  _tokenCache[raw] = index;
  return index;
}

class _TokenIndex {
  _TokenIndex(this.raw) {
    keys.add(raw);
    baseKeys.add(raw);
    if (_digitsOnly.hasMatch(raw)) {
      return;
    }
    _addFuzzy(raw);
    final List<String> stems = _russianStems(raw);
    for (final String stem in stems) {
      keys.add(stem);
      baseKeys.add(stem);
    }
    _addRomanKeys(raw, addFuzzy: true);
    for (final String stem in stems) {
      _addRomanKeys(stem, addFuzzy: false);
    }
    String? group = _synonymOf[raw];
    for (final String stem in stems) {
      group ??= _synonymOf[stem];
    }
    if (group != null) {
      keys.add(group);
      baseKeys.add(group);
    }
  }

  static const int _maxFuzzyKeys = 10;

  final String raw;
  final Set<String> keys = <String>{};
  final Set<String> baseKeys = <String>{};
  final List<String> fuzzy = <String>[];
  late final bool hasCyrillic = _hasCyrillic.hasMatch(raw);
  late final bool digitsOnly = _digitsOnly.hasMatch(raw);

  void _addFuzzy(String value) {
    if (value.length >= 4 &&
        !_digitsOnly.hasMatch(value) &&
        fuzzy.length < _maxFuzzyKeys &&
        !fuzzy.contains(value)) {
      fuzzy.add(value);
    }
  }

  void _addRomanKeys(String value, {required bool addFuzzy}) {
    if (_digitsOnly.hasMatch(value)) {
      return;
    }
    bool first = true;
    for (final String roman in _romanVariants(value)) {
      keys.add(roman);
      if (addFuzzy && first) {
        _addFuzzy(roman);
      }
      if (!_latinOnly.hasMatch(roman)) {
        first = false;
        continue;
      }
      for (final String phonetic in _latinPhoneticVariants(roman)) {
        keys.add(phonetic);
        if (addFuzzy && first) {
          _addFuzzy(phonetic);
        }
      }
      first = false;
    }
  }
}

final RegExp _nonAlnum = RegExp(r'[^\p{L}\p{N}]+', unicode: true);
final RegExp _hasCyrillic = RegExp(r'[а-я]');
final RegExp _latinOnly = RegExp(r'^[a-z0-9]+$');
final RegExp _digitsOnly = RegExp(r'^\d+$');

const Map<String, String> _foldedLetters = <String, String>{
  'ё': 'е',
  'ї': 'i',
  'і': 'i',
  'є': 'e',
  'ґ': 'g',
  'á': 'a',
  'à': 'a',
  'ä': 'a',
  'â': 'a',
  'ã': 'a',
  'å': 'a',
  'é': 'e',
  'è': 'e',
  'ë': 'e',
  'ê': 'e',
  'í': 'i',
  'ì': 'i',
  'ï': 'i',
  'î': 'i',
  'ó': 'o',
  'ò': 'o',
  'ö': 'o',
  'ô': 'o',
  'õ': 'o',
  'ú': 'u',
  'ù': 'u',
  'ü': 'u',
  'û': 'u',
  'ç': 'c',
  'ñ': 'n',
  'ý': 'y',
  'ÿ': 'y',
};

final RegExp _needsFold = RegExp('[${_foldedLetters.keys.join()}]');

String _normalizeText(String value) {
  String lower = value.toLowerCase();
  if (_needsFold.hasMatch(lower)) {
    final StringBuffer folded = StringBuffer();
    for (final int rune in lower.runes) {
      final String char = String.fromCharCode(rune);
      folded.write(_foldedLetters[char] ?? char);
    }
    lower = folded.toString();
  }
  // The separator regex matches a whole run, so one space already collapses
  // repeated separators and there is no second whitespace pass.
  return lower.replaceAll(_nonAlnum, ' ').trim();
}

const List<String> _russianEndings = <String>[
  'ыми',
  'ими',
  'ого',
  'его',
  'ому',
  'ему',
  'ами',
  'ями',
  'ую',
  'юю',
  'ая',
  'яя',
  'ое',
  'ее',
  'ые',
  'ие',
  'ов',
  'ев',
  'ей',
  'ой',
  'ый',
  'ий',
  'ом',
  'ем',
  'ам',
  'ям',
  'ах',
  'ях',
  'ы',
  'и',
  'а',
  'я',
  'у',
  'ю',
  'е',
  'о',
  'ь',
];

List<String> _russianStems(String token) {
  if (!_hasCyrillic.hasMatch(token)) {
    return const <String>[];
  }
  for (final String ending in _russianEndings) {
    if (token.length > ending.length && token.endsWith(ending)) {
      final String stem = token.substring(0, token.length - ending.length);
      // Short stems create too many collisions (кола/Коля), so require 4+.
      if (stem.length >= 4) {
        return <String>[stem];
      }
    }
  }
  return const <String>[];
}

const Map<String, List<String>> _latinTranslitOptions = <String, List<String>>{
  'а': <String>['a'],
  'б': <String>['b'],
  'в': <String>['v'],
  'г': <String>['g'],
  'д': <String>['d'],
  'е': <String>['e'],
  'ж': <String>['zh'],
  'з': <String>['z'],
  'и': <String>['i'],
  'й': <String>['y', 'i'],
  'к': <String>['k'],
  'л': <String>['l'],
  'м': <String>['m'],
  'н': <String>['n'],
  'о': <String>['o'],
  'п': <String>['p'],
  'р': <String>['r'],
  'с': <String>['s'],
  'т': <String>['t'],
  'у': <String>['u'],
  'ф': <String>['f'],
  'х': <String>['h', 'kh'],
  'ц': <String>['ts'],
  'ч': <String>['ch'],
  'ш': <String>['sh'],
  'щ': <String>['shch', 'sch'],
  'ъ': <String>[''],
  'ы': <String>['y', 'i'],
  'ь': <String>[''],
  'э': <String>['e'],
  'ю': <String>['yu', 'iu'],
  'я': <String>['ya', 'ia'],
};

List<String> _romanVariants(String token) {
  if (!_hasCyrillic.hasMatch(token)) {
    return _latinOnly.hasMatch(token) ? <String>[token] : const <String>[];
  }
  Set<String> current = <String>{''};
  for (final int rune in token.runes) {
    final String char = String.fromCharCode(rune);
    final List<String> options = _latinTranslitOptions[char] ?? <String>[char];
    final Set<String> next = <String>{};
    for (final String prefix in current) {
      for (final String option in options) {
        next.add(prefix + option);
        if (next.length >= 12) {
          break;
        }
      }
      if (next.length >= 12) {
        break;
      }
    }
    current = next;
  }
  return current.toList(growable: false);
}

Set<String> _latinPhoneticVariants(String input) {
  if (!_latinNeedsPhonetic.hasMatch(input) && !_hasAdjacentDuplicate(input)) {
    return <String>{input};
  }
  final Set<String> result = <String>{_collapseDoubles(input)};
  Set<String> current = <String>{''};
  int index = 0;
  while (index < input.length) {
    final String char = input[index];
    final String nextChar = index + 1 < input.length ? input[index + 1] : '';
    List<String> options;
    int step = 1;
    if (char == 'c' && nextChar == 'k') {
      options = <String>['k'];
      step = 2;
    } else if (char == 'c' && nextChar == 'h') {
      options = <String>['ch'];
      step = 2;
    } else if (char == 'p' && nextChar == 'h') {
      options = <String>['f'];
      step = 2;
    } else {
      options = switch (char) {
        'c' => <String>['k', 's', 'ts'],
        'x' => <String>['ks'],
        'w' => <String>['v'],
        'y' => <String>['i'],
        'q' => <String>['k'],
        _ => <String>[char],
      };
    }
    final Set<String> next = <String>{};
    for (final String prefix in current) {
      for (final String option in options) {
        next.add(prefix + option);
        if (next.length >= 24) {
          break;
        }
      }
      if (next.length >= 24) {
        break;
      }
    }
    current = next;
    index += step;
  }
  for (final String variant in current) {
    result.add(_collapseDoubles(variant));
    if (result.length >= 24) {
      break;
    }
  }
  return result;
}

final RegExp _latinNeedsPhonetic = RegExp(r'[cpxwyq]');

bool _hasAdjacentDuplicate(String value) {
  for (int i = 1; i < value.length; i++) {
    if (value.codeUnitAt(i) == value.codeUnitAt(i - 1)) {
      return true;
    }
  }
  return false;
}

String _collapseDoubles(String value) {
  if (value.length < 2) {
    return value;
  }
  final StringBuffer buffer = StringBuffer();
  String? previous;
  for (int i = 0; i < value.length; i++) {
    final String char = value[i];
    if (char != previous) {
      buffer.write(char);
      previous = char;
    }
  }
  return buffer.toString();
}

final Map<String, String> _synonymOf = _buildSynonymIndex();

Map<String, String> _buildSynonymIndex() {
  const Map<String, List<String>> groups = <String, List<String>>{
    'chips': <String>['чипсы', 'chips', 'chip', 'crisps'],
    'chocolate': <String>['шоколад', 'шоколадный', 'chocolate'],
    'cookies': <String>['печенье', 'cookie', 'cookies', 'biscuit', 'biscuits'],
    'candy': <String>['конфеты', 'конфета', 'candy', 'candies', 'sweets'],
    'yogurt': <String>['йогурт', 'yogurt', 'yoghurt'],
    'coffee': <String>['кофе', 'coffee'],
    'tea': <String>['чай', 'tea'],
    'milk': <String>['молоко', 'milk'],
    'water': <String>['вода', 'water'],
    'juice': <String>['сок', 'juice'],
    'beer': <String>['пиво', 'beer'],
    'bread': <String>['хлеб', 'bread'],
    'cheese': <String>['сыр', 'cheese'],
    'chicken': <String>['курица', 'chicken'],
    'fish': <String>['рыба', 'fish'],
    'rice': <String>['рис', 'rice'],
    'pasta': <String>['макароны', 'паста', 'pasta'],
    'sugar': <String>['сахар', 'sugar'],
    'salt': <String>['соль', 'salt'],
    'sauce': <String>['соус', 'sauce'],
    'shampoo': <String>['шампунь', 'shampoo'],
    'soap': <String>['мыло', 'soap'],
    'cola': <String>['кола', 'cola'],
    'sprite': <String>['спрайт', 'sprite'],
    'fanta': <String>['фанта', 'fanta'],
    'pepsi': <String>['пепси', 'pepsi'],
    'bounty': <String>['баунти', 'bounty'],
    'twix': <String>['твикс', 'twix'],
    'kinder': <String>['киндер', 'kinder'],
  };
  final Map<String, String> index = <String, String>{};
  groups.forEach((String group, List<String> words) {
    final String key = '@$group';
    for (final String word in words) {
      index[word] = key;
      for (final String stem in _russianStems(word)) {
        index[stem] = key;
      }
    }
  });
  return index;
}
