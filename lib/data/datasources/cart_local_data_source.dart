import 'package:hive/hive.dart';
import '../models/cart_item_model.dart';

abstract class CartLocalDataSource {
  Future<List<CartItemModel>> getCartItems();
  Future<void> addToCart(CartItemModel item);
  Future<void> removeFromCart(int productId);
  Future<void> updateQuantity(int productId, int quantity);
  Future<void> clearCart();
}

class CartLocalDataSourceImpl implements CartLocalDataSource {
  static const String cartBox = 'cart_items';

  @override
  Future<List<CartItemModel>> getCartItems() async {
    final box = await Hive.openBox<CartItemModel>(cartBox);
    return box.values.toList();
  }

  @override
  Future<void> addToCart(CartItemModel item) async {
    final box = await Hive.openBox<CartItemModel>(cartBox);
    await box.put(item.productId, item);
  }

  @override
  Future<void> removeFromCart(int productId) async {
    final box = await Hive.openBox<CartItemModel>(cartBox);
    await box.delete(productId);
  }

  @override
  Future<void> updateQuantity(int productId, int quantity) async {
    final box = await Hive.openBox<CartItemModel>(cartBox);
    final item = box.get(productId);
    if (item != null) {
      item.quantity = quantity;
      await item.save();
    }
  }

  @override
  Future<void> clearCart() async {
    final box = await Hive.openBox<CartItemModel>(cartBox);
    await box.clear();
  }
}

