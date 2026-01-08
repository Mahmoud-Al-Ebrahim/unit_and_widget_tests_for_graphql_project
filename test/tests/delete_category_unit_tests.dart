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

  group('deleteCategory', () {
    const testCategoryId = 'category-123';

    test('returns true when deletion is successful', () async {
      // arrange
      when(mockQueryResult.data).thenReturn(deleteCategoryResponse);
      when(mockQueryResult.exception).thenReturn(null);

      when(mockGraphQLClient.mutate(any))
          .thenAnswer((_) async => mockQueryResult);

      // act
      final result = await homeRemoteDatasource.deleteCategory(testCategoryId);

      // assert
      expect(result, isTrue);

      // Verify the mutation was called with correct parameters
      verify(mockGraphQLClient.mutate(
        argThat(
          isA<MutationOptions>().having(
                (options) => options.variables,
            'variables',
            equals({
              'category_id': testCategoryId,
            }),
          ).having(
                (options) => options.document,
            'document',
            isNotNull,
          ),
        ),
      )).called(1);
    });


    test('throws exception when GraphQL mutation has errors', () async {
      // arrange
      final graphqlException = OperationException(
        graphqlErrors: [
          GraphQLError(message: 'Unauthorized: Cannot delete category'),
        ],
        linkException: null,
      );

      when(mockQueryResult.data).thenReturn(null);
      when(mockQueryResult.exception).thenReturn(graphqlException);

      when(mockGraphQLClient.mutate(any))
          .thenAnswer((_) async => mockQueryResult);


      // act & assert
      expect(()=> homeRemoteDatasource.deleteCategory(testCategoryId), throwsA(isA<Exception>()));
      verify(mockGraphQLClient.mutate(any)).called(1);
    });

    test('verifies mutation variables are correctly passed', () async {
      // arrange

      when(mockQueryResult.data).thenReturn(deleteCategoryResponse);
      when(mockQueryResult.exception).thenReturn(null);

      when(mockGraphQLClient.mutate(any))
          .thenAnswer((invocation) async {
        // Capture the mutation options to verify variables
        final options = invocation.positionalArguments[0] as MutationOptions;
        expect(options.variables['category_id'], testCategoryId);
        return mockQueryResult;
      });

      // act
      final result = await homeRemoteDatasource.deleteCategory(testCategoryId);

      // assert
      expect(result, isTrue);
      verify(mockGraphQLClient.mutate(any)).called(1);
    });

  });
}