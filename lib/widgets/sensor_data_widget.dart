import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../consts/consts.dart';
import '../theme/app_theme.dart';
import 'package:gap/gap.dart';

class SensorDataWidget extends StatelessWidget {
  const SensorDataWidget({
    super.key,
    required this.title,
    required this.info,
    required this.iconData,
    required this.color,
    required this.note,
  });

  final String title;
  final String info;
  final IconData iconData;
  final Color color;
  final String note;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal:
            hPadding / 6, // Lebih kecil agar antar kolom tidak terlalu lebar
        vertical: vPadding,
      ),
      child: Container(
        height: 150,
        decoration: BoxDecoration(
          color: colorCard,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(iconData, size: iconSize, color: color),
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: infoTextSize,
              ),
              textAlign: TextAlign.center,
            ),
            const Gap(4),
            Text(
              info,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: textDataSize,
              ),
              textAlign: TextAlign.center,
            ),
            Text(
              note,
              style: const TextStyle(fontSize: noteSize),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
