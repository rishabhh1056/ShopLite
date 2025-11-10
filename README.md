# 🛍️ ShopLite - E-Commerce Flutter Application

A fully-featured e-commerce mobile application built with Flutter, demonstrating clean architecture, state management with Riverpod, offline-first approach, and modern UI/UX patterns.

---

## 📱 Project Overview

**ShopLite** is a production-ready e-commerce application that showcases:
- **Clean Architecture** with separation of concerns
- **Riverpod** state management for reactive UI
- **Offline-first** approach with local caching
- **Modern UI/UX** with light/dark theme support
- **RESTful API integration** with DummyJSON API
- **Authentication** with secure token storage
- **Shopping Cart** and **Favorites** with local persistence

---

## 🎯 Features

### ✅ Core Features
- **Product Catalog** - Browse products with pagination
- **Search & Filter** - Search products and filter by categories
- **Product Details** - View product images, description, pricing, and ratings
- **Shopping Cart** - Add/remove items, update quantities, view totals
- **Favorites** - Mark products as favorites (persists across app restarts)
- **Authentication** - Mock login with token-based authentication
- **Order Placement** - Mock checkout flow with order summary
- **Offline Mode** - Works without internet using cached data
- **Theme Toggle** - Switch between light and dark themes

### 🎨 UI/UX Features
- Hero animations for smooth transitions
- Pull-to-refresh on catalog
- Infinite scroll pagination
- Loading/error/empty states
- Responsive design
- Material Design 3

---

## 🏗️ Architecture

### Clean Architecture Layers

```
┌─────────────────────────────────────────────────┐
│           Presentation Layer                    │
│  ┌──────────────┐ ┌──────────────┐            │
│  │   Pages      │ │   Widgets    │            │
│  └──────────────┘ └──────────────┘            │
│  ┌──────────────────────────────────┐         │
│  │   Riverpod Providers             │         │
│  │   (State Management)             │         │
│  └──────────────────────────────────┘         │
└─────────────────────────────────────────────────┘
                     ↓
┌─────────────────────────────────────────────────┐
│           Domain Layer                          │
│  ┌──────────────────────────────────┐          │
│  │   Repository Interfaces          │          │
│  └──────────────────────────────────┘          │
└─────────────────────────────────────────────────┘
                     ↓
┌─────────────────────────────────────────────────┐
│           Data Layer                            │
│  ┌──────────────┐ ┌──────────────┐            │
│  │ Repositories │ │   Models     │            │
│  └──────────────┘ └──────────────┘            │
│  ┌──────────────┐ ┌──────────────┐            │
│  │ Remote Data  │ │  Local Data  │            │
│  │   Source     │ │   Source     │            │
│  └──────────────┘ └──────────────┘            │
└─────────────────────────────────────────────────┘
                     ↓
┌─────────────────────────────────────────────────┐
│           Core Layer                            │
│  ┌──────────────┐ ┌──────────────┐            │
│  │   Network    │ │    Theme     │            │
│  └──────────────┘ └──────────────┘            │
└─────────────────────────────────────────────────┘
```

---

## 📁 Project Structure

