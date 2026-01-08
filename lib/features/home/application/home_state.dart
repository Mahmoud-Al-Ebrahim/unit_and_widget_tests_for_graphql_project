import 'package:nhost_graphql/features/home/data/models/categories_response_model.dart';
import 'package:nhost_graphql/features/home/data/models/notes_response_model.dart';

import '../../../core/models/pagination_model.dart';

enum GetCategoriesStatus { initial, loading, success, failure }
enum CategoriesTransaction { initial, loading, success, failure }
enum NotesTransaction { initial, loading, success, failure }


class HomeState {
  final List<Category> categories;
  final CategoriesTransaction categoriesTransaction;
  final NotesTransaction notesTransaction;


  final Map<String, PaginationModel<Note>> notesOfCategory;

  final GetCategoriesStatus getCategoriesStatus;

  final String errorMessage;

  HomeState({
    this.categories = const [],
    this.notesOfCategory = const {
      "unspecified" : PaginationModel.init()
    },
    this.notesTransaction = NotesTransaction.initial,
    this.categoriesTransaction = CategoriesTransaction.initial,
    this.getCategoriesStatus = GetCategoriesStatus.initial,
    this.errorMessage = '',
  });

  HomeState copyWith({
    final List<Category>? categories,
    final Map<String, PaginationModel<Note>>? notesOfCategory,
    final GetCategoriesStatus? getCategoriesStatus,
    final NotesTransaction? notesTransaction,
    final CategoriesTransaction? categoriesTransaction,
    String? errorMessage,
  }) {
    return HomeState(
      categories: categories ?? this.categories,
      getCategoriesStatus: getCategoriesStatus ?? this.getCategoriesStatus,
      notesOfCategory: notesOfCategory ?? this.notesOfCategory,
      notesTransaction: notesTransaction ?? this.notesTransaction,
      errorMessage: errorMessage ?? this.errorMessage,
      categoriesTransaction: categoriesTransaction ?? this.categoriesTransaction,
    );
  }
}
