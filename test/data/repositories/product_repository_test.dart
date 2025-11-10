import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:dartz/dartz.dart';
import 'package:shoplite/data/models/product_model.dart';
import 'package:shoplite/data/repositories/product_repository_impl.dart';
import 'package:shoplite/data/datasources/product_remote_data_source.dart';
import 'package:shoplite/data/datasources/product_local_data_source.dart';
import 'package:shoplite/core/network/network_info.dart';

@GenerateMocks([ProductRemoteDataSource, ProductLocalDataSource, NetworkInfo])
import 'product_repository_test.mocks.dart';

void main() {
  late ProductRepositoryImpl repository;
  late MockProductRemoteDataSource mockRemoteDataSource;
  late MockProductLocalDataSource mockLocalDataSource;
  late MockNetworkInfo mockNetworkInfo;

  setUp(() {
    mockRemoteDataSource = MockProductRemoteDataSource();
    mockLocalDataSource = MockProductLocalDataSource();
    mockNetworkInfo = MockNetworkInfo();
    repository = ProductRepositoryImpl(
      remoteDataSource: mockRemoteDataSource,
      localDataSource: mockLocalDataSource,
      networkInfo: mockNetworkInfo,
    );
  });

  group('getProducts', () {
    const tProductsResponse = ProductsResponse(
      products: [],
      total: 0,
      skip: 0,
      limit: 20,
    );

    test('should return products when online', () async {
      // arrange
      when(mockNetworkInfo.isConnected).thenAnswer((_) async => true);
      when(mockRemoteDataSource.getProducts(limit: 20, skip: 0))
          .thenAnswer((_) async => tProductsResponse);
      when(mockLocalDataSource.cacheProducts(any)).thenAnswer((_) async => {});

      // act
      final result = await repository.getProducts();

      // assert
      expect(result, equals(const Right(tProductsResponse)));
      verify(mockRemoteDataSource.getProducts(limit: 20, skip: 0));
      verify(mockLocalDataSource.cacheProducts(tProductsResponse));
    });

    test('should return cached products when offline', () async {
      // arrange
      when(mockNetworkInfo.isConnected).thenAnswer((_) async => false);
      when(mockLocalDataSource.getCachedProducts())
          .thenAnswer((_) async => tProductsResponse);

      // act
      final result = await repository.getProducts();

      // assert
      expect(result, equals(const Right(tProductsResponse)));
      verify(mockLocalDataSource.getCachedProducts());
      verifyNever(mockRemoteDataSource.getProducts(limit: anyNamed('limit'), skip: anyNamed('skip')));
    });
  });
}

