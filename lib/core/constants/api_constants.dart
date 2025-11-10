class ApiConstants {
  static const String baseUrl = 'https://dummyjson.com';

  // Products
  static const String products = '/products';
  static const String productById = '/products';
  static const String categories = '/products/categories';
  static const String searchProducts = '/products/search';

  // Auth
  static const String login = '/auth/login';
  static const String me = '/auth/me';

  // Cache TTL
  static const int cacheTTLMinutes = 30;
}

