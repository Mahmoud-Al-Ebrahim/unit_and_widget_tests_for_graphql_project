import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:nhost_graphql/main.dart';
import 'package:nhost_dart/nhost_dart.dart';

import '../../../../core/routes/router.dart';
import '../widgets/auth_button.dart';

class WaitingPage extends StatefulWidget {
  const WaitingPage({super.key, required this.email});

  final String email;

  @override
  State<WaitingPage> createState() => _WaitingPageState();
}

class _WaitingPageState extends State<WaitingPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          children: [
            Text("Please Go to you mail box and verify your email to continue"),
            Text("Don't you find it? "),

            AuthButton(
              text: "Resend",
              onTapFunction: () {
                GetIt.I<NhostClient>().auth.sendVerificationEmail(email: widget.email);
              },
            ),
            AuthButton(
              text: "Back To Login",
              onTapFunction: () {
                context.go(GRouter.config.applicationRoutes.kLoginPage);
              },
            ),
          ],
        ),
      ),
    );
  }
}
