part of '../../../basket_imports.dart';

class BasketTextCell extends StatelessWidget {
  final String text;
  final int flex;
  final TextAlign align;
  final bool bold;

  const BasketTextCell({
    super.key,
    required this.text,
    required this.flex,
    this.align = TextAlign.center,
    this.bold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Text(
        text,
        textAlign: align,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTextTheme.caption.copyWith(
          fontSize: 11.sp,
          color: context.isDarkMode ? AppColors.white : AppColors.black,
          fontWeight: bold ? FontWeight.w600 : FontWeight.w400,
        ),
      ),
    );
  }
}

class BasketEditableCell extends StatelessWidget {
  final int flex;
  final String value;
  final ValueChanged<String> onChanged;
  final bool editable;

  const BasketEditableCell({
    super.key,
    required this.flex,
    required this.value,
    required this.onChanged,
    this.editable = true,
    this.decimals = 2,
  });

  final int decimals;

  @override
  Widget build(BuildContext context) {
    if (!editable) return BasketTextCell(text: value, flex: flex);
    return Expanded(
      flex: flex,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 2.cw),
        child: EditableSmallBox(
          value: value,
          onChanged: onChanged,
          decimals: decimals,
        ),
      ),
    );
  }
}

class BasketPriceGuardedCell extends StatelessWidget {
  final int flex;
  final Widget child;

  const BasketPriceGuardedCell({
    super.key,
    required this.flex,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    if (BasketLineEditor.canSeePrices) return child;
    return Expanded(
      flex: flex,
      child: const PriceGuard(child: SizedBox()),
    );
  }
}
