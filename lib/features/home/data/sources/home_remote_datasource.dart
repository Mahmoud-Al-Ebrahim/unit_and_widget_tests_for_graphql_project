import 'dart:developer';

import 'package:nhost_graphql/features/home/data/models/categories_response_model.dart';
import 'package:nhost_graphql/features/home/data/models/category_transaction_response_model.dart';
import 'package:nhost_graphql/features/home/data/models/notes_response_model.dart';
import 'package:injectable/injectable.dart';
import 'package:graphql_flutter/graphql_flutter.dart';

import '../models/note_transaction_response_model.dart';

@injectable
class HomeRemoteDatasource {

  final GraphQLClient graphqlClient;

  HomeRemoteDatasource({required this.graphqlClient});

  Future<CategoriesResponseModel> getCategories() async {
    const query = r''' query getCategories {
  category {
    id
    title
    user_id
    created_at
  }
} ''';

    final response = await graphqlClient.query(
      QueryOptions(document: gql(query)),
    );
    log(response.exception.toString());
    log(response.data.toString());

    // Add null check
    if (response.data == null || response.exception != null) {
      throw Exception('Failed to fetch categories: ${response.exception}');
    }

    return CategoriesResponseModel.fromJson(response.data!);
  }

  Future<bool> editCategory(String categoryId, String title) async {
    const query =
        """ mutation updateCategory(\$title: String, \$category_id: uuid) {
  update_category(_set: {title: \$title}, where: {id: {_eq: \$category_id}}){
    returning{
      id
    }
  }
} """;

    final QueryResult response = await graphqlClient.mutate(
      MutationOptions(
        document: gql(query),
        variables: {"title": title, "category_id": categoryId},
      ),
    );
    log(response.exception.toString());
    log(response.data.toString());

    if (response.data == null || response.exception != null) {
      throw Exception('Failed to edit category: ${response.exception}');
    }

    return true;
  }

  Future<bool> deleteCategory(String categoryId) async {
    const query = r''' mutation DeleteCategory($category_id: uuid) {
  delete_category(where: {id: {_eq: $category_id}}){
    returning {
      id
    }
  }
} ''';

    final QueryResult response = await graphqlClient.mutate(
      MutationOptions(
        document: gql(query),
        variables: {"category_id": categoryId},
      ),
    );
    log(response.exception.toString());
    log(response.data.toString());

    if (response.data == null || response.exception != null) {
      throw Exception('Failed to delete category: ${response.exception}');
    }

    return true;
  }

  Future<CategoryTransationResponseModel> addCategory(
    String title,
    String userId,
  ) async {
    const query = r''' mutation MyQuery($title: String, $user_id: uuid) {
  insert_category(objects: {title: $title, user_id: $user_id}){
    returning {
      id
			title
			created_at
			user_id
    }
}
} ''';

    final QueryResult response = await graphqlClient.mutate(
      MutationOptions(
        document: gql(query),
        variables: {"title": title, "user_id": userId},
      ),
    );
    log(response.exception.toString());
    log(response.data.toString());

    if (response.data == null || response.exception != null) {
      throw Exception('Failed to add category: ${response.exception}');
    }

    return CategoryTransationResponseModel.fromJson(response.data!);
  }

  Future<NotesResponseModel> getNotesByCategory(
    String categoryId,
    int page,
    int limit,
  ) async {
    const query =
        r''' query getNotesByCategory($page: Int,  $limit: Int , $category_id: uuid,) {
  note(limit: $limit, offset: $page, where: {category_id: {_eq: $category_id}}, order_by: {created_at: desc}) {
    id
    title
    user_id
    description
    created_at
    category_id
  }
} ''';

    final QueryResult response = await graphqlClient.query(
      QueryOptions(
        document: gql(query),
        variables: {"page": page, "limit": limit, "category_id": categoryId},
      ),
    );

    if (response.data == null || response.exception != null) {
      throw Exception('Failed to get notes by category: ${response.exception}');
    }

    return NotesResponseModel.fromJson(response.data!);
  }

  Future<NotesResponseModel> getNotesWhichDoesNotBelongToCategory(
    int page,
    int limit,
  ) async {
    const query = r''' query MyQuery($page: Int, $limit: Int) {
  note(offset: $page, limit: $limit, where: {category_id: {_is_null: true}}) {
    id
    title
    user_id
    description
    created_at
    category_id
  }
}
 ''';

    final QueryResult response = await graphqlClient.query(
      QueryOptions(
        document: gql(query),
        variables: {"page": page, "limit": limit},fetchPolicy: FetchPolicy.cacheAndNetwork
      ),
    );
    log(response.data.toString());
    log(response.exception.toString());

    if (response.data == null || response.exception != null) {
      throw Exception('Failed to get notes which does not belong to category: ${response.exception}');
    }

    return NotesResponseModel.fromJson(response.data!);
  }

  Future<bool> editNote(String noteId, String title, String description) async {
    const query =
        r''' mutation updateNote($title: String, $description: String , $note_id: uuid) {
  update_note(_set: {title: $title , description: $description}, where: {id: {_eq: $note_id}}){
    returning{
      id
    }
  }
} ''';

    final QueryResult response = await graphqlClient.mutate(
      MutationOptions(
        document: gql(query),
        variables: {
          "title": title,
          "description": description,
          "note_id": noteId,
        },
      ),
    );
    log(response.exception.toString());
    log(response.data.toString());

    if (response.data == null || response.exception != null) {
      throw Exception('Failed to edit note: ${response.exception}');
    }

    return true;
  }

  Future<bool> deleteNote(String noteId) async {
    const query = r''' mutation DeleteNote($note_id: uuid) {
  delete_note(where: {id: {_eq: $note_id}}){
    returning {
      id
    }
  }
} ''';

    final QueryResult response = await graphqlClient.mutate(
      MutationOptions(document: gql(query), variables: {"note_id": noteId}),
    );
    log(response.exception.toString());
    log(response.data.toString());

    if (response.data == null || response.exception != null) {
      throw Exception('Failed to delete note: ${response.exception}');
    }

    return true;
  }

  Future<NoteTransationResponseModel> addNote(
    String title,
    String description,
    String categoryId,
    String userId,
  ) async {
    String param = categoryId == "unspecified" ? "" : ",\$category_id: uuid";
    String value = categoryId == "unspecified"
        ? ""
        : ", category_id: \$category_id";
    String query =
        """ mutation MyQuery(
    \$title: String, 
    \$description: String, 
    \$user_id: uuid $param
    ) {
  insert_note(objects: {title: \$title, user_id: \$user_id  $value, description: \$description}){
    returning {
      id
			title
			description
			category_id
			created_at
			user_id
    }
}
} """;

    Map<String, dynamic> variables = {
      "title": title,
      "user_id": userId,
      "description": description,
      "category_id": categoryId,
    };
    if (param.isEmpty) {
      variables.remove("category_id");
    }

    final QueryResult response = await graphqlClient.mutate(
      MutationOptions(document: gql(query), variables: variables),
    );
    log(response.exception.toString());
    log(response.data.toString());

    if (response.data == null || response.exception != null) {
      throw Exception('Failed to add note: ${response.exception}');
    }

    return NoteTransationResponseModel.fromJson(response.data!);
  }
}
