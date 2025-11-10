import 'package:dio/dio.dart';
import '../../core/constants/api_constants.dart';
import '../../core/error/exceptions.dart';
import '../models/product_model.dart';

abstract class ProductRemoteDataSource {
  Future<ProductsResponse> getProducts({int limit = 20, int skip = 0});
  Future<ProductModel> getProductById(int id);
  Future<List<String>> getCategories();
  Future<ProductsResponse> searchProducts(String query);
  Future<ProductsResponse> getProductsByCategory(String category, {int limit = 20, int skip = 0});
}

class ProductRemoteDataSourceImpl implements ProductRemoteDataSource {
  final Dio dio;

  ProductRemoteDataSourceImpl({required this.dio});

  @override
  Future<ProductsResponse> getProducts({int limit = 20, int skip = 0}) async {
    try {
      final response = await dio.get(
        '${ApiConstants.baseUrl}${ApiConstants.products}',
        queryParameters: {'limit': limit, 'skip': skip},
      );
      return ProductsResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Failed to fetch products');
    }
  }

  @override
  Future<ProductModel> getProductById(int id) async {
    try {
      final response = await dio.get(
        '${ApiConstants.baseUrl}${ApiConstants.productById}/$id',
      );
      return ProductModel.fromJson(response.data);
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Failed to fetch product');
    }
  }

  @override
  Future<List<String>> getCategories() async {
    try {
      final response = await dio.get(
        '${ApiConstants.baseUrl}${ApiConstants.categories}',
      );

      // Handle both array of strings and array of objects
      if (response.data is List) {
        final List<dynamic> data = response.data as List;
        if (data.isEmpty) return [];

        // Check if first item is a Map (object) or String
        if (data.first is Map) {
          // New format: array of objects with 'slug' or 'name' field
          return data.map((item) {
            final map = item as Map<String, dynamic>;
            return (map['slug'] ?? map['name'] ?? map['category'] ?? '') as String;
          }).where((cat) => cat.isNotEmpty).toList();
        } else {
          // Old format: simple array of strings
          return List<String>.from(data);
        }
      }

      return [];
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Failed to fetch categories');
    } catch (e) {
      throw ServerException('Failed to parse categories: ${e.toString()}');
    }
  }

  @override
  Future<ProductsResponse> searchProducts(String query) async {
    try {
      final response = await dio.get(
        '${ApiConstants.baseUrl}${ApiConstants.searchProducts}',
        queryParameters: {'q': query},
      );
      return ProductsResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Failed to search products');
    }
  }

  @override
  Future<ProductsResponse> getProductsByCategory(String category, {int limit = 20, int skip = 0}) async {
    try {
      final response = await dio.get(
        '${ApiConstants.baseUrl}/products/category/$category',
        queryParameters: {'limit': limit, 'skip': skip},
      );
      return ProductsResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Failed to fetch products by category');
    }
  }
}

