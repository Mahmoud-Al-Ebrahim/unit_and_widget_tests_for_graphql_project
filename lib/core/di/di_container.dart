import 'package:get_it/get_it.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:injectable/injectable.dart';
import 'package:logger/logger.dart';
import 'package:nhost_dart/nhost_dart.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../my_auth_store.dart';
import '../common/constant/configuration/nhost_conf.dart';
import '../storage/prefs_repository.dart';
import '../storage/prefs_repository_impl.dart';
import 'di_container.config.dart';

final GetIt _getIt = GetIt.I;

@InjectableInit(
  initializerName: r'$initGetIt',
  preferRelativeImports: true,
  asExtension: false,
)
Future<GetIt> configureDependencies() async => $initGetIt(_getIt);

@module
abstract class AppModule {
  @singleton
  Logger get logger => Logger();

  @preResolve
  @singleton
  Future<SharedPreferences> get sharedPreferences =>
      SharedPreferences.getInstance();

  @preResolve
  @singleton
  Future<PrefsRepository> get prefsRepository async {
    SharedPreferences prefs = await sharedPreferences;
    return PrefsRepositoryImpl(prefs) as PrefsRepository;
  }

  @singleton
  AuthStore get getMyAuthStore => MyAuthStore();

  @singleton
  NhostClient get nHostClientInstance => NhostClient(
    subdomain: Subdomain(
      subdomain: NhostConf.subdomain,
      region: NhostConf.region,
    ),
  //  authStore: getMyAuthStore,
    // serviceUrls: ServiceUrls(
    //   authUrl: '',
    //   graphqlUrl: '',
    //   storageUrl: storageUrl,
    //   functionsUrl: functionsUrl,
    // ),
  );

  @singleton
  GraphQLClient get graphqlClientInstance =>
      createNhostGraphQLClient(nHostClientInstance);
}
