import 'package:flutter_test/flutter_test.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:mockito/mockito.dart';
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

  group('editCategory', () {
    const testCategoryId = '1';
    const testNewTitle = 'Updated Category Title';

    test('returns true when category edit is successful', () async {
      // arrange

      when(mockQueryResult.data).thenReturn(editCategoryResponse);
      when(mockQueryResult.exception).thenReturn(null);

      when(mockGraphQLClient.mutate(any))
          .thenAnswer((_) async => mockQueryResult);

      // act
      final result = await homeRemoteDatasource.editCategory(testCategoryId, testNewTitle);

      // assert
      expect(result, isTrue);
    });

    test('throws exception when response data is null', () async {
      // arrange
      when(mockQueryResult.data).thenReturn(null);
      when(mockQueryResult.exception).thenReturn(null);

      when(mockGraphQLClient.mutate(any))
          .thenAnswer((_) async => mockQueryResult);

      // act & assert
      expect(
            () => homeRemoteDatasource.editCategory(testCategoryId, testNewTitle),
        throwsA(isA<Exception>()),
      );
    });

    test('throws exception when GraphQL mutation has errors', () async {
      // arrange
      final graphqlException = OperationException(
        graphqlErrors: [
          GraphQLError(message: 'Unauthorized: Cannot edit category'),
        ],
        linkException: null,
      );

      when(mockQueryResult.data).thenReturn(null);
      when(mockQueryResult.exception).thenReturn(graphqlException);

      when(mockGraphQLClient.mutate(any))
          .thenAnswer((_) async => mockQueryResult);

      // act & assert
      expect(
            () => homeRemoteDatasource.editCategory(testCategoryId, testNewTitle),
        throwsA(isA<Exception>()),
      );
    });

    test('handles empty title gracefully', () async {
      // arrange
      const emptyTitle = '';
      final successResponse = {
        'update_category': {
          'returning': [
            {'id': testCategoryId}
          ]
        }
      };

      when(mockQueryResult.data).thenReturn(successResponse);
      when(mockQueryResult.exception).thenReturn(null);

      when(mockGraphQLClient.mutate(any))
          .thenAnswer((_) async => mockQueryResult);

      // act
      final result = await homeRemoteDatasource.editCategory(testCategoryId, emptyTitle);

      // assert
      expect(result, isTrue);
    });

    test('verifies mutation variables are correctly passed', () async {
      // arrange

      when(mockQueryResult.data).thenReturn(editCategoryResponse);
      when(mockQueryResult.exception).thenReturn(null);

      when(mockGraphQLClient.mutate(any))
          .thenAnswer((invocation) async {
        final options = invocation.positionalArguments[0] as MutationOptions;
        expect(options.variables['title'], testNewTitle);
        expect(options.variables['category_id'], testCategoryId);
        return mockQueryResult;
      });

      // act
      final result = await homeRemoteDatasource.editCategory(testCategoryId, testNewTitle);

      // assert
      expect(result, isTrue);
    });
  });
}