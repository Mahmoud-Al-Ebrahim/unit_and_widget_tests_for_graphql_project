import 'package:flutter/material.dart';


abstract class PrefsRepository {
  String? get auth;
  String? get token;
  String? get email;
  String? get userId;
  List<String>? get roles;


  Future<void> setAuth(String auth);
  Future<bool> setToken(String token);
  Future<bool> setEmail(String email);
  Future<bool> setUserId(String userId);
  Future<bool> addRole(String role);


  Future<bool> clearUser();
  Future<bool> removeToken();
  Future<void> removeAuth();



}
