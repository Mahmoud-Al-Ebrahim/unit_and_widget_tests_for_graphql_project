import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:ui' as ui;

class HelperFunctions {

  static Future<bool> lostInternetConnection() async {
    final result = await Connectivity().checkConnectivity();
    return result == ConnectivityResult.none;
  }

}
