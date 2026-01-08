import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get_it/get_it.dart';
import 'package:nhost_graphql/core/models/pagination_model.dart';
import 'package:nhost_graphql/features/home/data/models/categories_response_model.dart';
import 'package:nhost_graphql/features/home/data/models/notes_response_model.dart';

import '../domain/repositories/home_repository.dart';
import 'home_state.dart';

final homeProvider = StateNotifierProvider<HomeViewmodel, HomeState>(
  (_) => HomeViewmodel(repository: GetIt.I<HomeRepository>()),
);

final notesOfCategory = Provider.family<List<Note>, String>((ref, categoryId) {
  final homeState = ref.watch(homeProvider);
  return homeState.notesOfCategory[categoryId]?.items ?? [];
});

class HomeViewmodel extends StateNotifier<HomeState> {
  final HomeRepository repository ;

  final HomeState? initialState;

  HomeViewmodel({required this.repository , this.initialState}) : super(initialState ?? HomeState()) {
    getCategories();
    getUnspecifiedNotes();
  }

  Future<void> addCategory(String title, String userId) async {
    state = state.copyWith(
      categoriesTransaction: CategoriesTransaction.loading,
    );
    try {
      final response = await repository.addCategory(title, userId);
      response.fold(
        (failure) {
          state = state.copyWith(
            errorMessage: failure.message.toString(),
            categoriesTransaction: CategoriesTransaction.failure,
          );
        },
        (categoryTransationResponse) {
          state = state.copyWith(
            categoriesTransaction: CategoriesTransaction.success,
            categories: [
              ...state.categories,
              ...(categoryTransationResponse.insertCategory!.returning ?? []),
            ],
          );
        },
      );
    } catch (e) {
      state = state.copyWith(
        errorMessage: e.toString(),
        categoriesTransaction: CategoriesTransaction.failure,
      );
    }
  }

  Future<void> editCategory(String title, String categoryId) async {
    state = state.copyWith(
      categoriesTransaction: CategoriesTransaction.loading,
    );
    try {
      final response = await repository.editCategory(categoryId, title);
      response.fold(
        (failure) {
          state = state.copyWith(
            errorMessage: failure.message.toString(),
            categoriesTransaction: CategoriesTransaction.failure,
          );
        },
        (done) {
          state = state.copyWith(
            categoriesTransaction: CategoriesTransaction.success,
            categories: state.categories.map((category) {
              if (category.id == categoryId) {
                return category.copyWith(title: title);
              }
              return category;
            }).toList(),
          );
        },
      );
    } catch (e) {
      state = state.copyWith(
        errorMessage: e.toString(),
        categoriesTransaction: CategoriesTransaction.failure,
      );
    }
  }

  Future<void> deleteCategory(String categoryId) async {
    state = state.copyWith(
      categoriesTransaction: CategoriesTransaction.loading,
    );
    try {
      final response = await repository.deleteCategory(categoryId);
      response.fold(
        (failure) {
          state = state.copyWith(
            errorMessage: failure.message.toString(),
            categoriesTransaction: CategoriesTransaction.failure,
          );
        },
        (done) {
          List<Category> categories = List.of(state.categories);
          categories.removeWhere((category) => category.id == categoryId);
          state = state.copyWith(
            categoriesTransaction: CategoriesTransaction.success,
            categories: categories,
          );
        },
      );
    } catch (e) {
      state = state.copyWith(
        errorMessage: e.toString(),
        categoriesTransaction: CategoriesTransaction.failure,
      );
    }
  }

  Future<void> getCategories() async {
    if (state.getCategoriesStatus == GetCategoriesStatus.loading ||
        state.getCategoriesStatus == GetCategoriesStatus.success) {
      return;
    }
    state = state.copyWith(getCategoriesStatus: GetCategoriesStatus.loading);
    try {
      final response = await repository.getCategories();
      response.fold(
        (failure) {
          state = state.copyWith(
            errorMessage: failure.message.toString(),
            getCategoriesStatus: GetCategoriesStatus.failure,
          );
        },
        (categoriesResponse) {
          state = state.copyWith(
            getCategoriesStatus: GetCategoriesStatus.success,
            categories: categoriesResponse.category ?? [],
          );
        },
      );
    } catch (e) {
      print(e.toString());
      state = state.copyWith(
        errorMessage: e.toString(),
        getCategoriesStatus: GetCategoriesStatus.failure,
      );
    }
  }

