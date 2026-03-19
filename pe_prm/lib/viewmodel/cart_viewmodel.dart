import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../database/app_database.dart';
import '../model/cart_item.dart';
import '../repository/cart_repository.dart';


class CartState {
  final List<CartItem> items;
  final bool isLoading;

  const CartState({
    this.items = const [],
    this.isLoading = false,
  });

  double get subtotal {
    return items.fold(0, (sum, item) => sum + (item.price * item.quantity),);
  }

  double get discount {
    return items.fold(0, (sum, item) => sum + ((item.price - item.salePrice) * item.quantity),);
  }

  double get total {
    return items.fold(0, (sum, item) => sum + (item.salePrice * item.quantity),);
  }

  CartState copyWith({
    List<CartItem>? items,
    bool? isLoading,
  }) {
    return CartState(
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  return AppDatabase.instance;
});

final cartRepositoryProvider = Provider<CartRepository>((ref) {
  final db = ref.read(appDatabaseProvider);
  return CartRepository(db);
});

final cartViewModelProvider =
StateNotifierProvider<CartViewModel, CartState>((ref) {
  final repository = ref.read(cartRepositoryProvider);
  return CartViewModel(repository)..loadCart();
});

class CartViewModel extends StateNotifier<CartState> {
  final CartRepository repository;

  CartViewModel(this.repository) : super(const CartState());

  Future<void> loadCart() async {
    state = state.copyWith(isLoading: true);
    await repository.seedSampleCartIfEmpty();
    final items = await repository.getCartItems();
    state = state.copyWith(items: items, isLoading: false);
  }

  Future<void> increaseQty(CartItem item) async {
    await repository.updateQuantity(item.productId, item.quantity + 1);
    await loadCart();
  }

  Future<void> decreaseQty(CartItem item) async {
    await repository.updateQuantity(item.productId, item.quantity - 1);
    await loadCart();
  }

  Future<void> removeItem(String productId) async {
    await repository.deleteItem(productId);
    await loadCart();
  }

  Future<void> checkout() async {

    await repository.clearCart();
    await loadCart();
  }
}