import 'dart:developer';

import 'package:dartz/dartz.dart';
import 'package:nhost_graphql/core/error/failures.dart';
import 'package:nhost_graphql/features/home/data/models/categories_response_model.dart';
import 'package:nhost_graphql/features/home/data/models/category_transaction_response_model.dart';
import 'package:nhost_graphql/features/home/data/models/notes_response_model.dart';
import 'package:injectable/injectable.dart';
import '../../domain/repositories/home_repository.dart';
import '../models/note_transaction_response_model.dart';
import '../sources/home_remote_datasource.dart';

@LazySingleton(as: HomeRepository)
class HomeRepositoryImpl extends HomeRepository {
  final HomeRemoteDatasource homeRemoteDatasource;

  HomeRepositoryImpl(this.homeRemoteDatasource);

  @override
  Future<Either<Failure, CategoriesResponseModel>> getCategories() async {
    try {
      final response = await homeRemoteDatasource.getCategories();
      return Right(response);
    } catch (e) {
      log(e.toString());
      return Left(OperationFailedFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, NotesResponseModel>> getNotesByCategory(
    String categoryId,
    int page,
    int limit,
  ) async {
    try {
      final response = await homeRemoteDatasource.getNotesByCategory(
        categoryId,
        page,
        limit,
      );
      return Right(response);
    } catch (e) {
      log(e.toString());
      return Left(OperationFailedFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, NotesResponseModel>>
  getNotesWhichDoesNotBelongToCategory(int page, int limit) async {
    try {
      final response = await homeRemoteDatasource
          .getNotesWhichDoesNotBelongToCategory(page, limit);
      return Right(response);
    } catch (e) {
      log(e.toString());
      return Left(OperationFailedFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, CategoryTransationResponseModel>> addCategory(
    String title,
    String userId,
  ) async {
    try {
      final response = await homeRemoteDatasource.addCategory(title, userId);
      return Right(response);
    } catch (e) {
      log(e.toString());
      return Left(OperationFailedFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> deleteCategory(String categoryId) async {
    try {
      final response = await homeRemoteDatasource.deleteCategory(categoryId);
      return Right(response);
    } catch (e) {
      log(e.toString());
      return Left(OperationFailedFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> editCategory(
    String categoryId,
    String title,
  ) async {
    try {
      final response = await homeRemoteDatasource.editCategory(
        categoryId,
        title,
      );
      return Right(response);
    } catch (e) {
      log(e.toString());
      return Left(OperationFailedFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, NoteTransationResponseModel>> addNote(
    String title,
    String description,
    String categoryId,
    String userId,
  ) async{
    try {
      final response = await homeRemoteDatasource.addNote(title , description , categoryId , userId);
      return Right(response);
    } catch (e) {
      log(e.toString());
      return Left(OperationFailedFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> deleteNote(String noteId) async{
    try {
      final response = await homeRemoteDatasource.deleteNote(noteId);
      return Right(response);
    } catch (e) {
      log(e.toString());
      return Left(OperationFailedFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> editNote(
    String noteId,
    String title,
    String description,
  ) async{
    try {
      final response = await homeRemoteDatasource.editNote(noteId , title , description);
      return Right(response);
    } catch (e) {
      log(e.toString());
      return Left(OperationFailedFailure(message: e.toString()));
    }
  }
}
