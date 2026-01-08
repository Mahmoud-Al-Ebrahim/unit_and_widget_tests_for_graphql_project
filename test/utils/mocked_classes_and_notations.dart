import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

@GenerateMocks(
  [GraphQLClient],
  customMocks: [
    MockSpec<GraphQLClient>(
      as: #MockedGraphQLClient,
    ),
  ],
)

@GenerateMocks(
  [QueryOptions],
  customMocks: [
    MockSpec<GraphQLClient>(
      as: #MockedQueryOptionsForQuery,
    ),
  ],
)

class MockedQueryResult extends Mock implements QueryResult {}