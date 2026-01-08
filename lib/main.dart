import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:nhost_graphql/core/common/constant/configuration/nhost_conf.dart';
import 'package:nhost_graphql/core/storage/prefs_repository.dart';
import 'package:nhost_graphql/graphql_with_nhost_app.dart';
import 'package:nhost_dart/nhost_dart.dart';
import 'package:nhost_flutter_graphql/nhost_flutter_graphql.dart';
import 'core/di/di_container.dart';
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Future.wait([configureDependencies()]);

  log(GetIt.I<PrefsRepository>().roles.toString());
  log(GetIt.I<PrefsRepository>().userId.toString());
  log(GetIt.I<PrefsRepository>().token.toString());


  runApp(
    NhostGraphQLProvider(
      nhostClient: GetIt.I<NhostClient>(),
      child: const GraphqlWithNhostApp(),
    )
  );
}
