import 'package:clock/clock.dart';
import 'package:drift/drift.dart';

import '../domain/shopping.dart';
import 'database.dart';

/// The shopping list. The database allows several; the app uses one.
class ShoppingRepository {
  ShoppingRepository(this._db);

  static const _listId = 'default';

  final AppDatabase _db;

  /// In the order in which they were added.
  Stream<List<ShoppingItem>> watch() =>
      _query().watch().map((rows) => rows.map(_item).toList());

  Future<List<ShoppingItem>> all() async =>
      (await _query().get()).map(_item).toList();

  SimpleSelectStatement<$ShoppingItemsTable, ShoppingItemRow> _query() =>
      _db.select(_db.shoppingItems)
        ..orderBy([(t) => OrderingTerm.asc(t.position)]);

  /// Adds [items], together with the same ones already on the list.
  Future<void> addAll(List<ShoppingItem> items) => _db.transaction(() async {
    for (final item in mergeItems(await all(), items)) {
      await save(item);
    }
  });

  /// Adds or changes one item.
  Future<void> save(ShoppingItem item) => _db.transaction(() async {
    final old = await (_db.select(
      _db.shoppingItems,
    )..where((t) => t.id.equals(item.id))).getSingleOrNull();
    await _db
        .into(_db.shoppingLists)
        .insert(
          ShoppingListsCompanion.insert(
            id: _listId,
            name: '',
            createdAt: clock.now(),
          ),
          mode: InsertMode.insertOrIgnore,
        );
    final highest = _db.shoppingItems.position.max();
    final last = await (_db.selectOnly(
      _db.shoppingItems,
    )..addColumns([highest])).getSingle();
    await _db
        .into(_db.shoppingItems)
        .insertOnConflictUpdate(
          ShoppingItemsCompanion.insert(
            id: item.id,
            listId: _listId,
            position: old?.position ?? (last.read(highest) ?? 0) + 1,
            name: item.name,
            quantity: Value(item.quantity),
            unit: Value(item.unit),
            freeText: Value(item.freeText.isEmpty ? null : item.freeText),
            aisle: item.aisle,
            checked: Value(item.checked),
            edited: Value(item.edited),
            recipeId: Value(item.recipeId),
          ),
        );
  });

  Future<void> setChecked(String id, bool checked) =>
      (_db.update(_db.shoppingItems)..where((t) => t.id.equals(id))).write(
        ShoppingItemsCompanion(checked: Value(checked)),
      );

  Future<void> delete(String id) =>
      (_db.delete(_db.shoppingItems)..where((t) => t.id.equals(id))).go();

  Future<void> deleteChecked() =>
      (_db.delete(_db.shoppingItems)..where((t) => t.checked)).go();

  Future<void> deleteAll() => _db.delete(_db.shoppingItems).go();

  static ShoppingItem _item(ShoppingItemRow row) => ShoppingItem(
    id: row.id,
    name: row.name,
    quantity: row.quantity,
    unit: row.unit,
    freeText: row.freeText ?? '',
    aisle: row.aisle,
    checked: row.checked,
    edited: row.edited,
    recipeId: row.recipeId,
  );
}
