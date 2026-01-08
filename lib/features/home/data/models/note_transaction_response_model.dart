// To parse this JSON data, do
//
//     final NoteTransationResponseModel = NoteTransationResponseModelFromJson(jsonString);

import 'dart:convert';

import 'package:nhost_graphql/features/home/data/models/categories_response_model.dart';

import 'notes_response_model.dart';

NoteTransationResponseModel noteTransationResponseModelFromJson(String str) => NoteTransationResponseModel.fromJson(json.decode(str));

String noteTransationResponseModelToJson(NoteTransationResponseModel data) => json.encode(data.toJson());

class NoteTransationResponseModel {
  final InsertNote? insertNote;

  NoteTransationResponseModel({
    this.insertNote,
  });

  NoteTransationResponseModel copyWith({
    InsertNote? insertNote,
  }) =>
      NoteTransationResponseModel(
        insertNote: insertNote ?? this.insertNote,
      );

  factory NoteTransationResponseModel.fromJson(Map<String, dynamic> json) => NoteTransationResponseModel(
    insertNote: json["insert_note"] == null ? null : InsertNote.fromJson(json["insert_note"]),
  );

  Map<String, dynamic> toJson() => {
    "insert_note": insertNote?.toJson(),
  };
}

class InsertNote {
  final List<Note>? returning;

  InsertNote({
    this.returning,
  });

  InsertNote copyWith({
    List<Note>? returning,
  }) =>
      InsertNote(
        returning: returning ?? this.returning,
      );

  factory InsertNote.fromJson(Map<String, dynamic> json) => InsertNote(
    returning: json["returning"] == null ? [] : List<Note>.from(json["returning"]!.map((x) => Note.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "returning": returning == null ? [] : List<dynamic>.from(returning!.map((x) => x.toJson())),
  };
}
