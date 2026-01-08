import 'package:dartz/dartz.dart';
import 'package:nhost_graphql/features/home/data/models/categories_response_model.dart';
import '../../../../core/error/failures.dart';
import '../../data/models/category_transaction_response_model.dart';
import '../../data/models/note_transaction_response_model.dart';
import '../../data/models/notes_response_model.dart';

abstract class HomeRepository {
  Future<Either<Failure, CategoriesResponseModel>> getCategories();
  Future<Either<Failure, CategoryTransationResponseModel>> addCategory(
    String title , String userId
  );

  Future<Either<Failure, bool>> deleteCategory(
      String categoryId
      );

  Future<Either<Failure, bool>> editCategory(
      String categoryId , String title
      );
  Future<Either<Failure, NotesResponseModel>> getNotesByCategory(
    String categoryId, int page , int limit
  );

  Future<Either<Failure, NotesResponseModel>> getNotesWhichDoesNotBelongToCategory(
       int page , int limit
      );

  Future<Either<Failure, NoteTransationResponseModel>> addNote(
      String title , String description , String categoryId , String userId
      );

  Future<Either<Failure, bool>> deleteNote(
      String noteId
      );

  Future<Either<Failure, bool>> editNote(
      String noteId , String title , String description
      );

}
