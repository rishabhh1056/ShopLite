import 'package:dartz/dartz.dart';
import '../../core/error/exceptions.dart';
import '../../core/error/failures.dart';
import '../../core/network/network_info.dart';
import '../datasources/product_local_data_source.dart';
import '../datasources/product_remote_data_source.dart';
import '../models/product_model.dart';

abstract class ProductRepository {
  Future<Either<Failure, ProductsResponse>> getProducts({int limit = 20, int skip = 0});
  Future<Either<Failure, ProductModel>> getProductById(int id);
  Future<Either<Failure, List<String>>> getCategories();
  Future<Either<Failure, ProductsResponse>> searchProducts(String query);
  Future<Either<Failure, ProductsResponse>> getProductsByCategory(String category, {int limit = 20, int skip = 0});
}

class ProductRepositoryImpl implements ProductRepository {
  final ProductRemoteDataSource remoteDataSource;
  final ProductLocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  ProductRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, ProductsResponse>> getProducts({int limit = 20, int skip = 0}) async {
    if (await networkInfo.isConnected) {
      try {
        final products = await remoteDataSource.getProducts(limit: limit, skip: skip);
        await localDataSource.cacheProducts(products);
        return Right(products);
      } on ServerException catch (e) {
        // If API fails, try to return cached data
        try {
          final cachedProducts = await localDataSource.getCachedProducts();
          if (cachedProducts != null) {
            return Right(cachedProducts);
          }
        } catch (_) {}
        return Left(ServerFailure(e.message));
      }
    } else {
      try {
        final cachedProducts = await localDataSource.getCachedProducts();
        if (cachedProducts != null) {
          return Right(cachedProducts);
        }
        return const Left(CacheFailure('No cached data available'));
      } on CacheException catch (e) {
        return Left(CacheFailure(e.message));
      }
    }
  }

  @override
  Future<Either<Failure, ProductModel>> getProductById(int id) async {
    if (await networkInfo.isConnected) {
      try {
        final product = await remoteDataSource.getProductById(id);
        await localDataSource.cacheProduct(product);
        return Right(product);
      } on ServerException catch (e) {
        return Left(ServerFailure(e.message));
      }
    } else {
      try {
        final cachedProduct = await localDataSource.getCachedProduct(id);
        if (cachedProduct != null) {
          return Right(cachedProduct);
        }
        return const Left(CacheFailure('No cached data available'));
      } on CacheException catch (e) {
        return Left(CacheFailure(e.message));
      }
    }
  }

  @override
  Future<Either<Failure, List<String>>> getCategories() async {
    if (await networkInfo.isConnected) {
      try {
        final categories = await remoteDataSource.getCategories();
        return Right(categories);
      } on ServerException catch (e) {
        return Left(ServerFailure(e.message));
      }
    } else {
      return const Left(NetworkFailure('No internet connection'));
    }
  }

  @override
  Future<Either<Failure, ProductsResponse>> searchProducts(String query) async {
    if (await networkInfo.isConnected) {
      try {
        final products = await remoteDataSource.searchProducts(query);
        return Right(products);
      } on ServerException catch (e) {
        return Left(ServerFailure(e.message));
      }
    } else {
      return const Left(NetworkFailure('No internet connection'));
    }
  }

  @override
  Future<Either<Failure, ProductsResponse>> getProductsByCategory(String category, {int limit = 20, int skip = 0}) async {
    if (await networkInfo.isConnected) {
      try {
        final products = await remoteDataSource.getProductsByCategory(category, limit: limit, skip: skip);
        return Right(products);
      } on ServerException catch (e) {
        return Left(ServerFailure(e.message));
      }
    } else {
      return const Left(NetworkFailure('No internet connection'));
    }
  }
}

