import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:nhost_graphql/core/storage/prefs_repository.dart';
import 'package:nhost_graphql/features/app/widgets/custom_text_input.dart';
import '../../../../core/common/helper/helper_functions.dart';
import '../../../../core/common/helper/show_message.dart';
import '../../../../core/routes/router.dart';
import '../../application/auth_state.dart';
import '../../application/auth_viewmodel.dart';
import '../widgets/already_have_account.dart';
import '../widgets/auth_button.dart';

class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({super.key});

  @override
  _SignUpScreenState createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen> {
  late TextEditingController _passwordController;
  late TextEditingController _userNameController;
  late TextEditingController _emailController;
  late TextEditingController _ageController;

  final GlobalKey<FormState> formKey = GlobalKey();

  final ValueNotifier<bool> fieldsFilledCorrectly = ValueNotifier(false);

  final PrefsRepository prefs = GetIt.I<PrefsRepository>();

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
    _ageController = TextEditingController();
    _passwordController = TextEditingController();
    _userNameController = TextEditingController();
    _emailController = TextEditingController();
    super.initState();
  }

  @override
  void dispose() {
    _passwordController.dispose();
    _emailController.dispose();
    _userNameController.dispose();
    _ageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.of(context).size;

    // Listen to auth state changes
    ref.listen<AuthState>(authProvider, (previous, next) {
      if (previous?.authStatus != next.authStatus) {
        if (next.authStatus == AuthStatus.success) {
          // Navigate to home when login succeeds
          context.go(GRouter.config.applicationRoutes.kHomePage);
        }
      }
    });

    return Scaffold(
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: size.width * 0.07),
        child: SingleChildScrollView(
          child: SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: size.height * 0.05),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    spacing: 40,
                    children: [
                      InkWell(
                        onTap: () {
                          context.pop(context);
                        },
                        child: Icon(
                          Icons.arrow_back_ios,
                          size: 20,
                          color: Colors.purple.shade200,
                        ),
                      ),
                      Text(
                        "Welcome To Challenge App",
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.purple.shade200,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: size.height * 0.03),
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
                          color: Colors.black.withValues(alpha: 0.04),
                        ),
                      ],
                    ),
                    child: Form(
                      key: formKey,
                      child: Column(
                        children: [
                          CustomTextInput(
                            iconUrl: 'assets/auth_icons/name_icon.svg',
                            controller: _userNameController,
                            textInputType: TextInputType.name,
                            labelText: "Username",
                            onChanged: (String text) {
                              checkIfAllFieldFilledCorrectly();
                            },
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return "Username must not be empty";
                              }
                              if (value.length < 3 || value.length > 12) {
                                return "Username length is between 3 and 12 characters";
                              }
                              return null;
                            },
                          ),
                          CustomTextInput(
                            iconUrl: 'assets/auth_icons/email.svg',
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
                          // CustomTextInput(
                          //   iconUrl: 'assets/auth_icons/user.svg',
                          //   controller: _ageController,
                          //   textInputType: TextInputType.number,
                          //   formatters: [
                          //     FilteringTextInputFormatter.digitsOnly,
                          //   ],
                          //   labelText: "Age",
                          //   onChanged: (String text) {
                          //     checkIfAllFieldFilledCorrectly();
                          //   },
                          //   validator: (value) {
                          //     if (value == null || value.isEmpty) {
                          //       return "Age must not be empty";
                          //     }
                          //     int age = int.parse(value);
                          //     if (age < 18 || age > 99) {
                          //       return "Age must be in Range [ 18 - 99 ]";
                          //     }
                          //     return null;
                          //   },
                          // ),
                        ],
                      ),
                    ),
                  ),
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
                          ValueListenableBuilder<bool>(
                            valueListenable: fieldsFilledCorrectly,
                            builder: (context, valid, _) {
                              return AuthButton(
                                text: "Register",
                                onTapFunction: valid ? onTapFunction : null,
                              );
                            },
                          ),
                          const SizedBox(height: 30),
                          AlreadyHaveAccount(),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  onTapFunction() async {

    if (await HelperFunctions.lostInternetConnection()) {
      showMessage("Check You Internet Connection!");
      return;
    }

    ref
        .read(authProvider.notifier)
        .signup(
          _emailController.text,
          _passwordController.text,
          _userNameController.text,
          // int.parse(_ageController.text),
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

    // check username
    value = _userNameController.text;
    if (value.isEmpty ||
        (value.length < 3 || value.length > 12) ) {
      fieldsFilledCorrectly.value = false;
      return;
    }
    // check email
    value = _emailController.text;
    if (value.isEmpty || !regex.hasMatch(value)) {
      fieldsFilledCorrectly.value = false;
      return;
    }

    // check age
    // value = _ageController.text;
    // if (value.isEmpty) {
    //   fieldsFilledCorrectly.value = false;
    //   return;
    // }
    // int age = int.parse(value);
    // if (age < 18 || age > 99) {
    //   fieldsFilledCorrectly.value = false;
    //   return;
    // }
    fieldsFilledCorrectly.value = true;
  }
}
