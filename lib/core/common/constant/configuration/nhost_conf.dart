extension ScopeApi on String {
  String get _api => 'api';

  String get authScope => '$_api/auth/$this';

}

abstract class MasterEndPoints {

  ///! ----< auth scope >----
  static final loginEP = 'login'.authScope;
  static final registerEP = 'register'.authScope;


}

abstract class NhostConf {
  static String get graphQLEndPoint => _graphQLEndPoint;
  static String get subdomain => _subdomain;
  static String get region => _region;


  static final String _graphQLEndPoint = 'https://gfvqvmkgmfvqtuojaipg.hasura.eu-central-1.nhost.run/v1/graphql';
  static final String _subdomain = "gfvqvmkgmfvqtuojaipg";
  static final String _region = "eu-central-1";
}
