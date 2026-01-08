class RouterConfiguration {
  RouterConfiguration.init();

  final String kRootRoute = '/';
  final applicationRoutes = _ApplicationRoutes();

}

class _ApplicationRoutes{
  final String kLoginPage = '/LoginPage';
  final String kHomePage = '/HomePage';
  final String kImageDetails = '/ImageDetails';
  final String kRegisterPage = '/RegisterPage';
  final String kProfilePage = '/ProfilePage';
  final String kWaitingPage = '/WaitingPage';
}

