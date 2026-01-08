// To parse this JSON data, do
//
//     final categoriesResponseModel = categoriesResponseModelFromJson(jsonString);

import 'dart:convert';

NotesResponseModel notesResponseModelFromJson(String str) => NotesResponseModel.fromJson(json.decode(str));

String notesResponseModelToJson(NotesResponseModel data) => json.encode(data.toJson());

class NotesResponseModel {
  final List<Note>? notes;

  NotesResponseModel({
    this.notes,
  });

  NotesResponseModel copyWith({
    List<Note>? notes,
  }) =>
      NotesResponseModel(
        notes: notes ?? this.notes,
      );

  factory NotesResponseModel.fromJson(Map<String, dynamic> json) => NotesResponseModel(
    notes: json["note"] == null ? null : List<Note>.from(json["note"]!.map((x) => Note.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "note": notes == null ? [] : List<dynamic>.from(notes!.map((x) => x.toJson())),
  };
}

class Data {
  final List<Note>? notes;

  Data({
    this.notes,
  });

  Data copyWith({
    List<Note>? notes,
  }) =>
      Data(
        notes: notes ?? this.notes,
      );

  factory Data.fromJson(Map<String, dynamic> json) => Data(
    notes: json["note"] == null ? [] : List<Note>.from(json["note"]!.map((x) => Note.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "note": notes == null ? [] : List<dynamic>.from(notes!.map((x) => x.toJson())),
  };
}

class Note {
  final String? id;
  final String? title;
  final DateTime? createdAt;
  final String? userId;
  final String? description;
  final String? categoryId;

  Note({
    this.id,
    this.title,
    this.createdAt,
    this.userId,
    this.description,
    this.categoryId
  });

  Note copyWith({
    String? id,
    String? title,
    DateTime? createdAt,
    String? userId,
    String? description,
    String? categoryId,
  }) =>
      Note(
        id: id ?? this.id,
        title: title ?? this.title,
        createdAt: createdAt ?? this.createdAt,
        userId: userId ?? this.userId,
        categoryId: categoryId ?? this.categoryId,
        description: description ?? this.description,
      );

  factory Note.fromJson(Map<String, dynamic> json) => Note(
    id: json["id"],
    title: json["title"],
    createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
    userId: json["user_id"],
    description: json["description"],
    categoryId: json["category_id"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "title": title,
    "created_at": createdAt,
    "user_id": userId,
    "category_id": categoryId,
    "description": description,
  };
}
