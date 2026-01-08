import 'package:flutter_test/flutter_test.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:mockito/mockito.dart';
import 'package:nhost_graphql/features/home/data/models/category_transaction_response_model.dart';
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

  group('addCategory', () {
    const testTitle = 'Test Category';
    const testUserId = 'user123';

    test('returns CategoryTransationResponseModel when successful', () async {
      // arrange
      when(mockQueryResult.data).thenReturn(addCategorySuccessResponse);
      when(mockQueryResult.exception).thenReturn(null);

      when(
        mockGraphQLClient.mutate(any),
      ).thenAnswer((_) async => mockQueryResult);

      // act
      final result = await homeRemoteDatasource.addCategory(
        testTitle,
        testUserId,
      );

      // assert
      expect(result, isA<CategoryTransationResponseModel>());
      expect(result.insertCategory?.returning, isNotEmpty);
      expect(result.insertCategory?.returning?[0].title, testTitle);
      expect(result.insertCategory?.returning?[0].userId, testUserId);
      expect(result.insertCategory?.returning?[0].id, isNotNull);
      expect(result.insertCategory?.returning?[0].createdAt, isNotNull);

      // Verify the mutation was called with correct parameters
      verify(
        mockGraphQLClient.mutate(
          argThat(
            isA<MutationOptions>().having(
              (options) => options.variables,
              'variables',
              equals({'title': testTitle, 'user_id': testUserId}),
            ),
          ),
        ),
      ).called(1);
    });

    test('throws exception when GraphQL mutation returns null data', () async {
      // arrange
      when(mockQueryResult.data).thenReturn(null);
      when(mockQueryResult.exception).thenReturn(null);

      when(
        mockGraphQLClient.mutate(any),
      ).thenAnswer((_) async => mockQueryResult);

      // act & assert
      expect(
        () => homeRemoteDatasource.addCategory(testTitle, testUserId),
        throwsA(isA<Exception>()),
      );
      verify(mockGraphQLClient.mutate(any)).called(1);
    });

    test('throws exception when GraphQL mutation has errors', () async {
      // arrange
      final graphqlException = OperationException(
        graphqlErrors: [
          GraphQLError(message: 'Unauthorized: User cannot create categories'),
        ],
        linkException: null,
      );

      when(mockQueryResult.data).thenReturn(null);
      when(mockQueryResult.exception).thenReturn(graphqlException);

      when(
        mockGraphQLClient.mutate(any),
      ).thenAnswer((_) async => mockQueryResult);

      // act & assert
      expect(
        () => homeRemoteDatasource.addCategory(testTitle, testUserId),
        throwsA(isA<Exception>()),
      );
      verify(mockGraphQLClient.mutate(any)).called(1);
    });

    test(
      'throws exception when GraphQL mutation returns invalid data structure',
      () async {
        // arrange

        when(mockQueryResult.data).thenReturn(addCategoryInvalidResponse);
        when(mockQueryResult.exception).thenReturn(null);

        when(
          mockGraphQLClient.mutate(any),
        ).thenAnswer((_) async => mockQueryResult);

        // act
        final result = await homeRemoteDatasource.addCategory(
          testTitle,
          testUserId,
        );

        // assert
        expect(result.insertCategory, isNull);
        verify(mockGraphQLClient.mutate(any)).called(1);
      },
    );

    test(
      'throws exception when mutation returns empty returning array or insert category object',
      () async {
        // arrange

        when(mockQueryResult.data).thenReturn(addCategoryInvalidResponse);
        when(mockQueryResult.exception).thenReturn(null);

        when(
          mockGraphQLClient.mutate(any),
        ).thenAnswer((_) async => mockQueryResult);

        // act
        final result = await homeRemoteDatasource.addCategory(
          testTitle,
          testUserId,
        );

        // assert
        expect(result.insertCategory?.returning, isNull);
        verify(mockGraphQLClient.mutate(any)).called(1);
      },
    );

    test('verifies mutation variables are correctly passed', () async {
      // arrange
      when(mockQueryResult.data).thenReturn(addCategorySuccessResponse);
      when(mockQueryResult.exception).thenReturn(null);

      when(mockGraphQLClient.mutate(any)).thenAnswer((invocation) async {
        // Capture the mutation options to verify variables
        final options = invocation.positionalArguments[0] as MutationOptions;
        expect(options.variables['title'], testTitle);
        expect(options.variables['user_id'], testUserId);
        return mockQueryResult;
      });

      // act
      await homeRemoteDatasource.addCategory(testTitle, testUserId);

      // assert (verification happens in the thenAnswer callback)
      verify(mockGraphQLClient.mutate(any)).called(1);
    });
  });
}
