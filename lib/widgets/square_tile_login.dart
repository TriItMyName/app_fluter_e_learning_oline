import 'package:flutter/material.dart';
import 'package:app_fluter_e_learning_oline/theme/color.dart';

class SquareTile extends StatelessWidget {
  final String imagePath;
  const SquareTile({Key? key, required this.imagePath}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        border: Border.all(color: AppColor.appBgColor),
        borderRadius: BorderRadius.circular(16),
        color: AppColor.appBarColor,
      ),
      child: Image.asset(imagePath, height: 40),
    );
  }
}