  Future<void> getUnspecifiedNotes({bool reset = false}) async {
    String key = "unspecified";
    if (state.notesOfCategory[key]!.isLoading) {
      return;
    }
    if (state.notesOfCategory[key]!.hasReachedMax && !reset) {
      return;
    }
    try {
      Map<String, PaginationModel<Note>> notesOfCategory = Map.of(
        state.notesOfCategory,
      );
      notesOfCategory[key] = notesOfCategory[key]!.copyWith(
        paginationStatus: PaginationStatus.loading,
      );
      state = state.copyWith(notesOfCategory: notesOfCategory);

      final response = await repository.getNotesWhichDoesNotBelongToCategory(
        reset ? 0 : notesOfCategory[key]!.page,
        kPageSize,
      );

      response.fold(
        (failure) {
          notesOfCategory = Map.of(state.notesOfCategory);
          notesOfCategory[key] = notesOfCategory[key]!.copyWith(
            paginationStatus: PaginationStatus.failure,
          );
          state = state.copyWith(
            errorMessage: failure.message.toString(),
            notesOfCategory: notesOfCategory,
          );
        },
        (notesResponse) {
          notesOfCategory = Map.of(state.notesOfCategory);
          notesOfCategory[key] = notesOfCategory[key]!.copyWith(
            paginationStatus: PaginationStatus.success,
            page: reset ? 1 : notesOfCategory[key]!.page + 1,
            items: reset
                ? (notesResponse.notes ?? [])
                : [
                    ...notesOfCategory[key]!.items,
                    ...(notesResponse.notes ?? []),
                  ],
            hasReachedMax: (notesResponse.notes?.length ?? 0) < kPageSize,
          );

          state = state.copyWith(notesOfCategory: notesOfCategory);
        },
      );
    } catch (e) {
      final Map<String, PaginationModel<Note>> notesOfCategory = Map.of(
        state.notesOfCategory,
      );
      notesOfCategory[key] = notesOfCategory[key]!.copyWith(
        paginationStatus: PaginationStatus.failure,
      );

      state = state.copyWith(
        errorMessage: e.toString(),
        notesOfCategory: notesOfCategory,
      );
    }
  }

  Future<void> getNotes({
    bool reset = false,
    required String categoryId,
  }) async {
    String key = categoryId;
    final Map<String, PaginationModel<Note>> notesOfCategory = Map.of(
      state.notesOfCategory,
    );
    if (notesOfCategory[key] == null) {
      notesOfCategory[key] = PaginationModel.init();
    }
    if (notesOfCategory[key]!.isLoading) {
      return;
    }
    if (notesOfCategory[key]!.hasReachedMax && !reset) {
      return;
    }
    try {
      notesOfCategory[key] = notesOfCategory[key]!.copyWith(
        paginationStatus: PaginationStatus.loading,
      );
      state = state.copyWith(notesOfCategory: notesOfCategory);

      final response = await repository.getNotesByCategory(
        categoryId,
        reset ? 0 : notesOfCategory[key]!.page,
        kPageSize,
      );

      response.fold(
        (failure) {
          final Map<String, PaginationModel<Note>> notesOfCategory = Map.of(
            state.notesOfCategory,
          );
          notesOfCategory[key] = notesOfCategory[key]!.copyWith(
            paginationStatus: PaginationStatus.failure,
          );
          state = state.copyWith(
            errorMessage: failure.message.toString(),
            notesOfCategory: notesOfCategory,
          );
        },
        (notesResponse) {
          final Map<String, PaginationModel<Note>> notesOfCategory = Map.of(
            state.notesOfCategory,
          );
          notesOfCategory[key] = notesOfCategory[key]!.copyWith(
            paginationStatus: PaginationStatus.success,
            page: reset ? 1 : notesOfCategory[key]!.page + 1,
            items: reset
                ? (notesResponse.notes ?? [])
                : [
                    ...notesOfCategory[key]!.items,
                    ...(notesResponse.notes ?? []),
                  ],
            hasReachedMax: (notesResponse.notes?.length ?? 0) < kPageSize,
          );

          state = state.copyWith(notesOfCategory: notesOfCategory);
        },
      );
    } catch (e) {

      final Map<String, PaginationModel<Note>> notesOfCategory = Map.of(
        state.notesOfCategory,
      );
      notesOfCategory[key] = notesOfCategory[key]!.copyWith(
        paginationStatus: PaginationStatus.failure,
      );

      state = state.copyWith(
        errorMessage: e.toString(),
        notesOfCategory: notesOfCategory,
      );
    }
  }

