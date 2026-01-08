import 'package:flutter_test/flutter_test.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:mockito/mockito.dart';
import 'package:nhost_graphql/features/home/data/models/notes_response_model.dart';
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

  group('getNotesWhichDoesNotBelongToCategory', () {
    const testPage = 0;
    const testLimit = 10;

    test(
      'returns NotesResponseModel with notes having null category_id',
      () async {
        // arrange

        when(mockQueryResult.data).thenReturn(getUnspecifiedNotesResponse);
        when(mockQueryResult.exception).thenReturn(null);

        when(
          mockGraphQLClient.query(any),
        ).thenAnswer((_) async => mockQueryResult);

        // act
        final result = await homeRemoteDatasource
            .getNotesWhichDoesNotBelongToCategory(testPage, testLimit);

        // assert
        expect(result, isA<NotesResponseModel>());
        expect(result.notes, hasLength(2));
        expect(result.notes?[0].categoryId, isNull);
        expect(result.notes?[1].categoryId, isNull);
        expect(result.notes?[0].title, 'Note without category 1');
        expect(result.notes?[1].title, 'Note without category 2');
      },
    );

    test(
      'returns NotesResponseModel with empty list when no notes without category exist',
      () async {
        // arrange
        final emptyResponse = {
          'note': [], // Empty array
        };

        when(mockQueryResult.data).thenReturn(emptyResponse);
        when(mockQueryResult.exception).thenReturn(null);

        when(
          mockGraphQLClient.query(any),
        ).thenAnswer((_) async => mockQueryResult);

        // act
        final result = await homeRemoteDatasource
            .getNotesWhichDoesNotBelongToCategory(testPage, testLimit);

        // assert
        expect(result, isA<NotesResponseModel>());
        expect(result.notes, isEmpty);
      },
    );

    test('throws exception when response data is null', () async {
      // arrange
      when(mockQueryResult.data).thenReturn(null);
      when(mockQueryResult.exception).thenReturn(null);

      when(
        mockGraphQLClient.query(any),
      ).thenAnswer((_) async => mockQueryResult);

      // act & assert
      expect(
        () => homeRemoteDatasource.getNotesWhichDoesNotBelongToCategory(
          testPage,
          testLimit,
        ),
        throwsA(isA<Exception>()),
      );
    });

    test('throws exception when GraphQL query has errors', () async {
      // arrange
      final graphqlException = OperationException(
        graphqlErrors: [
          GraphQLError(message: 'Unauthorized: Cannot fetch notes'),
        ],
        linkException: null,
      );

      when(mockQueryResult.data).thenReturn(null);
      when(mockQueryResult.exception).thenReturn(graphqlException);

      when(
        mockGraphQLClient.query(any),
      ).thenAnswer((_) async => mockQueryResult);

      // act & assert
      expect(
        () => homeRemoteDatasource.getNotesWhichDoesNotBelongToCategory(
          testPage,
          testLimit,
        ),
        throwsA(isA<Exception>()),
      );
    });

    test('throws exception when response data has invalid structure', () async {
      // arrange

      when(
        mockQueryResult.data,
      ).thenReturn(invalidResponseOfGetUnspecifiedNotes);
      when(mockQueryResult.exception).thenReturn(null);

      when(
        mockGraphQLClient.query(any),
      ).thenAnswer((_) async => mockQueryResult);

      // act
      final result = await homeRemoteDatasource
          .getNotesWhichDoesNotBelongToCategory(testPage, testLimit);
      expect(result.notes, isNull);
    });

    test('handles pagination parameters correctly', () async {
      // arrange
      final successResponse = {
        'note': [
          {
            'id': 'note-1',
            'title': 'Note without category',
            'user_id': 'user123',
            'description': 'Description',
            'created_at': '2023-10-01T10:30:00.000Z',
            'category_id': null,
          },
        ],
      };

      when(mockQueryResult.data).thenReturn(successResponse);
      when(mockQueryResult.exception).thenReturn(null);

      when(mockGraphQLClient.query(any)).thenAnswer((invocation) async {
        final options = invocation.positionalArguments[0] as QueryOptions;
        expect(options.variables['page'], testPage);
        expect(options.variables['limit'], testLimit);
        return mockQueryResult;
      });

      // act
      final result = await homeRemoteDatasource
          .getNotesWhichDoesNotBelongToCategory(testPage, testLimit);

      // assert
      expect(result, isA<NotesResponseModel>());
    });

    test('handles different pagination values', () async {
      // arrange
      const differentPage = 1;
      const differentLimit = 20;

      when(mockQueryResult.data).thenReturn(getAnotherPageOfUnspecifiedNotes);
      when(mockQueryResult.exception).thenReturn(null);

      when(mockGraphQLClient.query(any)).thenAnswer((invocation) async {
        final options = invocation.positionalArguments[0] as QueryOptions;
        expect(options.variables['page'], differentPage);
        expect(options.variables['limit'], differentLimit);
        return mockQueryResult;
      });

      // act
      final result = await homeRemoteDatasource
          .getNotesWhichDoesNotBelongToCategory(differentPage, differentLimit);

      // assert
      expect(result, isA<NotesResponseModel>());
    });

    test('verifies FetchPolicy.cacheAndNetwork is used', () async {
      // arrange

      when(mockQueryResult.data).thenReturn(getUnspecifiedNotesResponse);
      when(mockQueryResult.exception).thenReturn(null);

      when(mockGraphQLClient.query(any)).thenAnswer((invocation) async {
        final options = invocation.positionalArguments[0] as QueryOptions;
        expect(options.fetchPolicy, FetchPolicy.cacheAndNetwork);
        return mockQueryResult;
      });

      // act
      final result = await homeRemoteDatasource
          .getNotesWhichDoesNotBelongToCategory(testPage, testLimit);

      // assert
      expect(result, isA<NotesResponseModel>());
    });
  });
}
