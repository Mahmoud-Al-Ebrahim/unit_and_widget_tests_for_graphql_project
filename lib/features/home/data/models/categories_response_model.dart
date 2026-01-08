// To parse this JSON data, do
//
//     final categoriesResponseModel = categoriesResponseModelFromJson(jsonString);

import 'dart:convert';

CategoriesResponseModel categoriesResponseModelFromJson(String str) => CategoriesResponseModel.fromJson(json.decode(str));

String categoriesResponseModelToJson(CategoriesResponseModel data) => json.encode(data.toJson());

class CategoriesResponseModel {

  final List<Category>? category;

  CategoriesResponseModel({
    this.category,
  });

  CategoriesResponseModel copyWith({
    List<Category>? category,
  }) =>
      CategoriesResponseModel(
        category: category ?? this.category,
      );

  factory CategoriesResponseModel.fromJson(Map<String, dynamic> json) => CategoriesResponseModel(
    category: json["category"] == null ? null : List<Category>.from(json["category"]!.map((x) => Category.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "category": category == null ? null : List<dynamic>.from(category!.map((x) => x.toJson())),
  };

}

class Data {
  final List<Category>? category;

  Data({
    this.category,
  });

  Data copyWith({
    List<Category>? category,
  }) =>
      Data(
        category: category ?? this.category,
      );

  factory Data.fromJson(Map<String, dynamic> json) => Data(
    category: json["category"] == null ? [] : List<Category>.from(json["category"]!.map((x) => Category.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "category": category == null ? [] : List<dynamic>.from(category!.map((x) => x.toJson())),
  };
}

class Category {
  final String? id;
  final String? title;
  final DateTime? createdAt;
  final String? userId;

  Category({
    this.id,
    this.title,
    this.createdAt,
    this.userId,
  });

  Category copyWith({
    String? id,
    String? title,
    DateTime? createdAt,
    String? userId,
  }) =>
      Category(
        id: id ?? this.id,
        title: title ?? this.title,
        createdAt: createdAt ?? this.createdAt,
        userId: userId ?? this.userId,
      );

  factory Category.fromJson(Map<String, dynamic> json) => Category(
    id: json["id"],
    title: json["title"],
    createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
    userId: json["user_id"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "title": title,
    "created_at": createdAt,
    "user_id": userId,
  };
}
