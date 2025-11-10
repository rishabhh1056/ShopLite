import 'package:hive/hive.dart';

part 'cart_item_model.g.dart';

@HiveType(typeId: 0)
class CartItemModel extends HiveObject {
  @HiveField(0)
  int productId;

  @HiveField(1)
  String title;

  @HiveField(2)
  double price;

  @HiveField(3)
  String thumbnail;

  @HiveField(4)
  int quantity;

  CartItemModel({
    required this.productId,
    required this.title,
    required this.price,
    required this.thumbnail,
    required this.quantity,
  });

  double get totalPrice => price * quantity;
}

