import 'package:hive/hive.dart';
import '../../core/error/exceptions.dart';
import '../models/product_model.dart';

abstract class ProductLocalDataSource {
  Future<void> cacheProducts(ProductsResponse products);
  Future<ProductsResponse?> getCachedProducts();
  Future<void> cacheProduct(ProductModel product);
  Future<ProductModel?> getCachedProduct(int id);
  Future<bool> isCacheValid();
}

class ProductLocalDataSourceImpl implements ProductLocalDataSource {
  static const String productsBox = 'products_cache';
  static const String productDetailBox = 'product_detail_cache';
  static const String cacheTimeKey = 'cache_timestamp';

  @override
  Future<void> cacheProducts(ProductsResponse products) async {
    final box = await Hive.openBox(productsBox);
    // Convert to JSON and ensure products list is also JSON
    final jsonMap = {
      'products': products.products.map((p) => p.toJson()).toList(),
      'total': products.total,
      'skip': products.skip,
      'limit': products.limit,
    };
    await box.put('products', jsonMap);
    await box.put(cacheTimeKey, DateTime.now().millisecondsSinceEpoch);
  }

  @override
  Future<ProductsResponse?> getCachedProducts() async {
    try {
      final box = await Hive.openBox(productsBox);
      final data = box.get('products');
      if (data != null) {
        // Ensure we're converting the dynamic map to Map<String, dynamic>
        final jsonData = Map<String, dynamic>.from(data as Map);
        return ProductsResponse.fromJson(jsonData);
      }
      return null;
    } catch (e) {
      throw CacheException('Failed to get cached products: ${e.toString()}');
    }
  }

  @override
  Future<void> cacheProduct(ProductModel product) async {
    final box = await Hive.openBox(productDetailBox);
    await box.put(product.id, product.toJson());
  }

  @override
  Future<ProductModel?> getCachedProduct(int id) async {
    try {
      final box = await Hive.openBox(productDetailBox);
      final data = box.get(id);
      if (data != null) {
        final jsonData = Map<String, dynamic>.from(data as Map);
        return ProductModel.fromJson(jsonData);
      }
      return null;
    } catch (e) {
      throw CacheException('Failed to get cached product: ${e.toString()}');
    }
  }

  @override
  Future<bool> isCacheValid() async {
    try {
      final box = await Hive.openBox(productsBox);
      final timestamp = box.get(cacheTimeKey);
      if (timestamp == null) return false;

      final cacheTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
      final now = DateTime.now();
      final difference = now.difference(cacheTime);

      return difference.inMinutes < 30; // 30 minutes TTL
    } catch (e) {
      return false;
    }
  }
}

