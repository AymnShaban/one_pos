import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../core/constant/app_colors.dart';
import '../../../../../core/widgets/gradient_app_bar.dart';
import '../../../../../core/widgets/state_views/state_views.dart';

class EmployeeAffairsScreen extends StatelessWidget {
  const EmployeeAffairsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.slateBg,
      appBar: GradientAppBar(
        title: 'employee_affairs.title'.tr(),
        onBack: Navigator.of(context).canPop()
            ? () => Navigator.of(context).maybePop()
            : null,
      ),
      body: AppEmptyView(
        icon: Icons.badge_outlined,
        title: 'employee_affairs.title'.tr(),
        subtitle: 'employee_affairs.empty_message'.tr(),
      ),
    );
  }
}
