import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routes/router.dart';
class AlreadyHaveAccount extends StatelessWidget {
  const AlreadyHaveAccount({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: MediaQuery.of(context).size.height * 0.02),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            "Already have account?",
            style: TextStyle(
              fontSize: 14,
              color: Colors.black.withValues(alpha: 0.6),
            ),
          ),
          InkWell(
            onTap: () {
              context.pushReplacement(GRouter.config.applicationRoutes.kLoginPage);
            },
            child: Text(
              "Login",
              style: TextStyle(fontSize: 14, color: Colors.purple.shade200),
            ),
          ),
        ],
      ),
    );
  }
}
