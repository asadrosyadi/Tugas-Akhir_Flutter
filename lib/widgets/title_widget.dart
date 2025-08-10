import 'package:flutter/material.dart';
// Update the import path below to the correct relative path if 'consts.dart' exists in your project.
// For example, if 'consts.dart' is in 'lib/consts/consts.dart', use:
import '../consts/consts.dart';

class TitleWidget extends StatelessWidget {
  const TitleWidget({super.key, required this.title, required this.isTitle});

  final String title;
  final bool isTitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: hPadding),
      child: Text(
        title,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: isTitle ? titleSize : subTitleSize,
          color: Colors.grey[800],
        ),
      ),
    );
  }
}