```
lib/
├── main.dart                          # App entry point
├── injection_container.dart           # Dependency Injection setup
│
├── core/                              # Core utilities
│   ├── constants/
│   │   └── api_constants.dart         # API endpoints & constants
│   ├── errors/
│   │   └── failures.dart              # Error handling
│   ├── network/
│   │   └── network_info.dart          # Network connectivity checker
│   └── theme/
│       └── app_theme.dart             # App theming (Light/Dark)
│
├── data/                              # Data Layer
│   ├── models/                        # Data Models
│   │   ├── product_model.dart         # Product data model
│   │   ├── auth_model.dart            # Authentication model
│   │   ├── cart_item_model.dart       # Cart item model
│   │   └── *.g.dart                   # Generated serialization
│   │
│   ├── datasources/                   # Data Sources
│   │   ├── product_remote_data_source.dart
│   │   ├── product_local_data_source.dart
│   │   ├── auth_remote_data_source.dart
│   │   ├── auth_local_data_source.dart
│   │   ├── cart_local_data_source.dart
│   │   └── favorites_local_data_source.dart
│   │
│   └── repositories/                  # Repository Implementations
│       ├── product_repository_impl.dart
│       ├── auth_repository_impl.dart
│       ├── cart_repository_impl.dart
│       └── favorites_repository_impl.dart
│
└── presentation/                      # Presentation Layer
    ├── providers/                     # Riverpod State Management
    │   ├── product_provider.dart      # Product state & logic
    │   ├── auth_provider.dart         # Auth state & logic
    │   ├── cart_provider.dart         # Cart state & logic
    │   └── favorites_provider.dart    # Favorites state & logic
    │
    ├── pages/                         # App Screens
    │   ├── catalog_page.dart          # Product catalog (Home)
    │   ├── product_detail_page.dart   # Product details
    │   ├── cart_page.dart             # Shopping cart
    │   ├── login_page.dart            # Login screen
    │   └── order_success_page.dart    # Order confirmation
    │
    └── widgets/                       # Reusable Widgets
        ├── product_card.dart          # Product card widget
        └── enhanced_product_card.dart # Enhanced card with animations
```

---

## 🔄 Data Flow

### Example: Loading Products

```
User Action (Pull to Refresh)
        ↓
UI (catalog_page.dart)
        ↓
Provider (product_provider.dart)
        ↓
Repository (product_repository_impl.dart)
        ↓
    ┌───────────┴───────────┐
    ↓                       ↓
Remote Data Source    Local Data Source
(API Call)           (Hive Cache)
    ↓                       ↓
Check Network ────────────→ If Offline
    ↓                       ↓
Fetch from API         Fetch from Cache
    ↓                       ↓
Cache Locally ←──────────────┘
    ↓
Return Data to Repository
    ↓
Update Provider State
    ↓
UI Rebuilds Automatically
```

---

## 🎨 State Management (Riverpod)

### Provider Types Used

1. **StateNotifierProvider** - For complex state with methods
   - `productProvider` - Product catalog state
   - `authProvider` - Authentication state
   - `cartProvider` - Shopping cart state
   - `favoritesProvider` - Favorites state

### State Structure Example

```dart
// Product State
class ProductState {
  final List<ProductModel> products;
  final List<String> categories;
  final bool isLoading;
  final bool hasMore;
  final String? error;
  final String? selectedCategory;
  final int currentSkip;
}

// Provider
final productProvider = StateNotifierProvider<ProductNotifier, ProductState>(...);

// Usage in UI
final productState = ref.watch(productProvider);
ref.read(productProvider.notifier).loadProducts();
```

---

## 🔌 API Integration

### Base URL
```
https://dummyjson.com
```

### Endpoints Used

| Endpoint | Method | Purpose |
|----------|--------|---------|
| `/products?limit=20&skip=0` | GET | Get paginated products |
| `/products/{id}` | GET | Get product details |
| `/products/search?q={query}` | GET | Search products |
| `/products/category/{category}` | GET | Filter by category |
| `/products/categories` | GET | Get all categories |
| `/auth/login` | POST | User login |
| `/auth/me` | GET | Get current user |

### API Response Handling

```dart
// Success Flow
API Response → JSON Parsing → Model Creation → Repository → Provider → UI

// Error Flow
API Error → Failure Object → Repository → Provider (error state) → UI (error message)

// Offline Flow
No Network → Local Cache → Cached Data → Repository → Provider → UI (with offline banner)
```

---

## 💾 Local Storage

### Technologies Used

1. **Hive** - For cart items and favorites
   - Fast NoSQL database
   - Type-safe with adapters
   - Persistent across app restarts

