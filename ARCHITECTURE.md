# 🏗️ ShopLite - Architecture Documentation

## विस्तृत आर्किटेक्चर गाइड (Detailed Architecture Guide)

यह document ShopLite app की पूरी architecture को step-by-step समझाता है।

---

## 📚 Table of Contents

1. [Architecture Overview](#architecture-overview)
2. [Layer-by-Layer Breakdown](#layer-by-layer-breakdown)
3. [State Management (Riverpod)](#state-management-riverpod)
4. [Data Flow Examples](#data-flow-examples)
5. [Dependency Injection](#dependency-injection)
6. [Error Handling](#error-handling)
7. [Offline Strategy](#offline-strategy)

---

## Architecture Overview

### क्लीन आर्किटेक्चर के फायदे

```
✅ Separation of Concerns - हर layer की अपनी responsibility
✅ Testability - आसानी से unit tests लिख सकते हैं
✅ Maintainability - code maintain करना आसान
✅ Scalability - नए features आसानी से add कर सकते हैं
✅ Independence - UI, Database, Framework से independent
```

### Layers की Dependency Direction

```
Presentation ──→ Data ──→ Core
     ↓            ↓         ↓
  Providers   Repository  Utils
     ↓            ↓         ↓
    Pages    DataSources  Theme
```

**Rule:** Inner layers को outer layers की knowledge नहीं होती!

---

## Layer-by-Layer Breakdown

### 1️⃣ Core Layer (सबसे अंदर की layer)

**Purpose:** App-wide utilities और constants

```
core/
├── constants/
│   └── api_constants.dart
│       - BASE_URL = "https://dummyjson.com"
│       - PRODUCTS_ENDPOINT = "/products"
│       - LOGIN_ENDPOINT = "/auth/login"
│
├── errors/
│   └── failures.dart
│       class Failure {
│         final String message;
│       }
│       - ServerFailure
│       - CacheFailure
│       - NetworkFailure
│
├── network/
│   └── network_info.dart
│       abstract class NetworkInfo {
│         Future<bool> get isConnected;
│       }
│       - Connectivity check करता है
│
└── theme/
    └── app_theme.dart
        - Light Theme configuration
        - Dark Theme configuration
        - Color schemes
        - Text styles
```

**Example - Network Check:**
```dart
final networkInfo = NetworkInfoImpl(Connectivity());
bool hasInternet = await networkInfo.isConnected;

if (hasInternet) {
  // Fetch from API
} else {
  // Use cached data
}
```

---

### 2️⃣ Data Layer

#### A) Models (Data structures)

```dart
// Product Model
@HiveType(typeId: 1)
@JsonSerializable()
class ProductModel {
  @HiveField(0)
  final int id;
  
  @HiveField(1)
  final String title;
  
  @HiveField(2)
  final double price;
  
  // JSON से object बनाना
  factory ProductModel.fromJson(Map<String, dynamic> json) => 
    _$ProductModelFromJson(json);
  
  // Object को JSON में convert करना
  Map<String, dynamic> toJson() => _$ProductModelToJson(this);
}
```

**Why Models?**
- API response को strongly-typed objects में convert करते हैं
- Local storage के लिए serialization provide करते हैं
- Null safety ensure करते हैं

#### B) Data Sources

**Remote Data Source (API calls):**

```dart
abstract class ProductRemoteDataSource {
  Future<ProductsResponse> getProducts({int limit, int skip});
  Future<ProductModel> getProductById(int id);
  Future<ProductsResponse> searchProducts(String query);
}

class ProductRemoteDataSourceImpl implements ProductRemoteDataSource {
  final Dio dio;
  
  @override
  Future<ProductsResponse> getProducts({int limit = 20, int skip = 0}) async {
    final response = await dio.get(
      '${ApiConstants.baseUrl}/products',
      queryParameters: {'limit': limit, 'skip': skip},
    );
    
    return ProductsResponse.fromJson(response.data);
  }
}
```

**Local Data Source (Cache):**

```dart
abstract class ProductLocalDataSource {
  Future<void> cacheProducts(List<ProductModel> products);
  Future<List<ProductModel>> getCachedProducts();
}

class ProductLocalDataSourceImpl implements ProductLocalDataSource {
  @override
  Future<void> cacheProducts(List<ProductModel> products) async {
    final box = await Hive.openBox<ProductModel>('products');
    await box.clear();
    await box.addAll(products);
  }
  
  @override
  Future<List<ProductModel>> getCachedProducts() async {
    final box = await Hive.openBox<ProductModel>('products');
    return box.values.toList();
  }
}
```

#### C) Repositories (Business Logic)

```dart
abstract class ProductRepository {
  Future<Either<Failure, ProductsResponse>> getProducts({int limit, int skip});
  Future<Either<Failure, ProductModel>> getProductById(int id);
}

class ProductRepositoryImpl implements ProductRepository {
  final ProductRemoteDataSource remoteDataSource;
  final ProductLocalDataSource localDataSource;
  final NetworkInfo networkInfo;
  
  @override
  Future<Either<Failure, ProductsResponse>> getProducts({
    int limit = 20,
    int skip = 0,
  }) async {
    // 1. Check network
    if (await networkInfo.isConnected) {
      try {
        // 2. Fetch from API
        final response = await remoteDataSource.getProducts(
          limit: limit,
          skip: skip,
        );
        
        // 3. Cache for offline use
        await localDataSource.cacheProducts(response.products);
        
        // 4. Return success
        return Right(response);
      } catch (e) {
        return Left(ServerFailure('Failed to fetch products'));
      }
    } else {
      try {
        // 5. Get from cache if offline
        final products = await localDataSource.getCachedProducts();
        return Right(ProductsResponse(products: products, total: products.length));
      } catch (e) {
        return Left(CacheFailure('No cached data available'));
      }
    }
  }
}
```

**Repository का काम:**
- Network check करना
- API से data fetch करना
- Local cache update करना
- Offline fallback provide करना
- Errors को handle करना

---

### 3️⃣ Presentation Layer

#### A) Providers (State Management)

```dart
// State definition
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
  
  // Immutable state updates
  ProductState copyWith({
    List<ProductModel>? products,
    bool? isLoading,
    String? error,
  }) {
    return ProductState(
      products: products ?? this.products,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

// State Notifier
class ProductNotifier extends StateNotifier<ProductState> {
  final ProductRepository _repository;
  
  ProductNotifier(this._repository) : super(const ProductState()) {
    loadProducts(); // Initial load
  }
  
  Future<void> loadProducts({bool refresh = false}) async {
    if (refresh) {
      state = state.copyWith(currentSkip: 0, products: [], hasMore: true);
    }
    
    state = state.copyWith(isLoading: true, error: null);
    
    final result = await _repository.getProducts(
      limit: 20,
      skip: refresh ? 0 : state.currentSkip,
    );
    
    result.fold(
      (failure) {
        state = state.copyWith(isLoading: false, error: failure.message);
      },
      (response) {
        final newProducts = refresh 
            ? response.products 
            : [...state.products, ...response.products];
        
        state = state.copyWith(
          products: newProducts,
          isLoading: false,
          hasMore: response.products.length >= 20,
          currentSkip: state.currentSkip + response.products.length,
        );
      },
    );
  }
  
  Future<void> searchProducts(String query) async {
    state = state.copyWith(isLoading: true);
    final result = await _repository.searchProducts(query);
    // ...handle result
  }
}

// Provider registration
final productProvider = StateNotifierProvider<ProductNotifier, ProductState>((ref) {
  return ProductNotifier(di.sl<ProductRepository>());
});
```

#### B) Pages (UI Screens)

```dart
class CatalogPage extends ConsumerStatefulWidget {
  @override
  ConsumerState<CatalogPage> createState() => _CatalogPageState();
}

class _CatalogPageState extends ConsumerState<CatalogPage> {
  @override
  Widget build(BuildContext context) {
    // 1. Watch state changes
    final productState = ref.watch(productProvider);
    
    // 2. Listen for side effects
    ref.listen(productProvider, (previous, next) {
      if (next.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(next.error!)),
        );
      }
    });
    
    return Scaffold(
      body: productState.isLoading
          ? CircularProgressIndicator()
          : ListView.builder(
              itemCount: productState.products.length,
              itemBuilder: (context, index) {
                final product = productState.products[index];
                return ProductCard(product: product);
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // 3. Call provider methods
          ref.read(productProvider.notifier).loadProducts(refresh: true);
        },
        child: Icon(Icons.refresh),
      ),
    );
  }
}
```

#### C) Widgets (Reusable Components)

```dart
class ProductCard extends ConsumerWidget {
  final ProductModel product;
  
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favState = ref.watch(favoritesProvider);
    final isFav = favState.isFavorite(product.id);
    
    return Card(
      child: Column(
        children: [
          CachedNetworkImage(imageUrl: product.thumbnail),
          Text(product.title),
          Text('\$${product.price}'),
          IconButton(
            icon: Icon(isFav ? Icons.favorite : Icons.favorite_border),
            onPressed: () {
              ref.read(favoritesProvider.notifier).toggleFavorite(product.id);
            },
          ),
        ],
      ),
    );
  }
}
```

---

## State Management (Riverpod)

### Riverpod के Components

```
1. Provider - Simple values provide करता है
2. StateProvider - Mutable state के लिए
3. StateNotifierProvider - Complex state के लिए (हम यही use करते हैं)
4. FutureProvider - Async operations के लिए
5. StreamProvider - Streams के लिए
```

### हमारे App में Providers

```dart
// 1. Product Provider
final productProvider = StateNotifierProvider<ProductNotifier, ProductState>

// 2. Auth Provider  
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>

// 3. Cart Provider
final cartProvider = StateNotifierProvider<CartNotifier, CartState>

// 4. Favorites Provider
final favoritesProvider = StateNotifierProvider<FavoritesNotifier, FavoritesState>
```

### UI में Usage

```dart
// 1. Read state (causes rebuild on change)
final products = ref.watch(productProvider).products;

// 2. Read once (no rebuild)
ref.read(productProvider); 

// 3. Call methods
ref.read(productProvider.notifier).loadProducts();

// 4. Listen for changes (side effects)
ref.listen(productProvider, (previous, next) {
  if (next.error != null) showError(next.error!);
});
```

---

## Data Flow Examples

### Example 1: User Loads Products

```
┌─────────────────┐
│  User Action    │  Pull to refresh on catalog page
└────────┬────────┘
         │
         ↓
┌─────────────────┐
│   UI Layer      │  catalog_page.dart
└────────┬────────┘  ref.read(productProvider.notifier).loadProducts(refresh: true)
         │
         ↓
┌─────────────────┐
│   Provider      │  ProductNotifier.loadProducts()
└────────┬────────┘  state = state.copyWith(isLoading: true)
         │
         ↓
┌─────────────────┐
│  Repository     │  ProductRepositoryImpl.getProducts()
└────────┬────────┘  Check network → Call API → Cache data
         │
         ↓
┌─────────────────┐
│  Data Source    │  ProductRemoteDataSource.getProducts()
└────────┬────────┘  Dio HTTP call to API
         │
         ↓
┌─────────────────┐
│   API           │  https://dummyjson.com/products
└────────┬────────┘  Returns JSON response
         │
         ↓
┌─────────────────┐
│   Model         │  ProductModel.fromJson()
└────────┬────────┘  Parse JSON to Dart objects
         │
         ↓
┌─────────────────┐
│ Local Storage   │  Cache products in Hive
└────────┬────────┘  For offline access
         │
         ↓
┌─────────────────┐
│   Provider      │  state = state.copyWith(products: data, isLoading: false)
└────────┬────────┘  Update state
         │
         ↓
┌─────────────────┐
│   UI Layer      │  Widget rebuilds automatically
└─────────────────┘  Shows products list
```

### Example 2: Add to Cart

```
User taps "Add to Cart"
         ↓
ProductDetailPage
         ↓
ref.read(cartProvider.notifier).addToCart(cartItem)
         ↓
CartNotifier.addToCart()
         ↓
CartRepository.addToCart()
         ↓
CartLocalDataSource (Hive)
         ↓
Save to local database
         ↓
CartNotifier updates state
         ↓
UI shows success message
```

### Example 3: Offline Mode

```
User opens app (No Internet)
         ↓
ProductProvider.loadProducts()
         ↓
Repository checks network → No connection
         ↓
Repository → LocalDataSource
         ↓
Get cached products from Hive
         ↓
Return cached data
         ↓
UI shows products with offline banner
```

---

## Dependency Injection

### Setup (injection_container.dart)

```dart
final sl = GetIt.instance;

Future<void> init() async {
  // 1. Register Repositories
  sl.registerLazySingleton<ProductRepository>(
    () => ProductRepositoryImpl(
      remoteDataSource: sl(),
      localDataSource: sl(),
      networkInfo: sl(),
    ),
  );
  
  // 2. Register Data Sources
  sl.registerLazySingleton<ProductRemoteDataSource>(
    () => ProductRemoteDataSourceImpl(dio: sl()),
  );
  
  sl.registerLazySingleton<ProductLocalDataSource>(
    () => ProductLocalDataSourceImpl(),
  );
  
  // 3. Register Core utilities
  sl.registerLazySingleton<NetworkInfo>(
    () => NetworkInfoImpl(sl()),
  );
  
  // 4. Register External dependencies
  sl.registerLazySingleton(() => Dio());
  sl.registerLazySingleton(() => Connectivity());
}
```

### Usage in Providers

```dart
class ProductNotifier extends StateNotifier<ProductState> {
  // Get dependency from service locator
  ProductRepository get _repository => di.sl<ProductRepository>();
  
  Future<void> loadProducts() async {
    final result = await _repository.getProducts();
    // ...
  }
}
```

**फायदे:**
- Loose coupling between classes
- Easy to mock for testing
- Single source of truth for dependencies
- Lazy initialization

---

## Error Handling

### Failure Classes

```dart
abstract class Failure {
  final String message;
  Failure(this.message);
}

class ServerFailure extends Failure {
  ServerFailure(String message) : super(message);
}

class CacheFailure extends Failure {
  CacheFailure(String message) : super(message);
}

class NetworkFailure extends Failure {
  NetworkFailure(String message) : super(message);
}
```

### Either Type (dartz)

```dart
// Success या Failure - dono में se ek
Either<Failure, ProductsResponse> result;

// Handle result
result.fold(
  (failure) {
    // Left = Error case
    print('Error: ${failure.message}');
    state = state.copyWith(error: failure.message);
  },
  (data) {
    // Right = Success case
    print('Success: ${data.products.length} products');
    state = state.copyWith(products: data.products);
  },
);
```

### Try-Catch in Data Sources

```dart
Future<ProductsResponse> getProducts() async {
  try {
    final response = await dio.get('/products');
    return ProductsResponse.fromJson(response.data);
  } on DioException catch (e) {
    if (e.type == DioExceptionType.connectionTimeout) {
      throw ServerException('Connection timeout');
    } else if (e.type == DioExceptionType.badResponse) {
      throw ServerException('Bad response: ${e.response?.statusCode}');
    } else {
      throw ServerException('Network error');
    }
  } catch (e) {
    throw ServerException('Unknown error: $e');
  }
}
```

---

## Offline Strategy

### 3-Tier Caching Strategy

```
1. Memory Cache (Runtime)
   - Provider state में products
   - Fast access
   - Lost on app restart

2. Disk Cache (Hive)
   - Persistent storage
   - Survives app restart
   - Products, Cart, Favorites

3. API (Server)
   - Source of truth
   - Always fresh data
   - Requires internet
```

### Cache Flow

```dart
Future<Either<Failure, ProductsResponse>> getProducts() async {
  // Step 1: Check network
  if (await networkInfo.isConnected) {
    try {
      // Step 2: Fetch from API
      final response = await remoteDataSource.getProducts();
      
      // Step 3: Update cache
      await localDataSource.cacheProducts(response.products);
      
      return Right(response);
    } catch (e) {
      // Step 4: Fallback to cache on API error
      try {
        final cached = await localDataSource.getCachedProducts();
        return Right(ProductsResponse(products: cached));
      } catch (cacheError) {
        return Left(ServerFailure('Failed to load products'));
      }
    }
  } else {
    // Step 5: No network - use cache
    try {
      final cached = await localDataSource.getCachedProducts();
      return Right(ProductsResponse(products: cached));
    } catch (e) {
      return Left(CacheFailure('No cached data'));
    }
  }
}
```

### Cache Invalidation

```dart
// Clear cache on logout
Future<void> logout() async {
  await Hive.box('products').clear();
  await Hive.box('cart').clear();
  await Hive.box('favorites').clear();
}

// Refresh cache
Future<void> refreshCache() async {
  final products = await remoteDataSource.getProducts();
  await localDataSource.cacheProducts(products.products);
}
```

---

## Best Practices Followed

### 1. Single Responsibility Principle
- हर class का एक ही काम
- ProductRepository सिर्फ products handle करता है

### 2. Dependency Inversion
- High-level modules (Providers) low-level modules (Data Sources) पर depend नहीं करते
- दोनों abstractions (Interfaces) पर depend करते हैं

### 3. Separation of Concerns
- UI logic अलग (Providers)
- Business logic अलग (Repositories)
- Data access अलग (Data Sources)

### 4. Immutability
- States immutable हैं
- copyWith() से नई state बनाते हैं

### 5. Error Handling
- हर layer में proper error handling
- User-friendly error messages

---

## Bug Fixes & Improvements

### 1. Category Filter UI Bug (Fixed)
**Problem:** जब "All" पर click करते थे, तो selected category UI में update नहीं होता था।

**Solution:** `copyWith` method में `clearCategory` flag add किया:
```dart
ProductState copyWith({
  // ...existing parameters
  bool clearCategory = false,
}) {
  return ProductState(
    selectedCategory: clearCategory ? null : (selectedCategory ?? this.selectedCategory),
    // ...other fields
  );
}
```

### 2. Login Persistence (Fixed)
**Problem:** App restart करने पर user logout ho जाता था।

**Solution:** `AuthNotifier` के constructor में `checkAuthStatus()` call add किया:
```dart
AuthNotifier(this._authRepository, this._cartRepository)
    : super(const AuthState()) {
  checkAuthStatus(); // Check for saved token on app start
}

Future<void> checkAuthStatus() async {
  final result = await _authRepository.getCurrentUser();
  result.fold(
    (failure) => {}, // No saved user
    (user) => state = state.copyWith(user: user),
  );
}
```

### 3. Offline Mode (Fixed)
**Problem:** Internet na hone par cached products show nahi ho rahe the।

**Solution:** Repository में fallback logic improve kiya - API fail hone par bhi cache try karta hai:
```dart
if (await networkInfo.isConnected) {
  try {
    final products = await remoteDataSource.getProducts();
    await localDataSource.cacheProducts(products);
    return Right(products);
  } catch (e) {
    // Fallback to cache if API fails
    final cached = await localDataSource.getCachedProducts();
    if (cached != null) return Right(cached);
    return Left(ServerFailure(e.message));
  }
} else {
  // No network - use cache
  final cached = await localDataSource.getCachedProducts();
  if (cached != null) return Right(cached);
  return Left(CacheFailure('No cached data'));
}
```

---

## Summary

```
ShopLite Architecture = Clean + Modular + Testable + Scalable

✅ Clean Architecture - 4 layers (Core, Data, Domain, Presentation)
✅ Riverpod - Modern state management
✅ Dependency Injection - GetIt for loose coupling
��� Either Type - Functional error handling
✅ Offline-First - Multi-tier caching
✅ Repository Pattern - Abstract data access
✅ Immutable State - Predictable state updates
```

**यह architecture production-ready apps के लिए industry standard है!** 🚀

---

**Questions?** Read the code comments or check README.md



