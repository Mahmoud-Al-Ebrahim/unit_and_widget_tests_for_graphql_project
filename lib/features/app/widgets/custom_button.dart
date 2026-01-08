import 'package:flutter/material.dart';
class CustomButton extends StatelessWidget {
    CustomButton({
    required this.content,
    required this.onPressed,
    this.borderColor,
    this.buttonColor,
    required this.width,
    this.shapeBorder,
    this.shadowColor,
    this.elevation,
  });

  final Widget content;
  final Color? buttonColor;
  final Color? borderColor;
  final void Function()? onPressed;
  final double width;
  final OutlinedBorder? shapeBorder;
  final Color? shadowColor;
  final double? elevation;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width:width ,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          side: BorderSide(
            color: borderColor ?? buttonColor ?? Colors.purple.shade200,
            width: 0,
          ),
          backgroundColor: buttonColor ?? Colors.purple.shade200,
          shape:shapeBorder ?? RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(15))
          ),
          padding: const EdgeInsets.symmetric(
            vertical: 15,
            horizontal: 15,
          ),
            shadowColor: shadowColor,
          elevation: elevation,
          foregroundColor: Colors.white
        ),
        onPressed: onPressed,
        child: content,
      ),
    );
  }
}
