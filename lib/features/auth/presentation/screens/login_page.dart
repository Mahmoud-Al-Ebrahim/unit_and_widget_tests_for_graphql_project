import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nhost_graphql/core/routes/router.dart';
import 'package:nhost_graphql/features/app/widgets/custom_text_input.dart';
import 'package:nhost_graphql/features/auth/application/auth_state.dart';
import 'package:nhost_graphql/features/auth/application/auth_viewmodel.dart';

import '../../../../core/common/helper/helper_functions.dart';
import '../../../../core/common/helper/show_message.dart';
import '../widgets/auth_button.dart';

import '../widgets/donot_have_account.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  late TextEditingController _emailController;
  late TextEditingController _passwordController;

  final GlobalKey<FormState> formKey = GlobalKey();

  final ValueNotifier<bool> fieldsFilledCorrectly = ValueNotifier(false);

  final pattern =
      r"(?:[a-z0-9!#$%&'*+/=?^_`{|}~-]+(?:\.[a-z0-9!#$%&'"
      r'*+/=?^_`{|}~-]+)*|"(?:[\x01-\x08\x0b\x0c\x0e-\x1f\x21\x23-\x5b\x5d-'
      r'\x7f]|\\[\x01-\x09\x0b\x0c\x0e-\x7f])*")@(?:(?:[a-z0-9](?:[a-z0-9-]*'
      r'[a-z0-9])?\.)+[a-z0-9](?:[a-z0-9-]*[a-z0-9])?|\[(?:(?:(2(5[0-5]|[0-4]'
      r'[0-9])|1[0-9][0-9]|[1-9]?[0-9]))\.){3}(?:(2(5[0-5]|[0-4][0-9])|1[0-9]'
      r'[0-9]|[1-9]?[0-9])|[a-z0-9-]*[a-z0-9]:(?:[\x01-\x08\x0b\x0c\x0e-\x1f\'
      r'x21-\x5a\x53-\x7f]|\\[\x01-\x09\x0b\x0c\x0e-\x7f])+)\])';
  late final RegExp regex;

  @override
  void initState() {
    regex = RegExp(pattern);
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
    super.initState();
  }



  @override
  void dispose() {
    _passwordController.dispose();
    _emailController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.of(context).size;

    ref.listen<AuthState>(
      authProvider,
          (previous, next) {
        if (previous?.authStatus != next.authStatus){
          if (next.authStatus == AuthStatus.success) {
            // Navigate to home when login succeeds
            context.go(GRouter.config.applicationRoutes.kHomePage);
          }
        }
      },
    );

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.only(
            left: size.width * 0.07,
            right: size.width * 0.07,
            top: size.height * 0.03,
          ),
          child: SingleChildScrollView(
            child: Column(
              children: [
                SizedBox(height: (size.height * 0.1)),
                Container(
                  padding: EdgeInsets.symmetric(vertical: 30, horizontal: 15),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        offset: Offset(0, 2),
                        blurRadius: 8,
                        spreadRadius: 0,
                        color: Colors.black.withOpacity(0.04),
                      ),
                    ],
                  ),
                  child: Form(
                    key: formKey,
                    child: Column(
                      children: [
                        CustomTextInput(
                          iconUrl: 'assets/auth_icons/phone.svg',
                          controller: _emailController,
                          textInputType: TextInputType.emailAddress,
                          labelText: "E-Mail",
                          onChanged: (String text) {
                            checkIfAllFieldFilledCorrectly();
                          },
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return "E-Mail must not be empty";
                            }
                            if (!regex.hasMatch(value)) {
                              return "E-Mail is invalid";
                            }
                            return null;
                          },
                        ),
                        CustomTextInput(
                          iconUrl: 'assets/auth_icons/password_icon.svg',
                          controller: _passwordController,
                          textInputType: TextInputType.visiblePassword,
                          labelText: "Password",
                          onChanged: (String text) {
                            checkIfAllFieldFilledCorrectly();
                          },
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return "Password must not be empty";
                            }
                            if (value.length < 6 || value.length > 12) {
                              return "Password length is between 6 and 12 characters";
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: (size.height * 0.1)),
                Consumer(
                  builder: (context, ref, child) {
                    final authState = ref.watch(authProvider);
                    if (authState.authStatus == AuthStatus.loading) {
                      return const Center(
                        child: CircularProgressIndicator.adaptive(),
                      );
                    }
                    return Column(
                      children: [
                    if (authState.authStatus == AuthStatus.failure) ...{
                      Center(child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(authState.errorMessage),
                      ))
                    },
                        ValueListenableBuilder(
                          valueListenable: fieldsFilledCorrectly,
                          builder: (context, valid, child) {
                            return AuthButton(
                              text: "Login",
                              onTapFunction: valid ? onTapFunction : null,
                            );
                          },
                        ),
                        SizedBox(height: size.height * 0.01),
                        DonotHaveAccount(),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  checkIfAllFieldFilledCorrectly() {
    formKey.currentState?.validate();
    String value = _passwordController.text;
    // check password
    if (value.isEmpty || (value.length < 6 || value.length > 12)) {
      fieldsFilledCorrectly.value = false;
      return;
    }
    // check email
    value = _emailController.text;
    if (value.isEmpty || !regex.hasMatch(value)) {
      fieldsFilledCorrectly.value = false;
      return;
    }
    fieldsFilledCorrectly.value = true;
  }

  onTapFunction() async {
    if (await HelperFunctions.lostInternetConnection()) {
      showMessage("Check You Internet Connection!");
      return;
    }

    ref
        .read(authProvider.notifier)
        .login(_emailController.text, _passwordController.text);
  }
}
