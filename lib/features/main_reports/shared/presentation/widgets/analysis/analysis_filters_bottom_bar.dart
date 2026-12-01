import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../core/widgets/filters/filter_bottom_bar.dart';

class AnalysisFiltersBottomBar extends StatelessWidget {
  final bool isLoading;
  final VoidCallback onReset;
  final VoidCallback onApply;

  const AnalysisFiltersBottomBar({
    super.key,
    required this.isLoading,
    required this.onReset,
    required this.onApply,
  });

  @override
  Widget build(BuildContext context) {
    return FilterBottomBar(
      isLoading: isLoading,
      primaryLabel: 'view_report'.tr(),
      onPrimary: onApply,
      secondaryLabel: 'reset'.tr(),
      onSecondary: onReset,
    );
  }
}