2. **Flutter Secure Storage** - For authentication tokens
   - Encrypted storage
   - Platform-specific secure storage

### Storage Structure

```
Hive Boxes:
├── cart_box          # Shopping cart items
├── favorites_box     # Favorite product IDs
└── products_box      # Cached products for offline

Secure Storage:
└── auth_token        # JWT token
```

---

## 🚀 Getting Started

### Prerequisites

- Flutter SDK (3.x+)
- Dart SDK (3.x+)
- Android Studio / Xcode
- Git

### Installation

```bash
# 1. Clone the repository
git clone <repository-url>
cd ShopLite

# 2. Install dependencies
flutter pub get

# 3. Run code generation (if needed)
flutter pub run build_runner build --delete-conflicting-outputs

# 4. Run the app
flutter run
```

### Demo Credentials

```
Username: emilys
Password: emilyspass
```

---

## 🧪 Testing

### Running Tests

```bash
# Run all tests
flutter test

# Run with coverage
flutter test --coverage

# Run specific test
flutter test test/data/repositories/product_repository_test.dart
```

### Test Structure

```
test/
├── data/
│   └── repositories/
│       ├── product_repository_test.dart
│       ├── auth_repository_test.dart
│       └── cart_repository_test.dart
└── widget_test.dart
```

---

## 📦 Key Dependencies

### State Management
- `flutter_riverpod: ^2.4.9` - State management

### Networking
- `dio: ^5.4.0` - HTTP client
- `connectivity_plus: ^5.0.2` - Network connectivity

### Local Storage
- `hive: ^2.2.3` - NoSQL database
- `hive_flutter: ^1.1.0` - Hive Flutter integration
- `flutter_secure_storage: ^9.0.0` - Secure token storage

### UI/UX
- `cached_network_image: ^3.3.0` - Image caching
- `cupertino_icons: ^1.0.8` - iOS icons

### Utilities
- `json_annotation: ^4.8.1` - JSON serialization
- `get_it: ^7.6.4` - Dependency injection
- `dartz: ^0.10.1` - Functional programming
- `intl: ^0.19.0` - Internationalization

### Development
- `build_runner: ^2.4.6` - Code generation
- `json_serializable: ^6.7.1` - JSON serialization
- `hive_generator: ^2.0.1` - Hive adapters
- `mockito: ^5.4.4` - Testing mocks

---

## 🎯 Core Concepts

### 1. Dependency Injection (Get_it)

```dart
// Setup in injection_container.dart
final sl = GetIt.instance;

// Register services
sl.registerLazySingleton<ProductRepository>(() => ProductRepositoryImpl(...));

// Use in providers
ProductRepository get _repository => di.sl<ProductRepository>();
```

### 2. Error Handling

```dart
// Using Either from dartz
Either<Failure, List<Product>> result;

result.fold(
  (failure) => handleError(failure.message),
  (products) => showProducts(products),
);
```

### 3. Offline-First Strategy

```dart
// 1. Check network
if (await networkInfo.isConnected) {
  // 2. Fetch from API
  final products = await remoteDataSource.getProducts();
  // 3. Cache locally
  await localDataSource.cacheProducts(products);
  return products;
} else {
  // 4. Return cached data
  return await localDataSource.getCachedProducts();
}
```

### 4. State Management Pattern

```dart
// 1. Define State
class ProductState {
  final List<Product> products;
  final bool isLoading;
  final String? error;
}

// 2. Create Notifier
class ProductNotifier extends StateNotifier<ProductState> {
  Future<void> loadProducts() async {
    state = state.copyWith(isLoading: true);
    // ...fetch data
    state = state.copyWith(products: data, isLoading: false);
  }
}

// 3. Use in UI
final productState = ref.watch(productProvider);
if (productState.isLoading) { /* show loader */ }
```

---

## 🎨 UI Components

### Theming

