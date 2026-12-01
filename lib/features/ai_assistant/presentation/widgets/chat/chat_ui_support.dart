import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../data/models/assistant_ui_result.dart';

class ChatUi {
  const ChatUi._();

  static String tr(String key, [Map<String, String> args = const {}]) {
    final out = key.tr(namedArgs: args);
    if (out != key) return out;
    final last = key.split('.').last.replaceAll(RegExp(r'_text$'), '');
    final words = last.replaceAll('_', ' ').trim();
    return words.isEmpty
        ? key
        : '${words[0].toUpperCase()}${words.substring(1)}';
  }

  static String rowText(ListRowText t) => t.raw ?? tr(t.key!, t.args);

  static final DateFormat _time = DateFormat('H:mm', 'en');

  static String time(DateTime t) => _time.format(t);

  static IconData icon(ResultIcon i) => switch (i) {
    ResultIcon.product => Icons.inventory_2_outlined,
    ResultIcon.invoice => Icons.receipt_long_outlined,
    ResultIcon.customer => Icons.person_outline,
    ResultIcon.money => Icons.payments_outlined,
    ResultIcon.branch => Icons.storefront_outlined,
    ResultIcon.store => Icons.warehouse_outlined,
    ResultIcon.chart => Icons.trending_up,
    ResultIcon.receipt => Icons.request_quote_outlined,
    ResultIcon.payment => Icons.credit_card_outlined,
    ResultIcon.calendar => Icons.calendar_today_outlined,
    ResultIcon.category => Icons.category_outlined,
    ResultIcon.cash => Icons.account_balance_wallet_outlined,
  };

  static (Color, Color) tone(ResultTone t) => switch (t) {
    ResultTone.danger => (AppColors.redBg, AppColors.red),
    ResultTone.warning => (AppColors.amberBg, AppColors.amber),
    ResultTone.success => (AppColors.greenBg, AppColors.green),
    ResultTone.info => (AppColors.backgroundColor2, AppColors.mainAppColor),
    ResultTone.neutral => (AppColors.lightGray, AppColors.textDark),
  };

  static Widget ltr(String text, TextStyle style, {TextAlign? align}) => Text(
    text,
    textDirection: TextDirection.ltr,
    textAlign: align,
    style: style,
  );
}
