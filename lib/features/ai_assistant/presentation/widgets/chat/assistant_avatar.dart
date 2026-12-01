import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';

class AssistantAvatar extends StatelessWidget {
  const AssistantAvatar({super.key, this.size = 32});

  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: AppColors.backgroundColor2,
      borderRadius: BorderRadius.circular(size / 3.2),
    ),
    child: Icon(
      Icons.auto_awesome,
      size: size * 0.55,
      color: AppColors.mainAppColor,
    ),
  );
}
