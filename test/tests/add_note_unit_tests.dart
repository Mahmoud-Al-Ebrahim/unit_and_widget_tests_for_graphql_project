import 'package:flutter_test/flutter_test.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:mockito/mockito.dart';
import 'package:nhost_graphql/features/home/data/models/note_transaction_response_model.dart';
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

  group('addNote', () {
    const testTitle = 'Test Note';
    const testDescription = 'Test Description';
    const testUserId = 'user123';
    const testCategoryId = 'category-123';

    group('with category', () {
      test('returns NoteTransationResponseModel when successful with category', () async {
        // arrange

        when(mockQueryResult.data).thenReturn(addNoteResponse);
        when(mockQueryResult.exception).thenReturn(null);

        when(mockGraphQLClient.mutate(any))
            .thenAnswer((_) async => mockQueryResult);

        // act
        final result = await homeRemoteDatasource.addNote(
          testTitle,
          testDescription,
          testCategoryId,
          testUserId,
        );

        // assert
        expect(result, isA<NoteTransationResponseModel>());
        expect(result.insertNote?.returning, isNotEmpty);
        expect(result.insertNote?.returning?[0].title, testTitle);
        expect(result.insertNote?.returning?[0].description, testDescription);
        expect(result.insertNote?.returning?[0].categoryId, testCategoryId);
        expect(result.insertNote?.returning?[0].userId, testUserId);
      });

      test('includes category_id in variables when category is provided', () async {
        // arrange
        final successResponse = {
          'insert_note': {
            'returning': [
              {
                'id': 'new-note-123',
                'title': testTitle,
                'description': testDescription,
                'category_id': testCategoryId,
                'created_at': '2023-10-01T10:30:00.000Z',
                'user_id': testUserId,
              }
            ]
          }
        };

        when(mockQueryResult.data).thenReturn(successResponse);
        when(mockQueryResult.exception).thenReturn(null);

        when(mockGraphQLClient.mutate(any))
            .thenAnswer((invocation) async {
          final options = invocation.positionalArguments[0] as MutationOptions;
          expect(options.variables['title'], testTitle);
          expect(options.variables['description'], testDescription);
          expect(options.variables['user_id'], testUserId);
          expect(options.variables['category_id'], testCategoryId);
          return mockQueryResult;
        });

        // act
        await homeRemoteDatasource.addNote(
          testTitle,
          testDescription,
          testCategoryId,
          testUserId,
        );
      });
    });

    group('without category (unspecified)', () {
      const unspecifiedCategoryId = 'unspecified';

      test('returns NoteTransationResponseModel when successful without category', () async {
        // arrange
        final successResponse = {
          'insert_note': {
            'returning': [
              {
                'id': 'new-note-123',
                'title': testTitle,
                'description': testDescription,
                'category_id': null, // null category when unspecified
                'created_at': '2023-10-01T10:30:00.000Z',
                'user_id': testUserId,
              }
            ]
          }
        };

        when(mockQueryResult.data).thenReturn(successResponse);
        when(mockQueryResult.exception).thenReturn(null);

        when(mockGraphQLClient.mutate(any))
            .thenAnswer((_) async => mockQueryResult);

        // act
        final result = await homeRemoteDatasource.addNote(
          testTitle,
          testDescription,
          unspecifiedCategoryId,
          testUserId,
        );

        // assert
        expect(result, isA<NoteTransationResponseModel>());
        expect(result.insertNote?.returning?[0].categoryId, isNull);
      });

      test('excludes category_id from variables when category is unspecified', () async {
        // arrange

        when(mockQueryResult.data).thenReturn(addNoteResponseWithoutCategoryId);
        when(mockQueryResult.exception).thenReturn(null);

        when(mockGraphQLClient.mutate(any))
            .thenAnswer((invocation) async {
          final options = invocation.positionalArguments[0] as MutationOptions;
          expect(options.variables['title'], testTitle);
          expect(options.variables['description'], testDescription);
          expect(options.variables['user_id'], testUserId);
          expect(options.variables.containsKey('category_id'), isFalse);
          return mockQueryResult;
        });

        // act
        await homeRemoteDatasource.addNote(
          testTitle,
          testDescription,
          unspecifiedCategoryId,
          testUserId,
        );
      });
    });

    group('common tests for both scenarios', () {
      test('throws exception when response data is null', () async {
        // arrange
        when(mockQueryResult.data).thenReturn(null);
        when(mockQueryResult.exception).thenReturn(null);

        when(mockGraphQLClient.mutate(any))
            .thenAnswer((_) async => mockQueryResult);

        // act & assert
        expect(
              () => homeRemoteDatasource.addNote(
            testTitle,
            testDescription,
            testCategoryId,
            testUserId,
          ),
          throwsA(isA<Exception>()),
        );
      });

      test('throws exception when GraphQL mutation has errors', () async {
        // arrange
        final graphqlException = OperationException(
          graphqlErrors: [
            GraphQLError(message: 'Unauthorized: Cannot add note'),
          ],
          linkException: null,
        );

        when(mockQueryResult.data).thenReturn(null);
        when(mockQueryResult.exception).thenReturn(graphqlException);

        when(mockGraphQLClient.mutate(any))
            .thenAnswer((_) async => mockQueryResult);

        // act & assert
        expect(
              () => homeRemoteDatasource.addNote(
            testTitle,
            testDescription,
            testCategoryId,
            testUserId,
          ),
          throwsA(isA<Exception>()),
        );
      });

      test('response data has invalid structure', () async {
        // arrange

        when(mockQueryResult.data).thenReturn(addNoteInvalidResponse);
        when(mockQueryResult.exception).thenReturn(null);

        when(mockGraphQLClient.mutate(any))
            .thenAnswer((_) async => mockQueryResult);

        // act
        final result = await homeRemoteDatasource.addNote(
          testTitle,
          testDescription,
          testCategoryId,
          testUserId,
        );
        expect(
              result.insertNote ,
          isNull,
        );
      });

      test('handles empty title gracefully', () async {
        // arrange
        const emptyTitle = '';
        final successResponse = {
          'insert_note': {
            'returning': [
              {
                'id': 'new-note-123',
                'title': emptyTitle,
                'description': testDescription,
                'category_id': testCategoryId,
                'created_at': '2023-10-01T10:30:00.000Z',
                'user_id': testUserId,
              }
            ]
          }
        };

        when(mockQueryResult.data).thenReturn(successResponse);
        when(mockQueryResult.exception).thenReturn(null);

        when(mockGraphQLClient.mutate(any))
            .thenAnswer((_) async => mockQueryResult);

        // act
        final result = await homeRemoteDatasource.addNote(
          emptyTitle,
          testDescription,
          testCategoryId,
          testUserId,
        );

        // assert
        expect(result.insertNote?.returning?[0].title, emptyTitle);
      });

      test('handles empty description gracefully', () async {
        // arrange
        const emptyDescription = '';
        final successResponse = {
          'insert_note': {
            'returning': [
              {
                'id': 'new-note-123',
                'title': testTitle,
                'description': emptyDescription,
                'category_id': testCategoryId,
                'created_at': '2023-10-01T10:30:00.000Z',
                'user_id': testUserId,
              }
            ]
          }
        };

        when(mockQueryResult.data).thenReturn(successResponse);
        when(mockQueryResult.exception).thenReturn(null);

        when(mockGraphQLClient.mutate(any))
            .thenAnswer((_) async => mockQueryResult);

        // act
        final result = await homeRemoteDatasource.addNote(
          testTitle,
          emptyDescription,
          testCategoryId,
          testUserId,
        );

        // assert
        expect(result.insertNote?.returning?[0].description, emptyDescription);
      });

      test('handles empty user ID gracefully', () async {
        // arrange
        const emptyUserId = '';
        final successResponse = {
          'insert_note': {
            'returning': [
              {
                'id': 'new-note-123',
                'title': testTitle,
                'description': testDescription,
                'category_id': testCategoryId,
                'created_at': '2023-10-01T10:30:00.000Z',
                'user_id': emptyUserId,
              }
            ]
          }
        };

        when(mockQueryResult.data).thenReturn(successResponse);
        when(mockQueryResult.exception).thenReturn(null);

        when(mockGraphQLClient.mutate(any))
            .thenAnswer((_) async => mockQueryResult);

        // act
        final result = await homeRemoteDatasource.addNote(
          testTitle,
          testDescription,
          testCategoryId,
          emptyUserId,
        );

        // assert
        expect(result.insertNote?.returning?[0].userId, emptyUserId);
      });

      test('handles null category ID (not unspecified) gracefully', () async {
        // arrange
        const nullCategoryId = 'null'; // This is a string "null", not null value
        final successResponse = {
          'insert_note': {
            'returning': [
              {
                'id': 'new-note-123',
                'title': testTitle,
                'description': testDescription,
                'category_id': nullCategoryId,
                'created_at': '2023-10-01T10:30:00.000Z',
                'user_id': testUserId,
              }
            ]
          }
        };

        when(mockQueryResult.data).thenReturn(successResponse);
        when(mockQueryResult.exception).thenReturn(null);

        when(mockGraphQLClient.mutate(any))
            .thenAnswer((invocation) async {
          final options = invocation.positionalArguments[0] as MutationOptions;
          // Should include category_id since it's not "unspecified"
          expect(options.variables['category_id'], nullCategoryId);
          return mockQueryResult;
        });

        // act
        final result = await homeRemoteDatasource.addNote(
          testTitle,
          testDescription,
          nullCategoryId,
          testUserId,
        );

        // assert
        expect(result.insertNote?.returning?[0].categoryId, nullCategoryId);
      });

      test('returns NoteTransationResponseModel when multiple notes are inserted', () async {
        // arrange
        final multiInsertResponse = {
          'insert_note': {
            'returning': [
              {
                'id': 'new-note-123',
                'title': testTitle,
                'description': testDescription,
                'category_id': testCategoryId,
                'created_at': '2023-10-01T10:30:00.000Z',
                'user_id': testUserId,
              },
              {
                'id': 'new-note-456',
                'title': 'Note 2',
                'description': 'Description 2',
                'category_id': testCategoryId,
                'created_at': '2023-10-01T11:30:00.000Z',
                'user_id': testUserId,
              }
            ]
          }
        };

        when(mockQueryResult.data).thenReturn(multiInsertResponse);
        when(mockQueryResult.exception).thenReturn(null);

        when(mockGraphQLClient.mutate(any))
            .thenAnswer((_) async => mockQueryResult);

        // act
        final result = await homeRemoteDatasource.addNote(
          testTitle,
          testDescription,
          testCategoryId,
          testUserId,
        );

        // assert
        expect(result, isA<NoteTransationResponseModel>());
        expect(result.insertNote?.returning?.length, 2);
      });
    });
  });
}