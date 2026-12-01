import 'package:easy_localization/easy_localization.dart';

import '../../../expense_analysis_imports.dart';

class ExpenseShowMoreButton extends StatelessWidget {
  final VoidCallback onPressed;

  const ExpenseShowMoreButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 12.h),
      child: Center(
        child: TextButton(
          onPressed: onPressed,
          child: Text(
            "show_more".tr(),
            style: const TextStyle(
              color: AppColors.brandDark,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}
