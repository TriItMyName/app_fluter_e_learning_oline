import 'package:flutter/material.dart';
import 'package:app_fluter_e_learning_oline/theme/color.dart';

class LoginButton extends StatelessWidget {
  final Function()? onTap;

  const LoginButton({Key? key, required this.onTap}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(25),
        margin: const EdgeInsets.symmetric(horizontal: 25),
        decoration: BoxDecoration(
          color: AppColor.shadowColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Text(
            "Sign In",
            style: TextStyle(
              color: AppColor.glassTextColor,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}
