import 'package:flutter/material.dart';
import 'package:nhost_graphql/core/routes/router.dart';
import 'package:go_router/go_router.dart';

class DonotHaveAccount extends StatelessWidget {
  const DonotHaveAccount({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: MediaQuery.of(context).size.height * 0.02),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            "Don't have account?",
            style: TextStyle(
              fontSize: 14,
              color: Colors.black.withValues(alpha: 0.6),
            ),
          ),
          InkWell(
            onTap: () {
              context.push(GRouter.config.applicationRoutes.kRegisterPage);
            },
            child: Text(
              "Register",
              style: TextStyle(fontSize: 14, color: Colors.purple.shade200),
            ),
          ),
        ],
      ),
    );
  }
}
