import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/cart_item_model.dart';
import '../../data/repositories/cart_repository_impl.dart';
import '../../injection_container.dart' as di;

// Cart State
class CartState {
  final List<CartItemModel> items;
  final bool isLoading;
  final String? error;

  const CartState({
    this.items = const [],
    this.isLoading = false,
    this.error,
  });

  double get total => items.fold(0, (sum, item) => sum + item.totalPrice);
  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);

  CartState copyWith({
    List<CartItemModel>? items,
    bool? isLoading,
    String? error,
  }) {
    return CartState(
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

// Cart Notifier
class CartNotifier extends StateNotifier<CartState> {
  final CartRepository _repository;

  CartNotifier(this._repository) : super(const CartState()) {
    loadCart();
  }

  Future<void> loadCart() async {
    state = state.copyWith(isLoading: true);
    final result = await _repository.getCartItems();

    result.fold(
      (failure) {
        state = state.copyWith(isLoading: false, error: failure.message);
      },
      (items) {
        state = state.copyWith(items: items, isLoading: false);
      },
    );
  }

  Future<void> addToCart(CartItemModel item) async {
    final result = await _repository.addToCart(item);

    result.fold(
      (failure) {
        state = state.copyWith(error: failure.message);
      },
      (_) {
        loadCart();
      },
    );
  }

  Future<void> removeFromCart(int productId) async {
    final result = await _repository.removeFromCart(productId);

    result.fold(
      (failure) {
        state = state.copyWith(error: failure.message);
      },
      (_) {
        loadCart();
      },
    );
  }

  Future<void> updateQuantity(int productId, int quantity) async {
    final result = await _repository.updateQuantity(productId, quantity);

    result.fold(
      (failure) {
        state = state.copyWith(error: failure.message);
      },
      (_) {
        loadCart();
      },
    );
  }

  Future<void> placeOrder() async {
    final result = await _repository.clearCart();

    result.fold(
      (failure) {
        state = state.copyWith(error: failure.message);
      },
      (_) {
        state = state.copyWith(items: []);
      },
    );
  }
}

// Provider
final cartProvider = StateNotifierProvider<CartNotifier, CartState>((ref) {
  return CartNotifier(di.sl<CartRepository>());
});