```dart
// Light Theme
AppTheme.lightTheme
- Primary Color: Blue
- Background: White
- Cards: Light grey

// Dark Theme
AppTheme.darkTheme
- Primary Color: Blue
- Background: Dark grey
- Cards: Darker grey
```

### Key Widgets

1. **ProductCard** - Displays product with image, title, price, rating
2. **EnhancedProductCard** - Advanced card with animations
3. **Hero Animation** - Smooth image transition to detail page

---

## 🔐 Authentication Flow

```
1. User enters credentials
        ↓
2. Login page → Auth Provider
        ↓
3. Auth Provider → Auth Repository
        ↓
4. Repository → Remote Data Source (API)
        ↓
5. API returns token + user data
        ↓
6. Save token to Secure Storage
        ↓
7. Update Auth State (user logged in)
        ↓
8. Navigate to Catalog Page
```

---

## 📱 App Flow

```
App Launch
    ↓
Splash/Loading
    ↓
Catalog Page (Home)
    ↓
    ├─→ Search Products
    ├─→ Filter by Category
    ├─→ View Product Details
    │       ↓
    │   Add to Cart / Favorite
    │
    └─→ View Cart
            ↓
        Login (if not authenticated)
            ↓
        Review Cart Items
            ↓
        Place Order
            ↓
        Order Success Page
```

---

## 🛠️ Development Guidelines

### Adding a New Feature

1. **Create Model** (if needed)
   ```dart
   // data/models/my_model.dart
   @JsonSerializable()
   class MyModel { }
   ```

2. **Create Data Source**
   ```dart
   // data/datasources/my_remote_data_source.dart
   abstract class MyRemoteDataSource { }
   ```

3. **Create Repository**
   ```dart
   // data/repositories/my_repository_impl.dart
   class MyRepositoryImpl implements MyRepository { }
   ```

4. **Create Provider**
   ```dart
   // presentation/providers/my_provider.dart
   final myProvider = StateNotifierProvider<MyNotifier, MyState>(...);
   ```

5. **Create UI**
   ```dart
   // presentation/pages/my_page.dart
   class MyPage extends ConsumerWidget { }
   ```

6. **Register Dependencies**
   ```dart
   // injection_container.dart
   sl.registerLazySingleton<MyRepository>(() => MyRepositoryImpl(...));
   ```

---

## 📊 Performance Optimizations

1. **Image Caching** - `CachedNetworkImage` for efficient image loading
2. **Lazy Loading** - Pagination with infinite scroll
3. **Local Caching** - Hive for fast offline access
4. **Selective Rebuilds** - Riverpod's granular state updates
5. **Hero Animations** - Smooth transitions between pages

---

## 🐛 Debugging

### Enable Logging

```dart
// In Dio interceptor
dio.interceptors.add(LogInterceptor(
  request: true,
  responseBody: true,
  error: true,
));
```

### Common Issues

1. **Network Error** - Check internet connection
2. **Cache Error** - Clear app data and restart
3. **Build Error** - Run `flutter clean && flutter pub get`

---

## 📝 Code Quality

### Linting
```bash
flutter analyze
```

### Formatting
```bash
flutter format lib/
```

### Analysis Options
See `analysis_options.yaml` for linting rules

---

## 🚢 Building for Production

### Android
```bash
flutter build apk --release
flutter build appbundle --release
```

### iOS
```bash
flutter build ios --release
```

---

## 📄 License

This project is created for educational/portfolio purposes.

---

## 👨‍💻 Author

**ShopLite** - A Flutter E-Commerce Demo Application

---

## 🙏 Acknowledgments

- **DummyJSON** - Free fake API for testing
- **Flutter Team** - Amazing framework
- **Riverpod** - Excellent state management
- **Hive** - Fast local database

---

## 📞 Support

For issues or questions:
1. Check existing documentation
2. Review code comments
3. Check API documentation: https://dummyjson.com

---

**Happy Coding! 🚀**

