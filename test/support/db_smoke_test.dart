import 'package:flutter_test/flutter_test.dart';
import 'package:tastememory/core/db/app_database.dart';
import 'package:tastememory/core/models/models.dart';

void main() {
  test('in-memory drift database works on the host (sqlite3 bundled)', () async {
    final AppDatabase db = AppDatabase.memory();
    addTearDown(db.close);

    await db.into(db.products).insert(
      ProductsCompanion.insert(
        ref: '04605825007430',
        localId: 'local-1',
        name: 'Йогурт',
        source: ProductSource.off,
        createdAt: DateTime(2026, 12, 24),
      ),
    );
    final List<ProductRow> rows = await db.select(db.products).get();
    expect(rows, hasLength(1));
    expect(rows.single.name, 'Йогурт');
  });
}
