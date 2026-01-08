
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:nhost_graphql/core/routes/router.dart';
import 'package:nhost_graphql/core/storage/prefs_repository.dart';
import 'package:nhost_graphql/main.dart';
import 'package:nhost_flutter_graphql/nhost_flutter_graphql.dart';


class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {

  final NhostClient client = GetIt.I<NhostClient>();

  @override
  void initState() {
    super.initState();

    Future.delayed(Duration(seconds: 2) , (){
      navigateAccordingToUserAuthStatus();
    });

  }

  navigateAccordingToUserAuthStatus() async{
    final auth = NhostAuthProvider.of(context)!;

    if(AuthenticationState.signedIn != auth.authenticationState && GetIt.I<PrefsRepository>().userId == null){
      context.go(GRouter.config.applicationRoutes.kLoginPage);
      return;
    }else if(AuthenticationState.signedIn != auth.authenticationState){
      await client.auth.signInWithStoredCredentials();
      if(mounted) {
        context.go(GRouter.config.applicationRoutes.kHomePage);
      }
      return ;
    }
    context.go(GRouter.config.applicationRoutes.kHomePage);
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: FlutterLogo(
          size: 100,
        ),
      ),
    );
  }
}
