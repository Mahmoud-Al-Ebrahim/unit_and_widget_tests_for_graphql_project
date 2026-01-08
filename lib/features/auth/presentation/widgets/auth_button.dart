import 'package:flutter/material.dart';

import '../../../app/widgets/custom_button.dart';
class AuthButton extends StatelessWidget {
  const AuthButton({Key? key,required this.text, this.onTapFunction, this.color}) : super(key: key);
  final String text;
  final Color? color;
  final Function()? onTapFunction;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:  EdgeInsets.only(top:MediaQuery.of(context).size.height*0.03),
      child: CustomButton(
        buttonColor: color,
          content: Text(
            text,
            style: TextStyle(
              color: Colors.purple,
              fontSize: 16
            )
          ),
          onPressed: onTapFunction,
          width: MediaQuery.of(context).size.width*0.86),
    );
  }
}
