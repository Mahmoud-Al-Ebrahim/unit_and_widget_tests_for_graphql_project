// To parse this JSON data, do
//
//     final categoryTransationResponseModel = categoryTransationResponseModelFromJson(jsonString);

import 'dart:convert';

import 'package:nhost_graphql/features/home/data/models/categories_response_model.dart';

CategoryTransationResponseModel categoryTransationResponseModelFromJson(String str) => CategoryTransationResponseModel.fromJson(json.decode(str));

String categoryTransationResponseModelToJson(CategoryTransationResponseModel data) => json.encode(data.toJson());

class CategoryTransationResponseModel {
  final InsertCategory? insertCategory;

  CategoryTransationResponseModel({
    this.insertCategory,
  });

  CategoryTransationResponseModel copyWith({
    InsertCategory? insertCategory,
  }) =>
      CategoryTransationResponseModel(
        insertCategory: insertCategory ?? this.insertCategory,
      );

  factory CategoryTransationResponseModel.fromJson(Map<String, dynamic> json) => CategoryTransationResponseModel(
    insertCategory: json["insert_category"] == null ? null : InsertCategory.fromJson(json["insert_category"]),
  );

  Map<String, dynamic> toJson() => {
    "insert_category": insertCategory?.toJson(),
  };
}

class InsertCategory {
  final List<Category>? returning;

  InsertCategory({
    this.returning,
  });

  InsertCategory copyWith({
    List<Category>? returning,
  }) =>
      InsertCategory(
        returning: returning ?? this.returning,
      );

  factory InsertCategory.fromJson(Map<String, dynamic> json) => InsertCategory(
    returning: json["returning"] == null ? null : List<Category>.from(json["returning"]!.map((x) => Category.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "returning": returning == null ? null : List<dynamic>.from(returning!.map((x) => x.toJson())),
  };
}
