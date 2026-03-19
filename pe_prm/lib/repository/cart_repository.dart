import 'package:sqflite/sqflite.dart';

import '../database/app_database.dart';
import '../model/cart_item.dart';


class CartRepository {
  final AppDatabase database;

  CartRepository(this.database);

  Future<List<CartItem>> getCartItems() async {
    final db = await database.database;
    final result = await db.query('cart', orderBy: 'id DESC');
    return result.map((e) => CartItem.fromMap(e)).toList();
  }

  Future<void> insertCartItem(CartItem item) async {
    final db = await database.database;

    final existing = await db.query(
      'cart',
      where: 'productId = ?',
      whereArgs: [item.productId],
      limit: 1,
    );

    if (existing.isNotEmpty) {
      final oldItem = CartItem.fromMap(existing.first);
      await db.update(
        'cart',
        {'quantity': oldItem.quantity + item.quantity},
        where: 'productId = ?',
        whereArgs: [item.productId],
      );
    } else {
      await db.insert(
        'cart',
        item.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
  }

  Future<void> updateQuantity(String productId, int quantity) async {
    final db = await database.database;

    if (quantity <= 0) {
      await deleteItem(productId);
      return;
    }

    await db.update(
      'cart',
      {'quantity': quantity},
      where: 'productId = ?',
      whereArgs: [productId],
    );
  }

  Future<void> deleteItem(String productId) async {
    final db = await database.database;
    await db.delete(
      'cart',
      where: 'productId = ?',
      whereArgs: [productId],
    );
  }

  Future<void> clearCart() async {
    final db = await database.database;
    await db.delete('cart');
  }
  Future<void> seedSampleCartIfEmpty() async {
    final db = await database.database;
    final result = await db.query('cart', limit: 1);

    if (result.isNotEmpty) return;

    final samples = [
      CartItem(
        productId: 'p1',
        name: 'Iphone 15',
        imageUrl: 'assets/image/iphone_15.jpg',
        price: 1199.0,
        salePrice: 999.0,
        quantity: 1,
      ),
      CartItem(
        productId: 'p2',
        name: 'SamSung S24',
        imageUrl: 'assets/image/iphone_15.jpg',
        price: 1099.0,
        salePrice: 899.0,
        quantity: 2,
      ),
    ];

    for (final item in samples) {
      await db.insert('cart', item.toMap());
    }
  }

}