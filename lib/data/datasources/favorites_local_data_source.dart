import 'package:hive/hive.dart';

abstract class FavoritesLocalDataSource {
  Future<List<int>> getFavorites();
  Future<void> addFavorite(int productId);
  Future<void> removeFavorite(int productId);
  Future<bool> isFavorite(int productId);
}

class FavoritesLocalDataSourceImpl implements FavoritesLocalDataSource {
  static const String favoritesBox = 'favorites';

  @override
  Future<List<int>> getFavorites() async {
    final box = await Hive.openBox<int>(favoritesBox);
    return box.values.toList();
  }

  @override
  Future<void> addFavorite(int productId) async {
    final box = await Hive.openBox<int>(favoritesBox);
    if (!box.values.contains(productId)) {
      await box.add(productId);
    }
  }

  @override
  Future<void> removeFavorite(int productId) async {
    final box = await Hive.openBox<int>(favoritesBox);
    final key = box.keys.firstWhere(
      (k) => box.get(k) == productId,
      orElse: () => null,
    );
    if (key != null) {
      await box.delete(key);
    }
  }

  @override
  Future<bool> isFavorite(int productId) async {
    final box = await Hive.openBox<int>(favoritesBox);
    return box.values.contains(productId);
  }
}

