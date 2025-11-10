import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/favorites_repository_impl.dart';
import '../../injection_container.dart' as di;

// Favorites State
class FavoritesState {
  final List<int> favoriteIds;
  final bool isLoading;

  const FavoritesState({
    this.favoriteIds = const [],
    this.isLoading = false,
  });

  bool isFavorite(int productId) => favoriteIds.contains(productId);

  FavoritesState copyWith({
    List<int>? favoriteIds,
    bool? isLoading,
  }) {
    return FavoritesState(
      favoriteIds: favoriteIds ?? this.favoriteIds,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

// Favorites Notifier
class FavoritesNotifier extends StateNotifier<FavoritesState> {
  final FavoritesRepository _repository;

  FavoritesNotifier(this._repository) : super(const FavoritesState()) {
    loadFavorites();
  }

  Future<void> loadFavorites() async {
    state = state.copyWith(isLoading: true);
    final result = await _repository.getFavorites();

    result.fold(
      (failure) {
        state = state.copyWith(isLoading: false);
      },
      (ids) {
        state = state.copyWith(favoriteIds: ids, isLoading: false);
      },
    );
  }

  Future<void> toggleFavorite(int productId) async {
    final isFav = state.isFavorite(productId);

    final result = isFav
        ? await _repository.removeFavorite(productId)
        : await _repository.addFavorite(productId);

    result.fold(
      (failure) {
        // Handle error silently or show snackbar
      },
      (_) {
        final updatedIds = List<int>.from(state.favoriteIds);
        if (isFav) {
          updatedIds.remove(productId);
        } else {
          updatedIds.add(productId);
        }
        state = state.copyWith(favoriteIds: updatedIds);
      },
    );
  }
}

// Provider
final favoritesProvider = StateNotifierProvider<FavoritesNotifier, FavoritesState>((ref) {
  return FavoritesNotifier(di.sl<FavoritesRepository>());
});

