import 'package:flutter_test/flutter_test.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:mockito/mockito.dart';
import 'package:nhost_graphql/features/home/data/models/categories_response_model.dart';
import 'package:nhost_graphql/features/home/data/sources/home_remote_datasource.dart';
import '../dummy_data.dart';
import '../utils/mocked_classes_and_notations.dart';
import '../utils/mocked_classes_and_notations.mocks.dart';

void main() {
  late MockedGraphQLClient mockGraphQLClient;
  late MockedQueryResult mockQueryResult;
  late HomeRemoteDatasource homeRemoteDatasource;

  setUp(() {
    mockGraphQLClient = MockedGraphQLClient();
    mockQueryResult = MockedQueryResult();
    homeRemoteDatasource = HomeRemoteDatasource(
      graphqlClient: mockGraphQLClient,
    );
  });

  group('getCategories', () {
    test('getCategories returns parsed CategoriesResponseModel', () async {
      // arrange

      when(mockQueryResult.data).thenReturn(getCategoriesFakeResponse);
      when(mockQueryResult.exception).thenReturn(null);

      when(
        mockGraphQLClient.query(any),
      ).thenAnswer((_) async => mockQueryResult);
      // act
      final result = await homeRemoteDatasource.getCategories();

      // assert
      expect(result, isA<CategoriesResponseModel>());
      expect(result.category, hasLength(2));
      expect(result.category?[0].id, '1');
      expect(result.category?[1].id, '2');
      verify(mockGraphQLClient.query(any)).called(1);
    });

    test('throws exception when GraphQL query returns null data', () async {
      // arrange
      when(mockQueryResult.data).thenReturn(null);
      when(mockQueryResult.exception).thenReturn(null);

      when(
        mockGraphQLClient.query(any),
      ).thenAnswer((_) async => mockQueryResult);

      // act & assert
      expect(
        () => homeRemoteDatasource.getCategories(),
        throwsA(isA<Exception>()),
      );
      verify(mockGraphQLClient.query(any)).called(1);
    });

    test(
      'throws exception when GraphQL query has errors ( Missing JWT )',
      () async {
        // arrange
        final graphqlException = OperationException(
          graphqlErrors: [GraphQLError(message: 'GraphQL Error: Unauthorized')],
          linkException: null,
        );

        when(mockQueryResult.data).thenReturn(null);
        when(mockQueryResult.exception).thenReturn(graphqlException);

        when(
          mockGraphQLClient.query(any),
        ).thenAnswer((_) async => mockQueryResult);

        // act & assert
        expect(
          () => homeRemoteDatasource.getCategories(),
          throwsA(isA<Exception>()),
        );
        verify(mockGraphQLClient.query(any)).called(1);
      },
    );

    test(
      'throws exception when GraphQL query returns invalid data response',
      () async {
        // arrange

        when(mockQueryResult.data).thenReturn(getCategoriesInvalidResponse);
        when(mockQueryResult.exception).thenReturn(null);

        when(
          mockGraphQLClient.query(any),
        ).thenAnswer((_) async => mockQueryResult);

        // act
        final result = await homeRemoteDatasource.getCategories();

        // assert
        expect(result.category, isNull);
        verify(mockGraphQLClient.query(any)).called(1);
      },
    );
  });
}
