import 'package:flutter/material.dart';

class CustomTextField extends StatelessWidget {
  final int? maxLines, minLines;
  final String? inputHint;
  final Widget? suffixIcon, prefixIcon;
  final bool? obscureText;
  final TextInputType? inputkeyBoardType;
  final Color? inputFillColor;
  final InputBorder? border, focusedBorder, enabledBorder;
  final Function()? pressMe;
  final String? Function(String?)? validator;
  final TextEditingController? controller;
  final TextStyle? hintStyle;
  final bool enabled;
  final Function(String)? onChanged;

  CustomTextField({
    Key? key,
    this.inputHint,
    this.suffixIcon,
    this.obscureText,
    this.inputkeyBoardType,
    this.inputFillColor,
    this.border,
    this.pressMe,
    this.validator,
    this.controller,
    this.maxLines,
    this.minLines,
    this.hintStyle,
    this.focusedBorder,
    this.enabledBorder,
    this.onChanged,
    this.enabled = true,
    this.prefixIcon,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextFormField(
            controller: controller,
            validator: validator,
            enabled: enabled,
            obscureText: obscureText ?? false,
            keyboardType: inputkeyBoardType,
            maxLines: maxLines ?? 1,
            minLines: minLines ?? 1,
            decoration: InputDecoration(
              contentPadding:
                  EdgeInsets.only(top: 10, left: 19, right: 22, bottom: 10),
              hintText: inputHint,
              filled: true,
              fillColor: inputFillColor ?? Colors.white,
              suffixIcon: Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: suffixIcon,
              ),
              prefixIcon: prefixIcon,
              border: border ??
                  OutlineInputBorder(
                    borderSide: const BorderSide(
                      color: Colors.teal,
                    ),
                    borderRadius: BorderRadius.circular(14),
                  ),
              enabledBorder: enabledBorder ??
                  OutlineInputBorder(
                    borderSide: const BorderSide(
                      color: Colors.teal,
                    ),
                    borderRadius: BorderRadius.circular(14),
                  ),
              focusedBorder: focusedBorder ??
                  OutlineInputBorder(
                    borderSide: const BorderSide(
                      color: Colors.teal,
                    ),
                    borderRadius: BorderRadius.circular(14),
                  ),
              hintStyle: hintStyle,
            ),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
