// To parse this JSON data, do
//
//     final authResponseModel = authResponseModelFromJson(jsonString);

import 'dart:convert';

AuthResponseModel authResponseModelFromJson(String str) => AuthResponseModel.fromJson(json.decode(str));

String authResponseModelToJson(AuthResponseModel data) => json.encode(data.toJson());

class AuthResponseModel {
  final String? token;
  final User? user;

  AuthResponseModel({
    this.token,
    this.user,
  });

  AuthResponseModel copyWith({
    String? token,
    User? user,
  }) =>
      AuthResponseModel(
        token: token ?? this.token,
        user: user ?? this.user,
      );

  factory AuthResponseModel.fromJson(Map<String, dynamic> json) => AuthResponseModel(
    token: json["token"],
    user: json["user"] == null ? null : User.fromJson(json["user"]),
  );

  Map<String, dynamic> toJson() => {
    "token": token,
    "user": user?.toJson(),
  };
}

class User {
  final String? id;
  final String? username;
  final String? email;
  final String? password;

  User({
    this.id,
    this.username,
    this.email,
    this.password,
  });

  User copyWith({
    String? id,
    String? username,
    String? email,
    String? password,
    int? age,
  }) =>
      User(
        id: id ?? this.id,
        username: username ?? this.username,
        email: email ?? this.email,
        password: password ?? this.password,
      );

  factory User.fromJson(Map<String, dynamic> json) => User(
    id: json["id"],
    username: json["username"],
    email: json["email"],
    password: json["password"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "username": username,
    "password": password,
    "email": email,
  };
}
