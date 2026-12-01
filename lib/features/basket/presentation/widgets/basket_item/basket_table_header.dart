part of '../../../basket_imports.dart';

class BasketTableHeader extends StatelessWidget {
  const BasketTableHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.mainAppColor,
      padding: EdgeInsets.symmetric(horizontal: 8.cw, vertical: 8.ch),
      child: Row(
        children: [
          _headerCell('item'.tr(), flex: 3, align: TextAlign.start),
          _headerCell('discount_percentage'.tr(), flex: 2),
          _headerCell('quantity'.tr(), flex: 1),
          _headerCell('price'.tr(), flex: 2),
          _headerCell('total'.tr(), flex: 2),
          _headerCell('balance'.tr(), flex: 2),
          _headerCell('expiry'.tr(), flex: 2),
        ],
      ),
    );
  }

  Widget _headerCell(
    String text, {
    required int flex,
    TextAlign align = TextAlign.center,
  }) {
    return Expanded(
      flex: flex,
      child: Text(
        text,
        textAlign: align,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTextTheme.caption.copyWith(
          color: AppColors.white,
          fontSize: 11.sp,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
