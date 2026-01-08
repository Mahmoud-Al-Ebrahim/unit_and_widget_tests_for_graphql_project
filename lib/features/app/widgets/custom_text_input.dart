import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

class CustomTextInput extends StatefulWidget {
  const CustomTextInput({
    super.key,
    required this.iconUrl,
    required this.controller,
    this.formatters,
    this.textInputType,
    this.maxLength,
    this.enabled = true,
    required this.labelText,
    this.color,
    this.onChanged,
    this.validator,
  });

  final String iconUrl;
  final String labelText;
  final TextEditingController controller;
  final Color? color;
  final List<TextInputFormatter>? formatters;
  final TextInputType? textInputType;
  final bool enabled;
  final int? maxLength;
  final void Function(String text)? onChanged;
  final String? Function(String? text)? validator;

  @override
  _CustomTextInputState createState() => _CustomTextInputState();
}

class _CustomTextInputState extends State<CustomTextInput> {
  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.sizeOf(context);
    return Padding(
      padding: EdgeInsets.symmetric(vertical: size.height * 0.015),
      child: TextFormField(
        inputFormatters: widget.formatters,
        controller: widget.controller,
        enabled: widget.enabled,
        onChanged: widget.onChanged,
        cursorHeight: 20,
        cursorColor: Colors.purple.shade200,
        maxLength: widget.maxLength,
        keyboardType: widget.textInputType,
        validator: widget.validator,
        decoration: InputDecoration(
          labelText: widget.labelText,
          prefixIcon: Padding(
            padding: EdgeInsets.symmetric(vertical: 15.0),
            child: SvgPicture.asset(
              widget.iconUrl,
              width: 15,
              height: 15,
            ),
          ),
          border: OutlineInputBorder(
            borderSide: BorderSide(
                color: Colors.purple.shade200.withOpacity(0.08),
                width: 1),
            borderRadius: BorderRadius.circular(8),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(
                color: Colors.purple.shade200.withOpacity(0.08),
                width: 1),
            borderRadius: BorderRadius.circular(8),
          ),
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(
                color: Colors.purple.shade200.withOpacity(0.08),
                width: 1),
            borderRadius: BorderRadius.circular(8),
          ),
          contentPadding: EdgeInsetsDirectional.only(start: 20, end: 10,bottom: 12,top: 12),
          disabledBorder: OutlineInputBorder(
            borderSide: BorderSide(
                color: Colors.purple.shade200.withOpacity(0.08),
                width: 1),
            borderRadius: BorderRadius.circular(8),
          ),
          errorBorder: OutlineInputBorder(
            borderSide:
            BorderSide(color: Colors.red, width: 1),
            borderRadius: BorderRadius.circular(8),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderSide:
            BorderSide(color: Colors.red, width: 1),
            borderRadius: BorderRadius.circular(8),
          ),
          filled: true,
          fillColor: widget.color ?? Colors.purple.shade100.withValues(alpha: 0.05),
        ),
      ),
    );
  }
}
