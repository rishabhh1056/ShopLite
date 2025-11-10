import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../datasources/favorites_local_data_source.dart';

abstract class FavoritesRepository {
  Future<Either<Failure, List<int>>> getFavorites();
  Future<Either<Failure, void>> addFavorite(int productId);
  Future<Either<Failure, void>> removeFavorite(int productId);
  Future<Either<Failure, bool>> isFavorite(int productId);
}

class FavoritesRepositoryImpl implements FavoritesRepository {
  final FavoritesLocalDataSource localDataSource;

  FavoritesRepositoryImpl({required this.localDataSource});

  @override
  Future<Either<Failure, List<int>>> getFavorites() async {
    try {
      final favorites = await localDataSource.getFavorites();
      return Right(favorites);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> addFavorite(int productId) async {
    try {
      await localDataSource.addFavorite(productId);
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> removeFavorite(int productId) async {
    try {
      await localDataSource.removeFavorite(productId);
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> isFavorite(int productId) async {
    try {
      final isFav = await localDataSource.isFavorite(productId);
      return Right(isFav);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }
}

