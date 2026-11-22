import 'package:one_pos/core/helper/helper.dart';

import '../../../../core/extension/context_extension.dart';

extension StockTakingFeedback on BuildContext {
  static const TextStyle _messageStyle = TextStyle(
    color: AppColors.whiteColor,
    fontWeight: FontWeight.w600,
  );

  void showStockWarning(String message, {IconData icon = Icons.store_outlined}) {
    showTopSnackBar(
      backgroundColor: AppColors.orange,
      icon: icon,
      child: Text(message, style: _messageStyle),
    );
  }

  void showStockSuccess(String message) {
    showTopSnackBar(
      backgroundColor: AppColors.greenDark,
      icon: Icons.check_circle_outline,
      child: Text(message, style: _messageStyle),
    );
  }

  void showStockError(String message) {
    showTopSnackBar(
      backgroundColor: AppColors.red,
      icon: Icons.error_outline,
      child: Text(message, style: _messageStyle),
    );
  }
}
