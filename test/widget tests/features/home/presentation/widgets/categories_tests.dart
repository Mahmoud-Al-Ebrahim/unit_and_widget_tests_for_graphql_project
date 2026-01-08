import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:nhost_graphql/core/error/failures.dart';
import 'package:nhost_graphql/features/home/application/home_state.dart';
import 'package:nhost_graphql/features/home/application/home_viewmodel.dart';
import 'package:nhost_graphql/features/home/data/models/categories_response_model.dart';
import 'package:nhost_graphql/features/home/domain/repositories/home_repository.dart';
import '../../../../widget_keys.dart';
import 'categories_tests.mocks.dart';
import 'categories_widget.dart';

@GenerateMocks(
  [HomeRepository],
  customMocks: [
    MockSpec<HomeRepository>(as: #MockedHomeRepository),
  ],
)
Widget buildWidget(HomeState state, HomeRepository repository) {
  return UncontrolledProviderScope(
    container: ProviderContainer(
      overrides: [
        homeProvider.overrideWith(
          (ref) => HomeViewmodel(initialState: state, repository: repository),
        ),
      ],
    ),
    child: MaterialApp(home: Scaffold(body: CategoriesWidget())),
  );
}

void main() async {
  late MockHomeRepository mockedHomeRepository;
  setUp(() {
    mockedHomeRepository = MockHomeRepository();
  });


  group('CategoriesWidget', () {
    testWidgets('shows loading indicator when loading and categories empty', (
      WidgetTester tester,
    ) async {
      // Arrange
      final HomeState state = HomeState(
        getCategoriesStatus: GetCategoriesStatus.initial,
      );
      when(mockedHomeRepository.getCategories()).thenAnswer(
            (_) async => Right(
          CategoriesResponseModel(
            category: [],
          ),
        ),
      );
      // Act
      await tester.pumpWidget(buildWidget(state, mockedHomeRepository));
      // Assert
      expect(
        find.byKey(Key(WidgetsKey.getCategoriesLoadingKey)),
        findsOneWidget,
      );
    });

    testWidgets('shows categories when success', (
      WidgetTester tester,
    ) async {
      // Arrange
      final HomeState state = HomeState(
        getCategoriesStatus: GetCategoriesStatus.initial,
      );

      when(mockedHomeRepository.getCategories()).thenAnswer(
            (_) async => Right(
          CategoriesResponseModel(
            category: [
              Category(id: '1', title: 'Work'),
              Category(id: '2', title: 'Personal'),
            ],
          ),
        ),
      );

      // Act
      await tester.pumpWidget(buildWidget(state, mockedHomeRepository));
      await tester.pump();
      // Assert

      expect(find.text('Work'), findsOneWidget);
      expect(find.text('Personal'), findsOneWidget);
      expect(find.text('unspecified'), findsOneWidget);
      expect(
        find.byType(ListView),
        findsOneWidget,
      );
    });

    testWidgets('shows failure text when failure ', (
        WidgetTester tester,
        ) async {
      // Arrange
      final HomeState state = HomeState(
        getCategoriesStatus: GetCategoriesStatus.initial,
      );

      when(mockedHomeRepository.getCategories()).thenAnswer(
            (_) async => Left(
              OperationFailedFailure(message: 'Something went wrong')
        ),
      );

      // Act
      await tester.pumpWidget(buildWidget(state, mockedHomeRepository));
      await tester.pump();
      // Assert
      expect(find.text('Something went wrong'), findsOneWidget);
    });

  });
}
