import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/product_model.dart';
import '../../data/repositories/product_repository_impl.dart';
import '../../injection_container.dart' as di;

// Product State
class ProductState {
  final List<ProductModel> products;
  final List<String> categories;
  final bool isLoading;
  final bool hasMore;
  final String? error;
  final String? selectedCategory;
  final int currentSkip;

  const ProductState({
    this.products = const [],
    this.categories = const [],
    this.isLoading = false,
    this.hasMore = true,
    this.error,
    this.selectedCategory,
    this.currentSkip = 0,
  });

  ProductState copyWith({
    List<ProductModel>? products,
    List<String>? categories,
    bool? isLoading,
    bool? hasMore,
    String? error,
    String? selectedCategory,
    int? currentSkip,
    bool clearCategory = false,
  }) {
    return ProductState(
      products: products ?? this.products,
      categories: categories ?? this.categories,
      isLoading: isLoading ?? this.isLoading,
      hasMore: hasMore ?? this.hasMore,
      error: error,
      selectedCategory: clearCategory ? null : (selectedCategory ?? this.selectedCategory),
      currentSkip: currentSkip ?? this.currentSkip,
    );
  }
}

// Product Notifier
class ProductNotifier extends StateNotifier<ProductState> {
  final ProductRepository _repository;
  static const int _limit = 20;

  ProductNotifier(this._repository) : super(const ProductState()) {
    loadProducts();
  }

  Future<void> loadProducts({bool refresh = false}) async {
    if (refresh) {
      state = state.copyWith(currentSkip: 0, products: [], hasMore: true);
    }

    state = state.copyWith(isLoading: true, error: null);

    final result = await _repository.getProducts(
      limit: _limit,
      skip: refresh ? 0 : state.currentSkip,
    );

    result.fold(
      (failure) {
        state = state.copyWith(isLoading: false, error: failure.message);
      },
      (response) async {
        final newProducts = refresh
            ? response.products
            : [...state.products, ...response.products];

        state = state.copyWith(
          products: newProducts,
          isLoading: false,
          hasMore: response.products.length >= _limit,
          currentSkip: state.currentSkip + response.products.length,
        );

        await _loadCategories();
      },
    );
  }

  Future<void> loadMoreProducts() async {
    if (state.isLoading || !state.hasMore) return;
    await loadProducts();
  }

  Future<void> searchProducts(String query) async {
    state = state.copyWith(isLoading: true, error: null, currentSkip: 0);

    final result = await _repository.searchProducts(query);

    result.fold(
      (failure) {
        state = state.copyWith(isLoading: false, error: failure.message);
      },
      (response) {
        state = state.copyWith(
          products: response.products,
          isLoading: false,
          hasMore: false,
        );
      },
    );
  }

  Future<void> filterByCategory(String category) async {
    state = state.copyWith(
      isLoading: true,
      error: null,
      selectedCategory: category,
      currentSkip: 0,
    );

    final result = await _repository.getProductsByCategory(category);

    result.fold(
      (failure) {
        state = state.copyWith(isLoading: false, error: failure.message);
      },
      (response) {
        state = state.copyWith(
          products: response.products,
          isLoading: false,
          hasMore: false,
        );
      },
    );
  }

  Future<void> clearFilter() async {
    state = state.copyWith(clearCategory: true);
    await loadProducts(refresh: true);
  }

  Future<void> _loadCategories() async {
    final result = await _repository.getCategories();

    result.fold(
      (failure) {
        // Silently fail for categories
      },
      (categories) {
        state = state.copyWith(categories: categories);
      },
    );
  }
}

// Provider
final productProvider = StateNotifierProvider<ProductNotifier, ProductState>((ref) {
  return ProductNotifier(di.sl<ProductRepository>());
});

