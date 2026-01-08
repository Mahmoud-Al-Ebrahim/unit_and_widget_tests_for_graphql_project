// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:get_it/get_it.dart' as _i174;
import 'package:graphql_flutter/graphql_flutter.dart' as _i128;
import 'package:injectable/injectable.dart' as _i526;
import 'package:logger/logger.dart' as _i974;
import 'package:nhost_dart/nhost_dart.dart' as _i395;
import 'package:shared_preferences/shared_preferences.dart' as _i460;

import '../../features/auth/data/repositories/auth_repository_impl.dart'
    as _i153;
import '../../features/auth/data/sources/auth_remote_datasource.dart' as _i779;
import '../../features/auth/domain/repositories/auth_repository.dart' as _i787;
import '../../features/home/data/repositories/home_repository_impl.dart'
    as _i76;
import '../../features/home/data/sources/home_remote_datasource.dart' as _i230;
import '../../features/home/domain/repositories/home_repository.dart' as _i0;
import '../storage/prefs_repository.dart' as _i866;
import 'di_container.dart' as _i198;

// initializes the registration of main-scope dependencies inside of GetIt
Future<_i174.GetIt> $initGetIt(
  _i174.GetIt getIt, {
  String? environment,
  _i526.EnvironmentFilter? environmentFilter,
}) async {
  final gh = _i526.GetItHelper(getIt, environment, environmentFilter);
  final appModule = _$AppModule();
  gh.singleton<_i974.Logger>(() => appModule.logger);
  await gh.singletonAsync<_i460.SharedPreferences>(
    () => appModule.sharedPreferences,
    preResolve: true,
  );
  await gh.singletonAsync<_i866.PrefsRepository>(
    () => appModule.prefsRepository,
    preResolve: true,
  );
  gh.singleton<_i395.AuthStore>(() => appModule.getMyAuthStore);
  gh.singleton<_i395.NhostClient>(() => appModule.nHostClientInstance);
  gh.singleton<_i128.GraphQLClient>(() => appModule.graphqlClientInstance);
  gh.factory<_i230.HomeRemoteDatasource>(
    () => _i230.HomeRemoteDatasource(graphqlClient: gh<_i128.GraphQLClient>()),
  );
  gh.lazySingleton<_i0.HomeRepository>(
    () => _i76.HomeRepositoryImpl(gh<_i230.HomeRemoteDatasource>()),
  );
  gh.factory<_i779.AuthRemoteDataSource>(
    () => _i779.AuthRemoteDataSource(client: gh<_i395.NhostClient>()),
  );
  gh.lazySingleton<_i787.AuthRepository>(
    () => _i153.AuthRepositoryImpl(gh<_i779.AuthRemoteDataSource>()),
  );
  return getIt;
}

class _$AppModule extends _i198.AppModule {}
