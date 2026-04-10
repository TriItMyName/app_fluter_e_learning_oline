import 'package:flutter/material.dart';
import 'package:app_fluter_e_learning_oline/theme/color.dart';

class AppTextField extends StatelessWidget {
  final TextEditingController? controller;
  final String hintText;
  final bool obscureText;
  final IconData? icon;

  const AppTextField({
    Key? key,
    required this.controller,
    required this.hintText,
    required this.obscureText,
    this.icon,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 25.0),
      child: TextField(
        controller: controller,
        obscureText: obscureText,
        decoration: InputDecoration(
          prefixIcon: icon != null ? Icon(icon, color: AppColor.labelColor) : null,
          enabledBorder: OutlineInputBorder(
            borderSide: const BorderSide(color: AppColor.shadowColor),
            borderRadius: BorderRadius.circular(12),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: AppColor.labelColor),
            borderRadius: BorderRadius.circular(12),
          ),
          fillColor: AppColor.textBoxColor,
          filled: true,
          hintText: hintText,
          hintStyle: TextStyle(color: AppColor.labelColor),
        ),
      ),
    );
  }
}