  Future<void> addNote(String title, String userId , String categoryId , String description) async {
    state = state.copyWith(
      notesTransaction: NotesTransaction.loading,
    );
    try {
      final response = await repository.addNote(title, description ,categoryId ,  userId);
      response.fold(
        (failure) {
          state = state.copyWith(
            errorMessage: failure.message.toString(),
            notesTransaction: NotesTransaction.failure,
          );
        },
        (noteTransactionResponse) {
          state = state.copyWith(
            notesTransaction: NotesTransaction.success,
            notesOfCategory: state.notesOfCategory.map(( k , v ){
              if(k == categoryId){
                return MapEntry(k, v.copyWith(
                  items: [...v.items , ...(noteTransactionResponse.insertNote?.returning ?? [])]
                ));
              }
              return MapEntry(k, v);
            }),
          );
        },
      );
    } catch (e) {
      state = state.copyWith(
        errorMessage: e.toString(),
        notesTransaction: NotesTransaction.failure,
      );
    }
  }

  Future<void> editNote(String title, String categoryId , String noteId , String description) async {

    String key = categoryId;

    state = state.copyWith(
      notesTransaction: NotesTransaction.loading,
    );
    try {
      final response = await repository.editNote(noteId, title , description);
      response.fold(
        (failure) {
          state = state.copyWith(
            errorMessage: failure.message.toString(),
            notesTransaction: NotesTransaction.failure,
          );
        },
        (done) {
          state = state.copyWith(
            notesTransaction: NotesTransaction.success,
            notesOfCategory: state.notesOfCategory.map((k ,  v) {
              if (k == categoryId) {
                return MapEntry(k, v.copyWith(
                  items: v.items.map((note){
                    if(note.id == noteId){
                      return note.copyWith(
                        title: title,
                        description: description
                      );
                    }
                    return note;
                  }).toList()
                ));
              }
              return MapEntry(k, v);
            })
          );
        },
      );
    } catch (e) {
      state = state.copyWith(
        errorMessage: e.toString(),
        notesTransaction: NotesTransaction.failure,
      );
    }
  }

  Future<void> deleteNote(String categoryId, String noteId) async {
    String key = categoryId;
    state = state.copyWith(notesTransaction: NotesTransaction.loading);
    try {
      final response = await repository.deleteNote(noteId);
      response.fold(
        (failure) {
          state = state.copyWith(
            errorMessage: failure.message.toString(),
            notesTransaction: NotesTransaction.failure,
          );
        },
        (done) {
          List<Note> notes = List.of(state.notesOfCategory[key]!.items);
          notes.removeWhere((note) => note.id == noteId);
          state = state.copyWith(
            notesTransaction: NotesTransaction.success,
            notesOfCategory: state.notesOfCategory.map((k, v) {
              return MapEntry(key, key == k ? v.copyWith(items: notes) : v);
            }),
          );
        },
      );
    } catch (e) {
      state = state.copyWith(
        errorMessage: e.toString(),
        categoriesTransaction: CategoriesTransaction.failure,
      );
    }
  }
}
