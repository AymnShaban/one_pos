part of '../../../new_invoice_imports.dart';

class _ItemsSection extends StatelessWidget {
  final InvoiceDetailsModel invoice;

  const _ItemsSection({required this.invoice});

  @override
  Widget build(BuildContext context) {
    final isAr = context.isArabic;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionHeader(
          icon: Icons.inventory_2_outlined,
          title: 'invoice_details.items'.tr(),
          trailing: 'invoice_details.items_count'.tr(
            args: ['${invoice.items.length}'],
          ),
        ),
        SizedBox(height: 6.h),
        ClipRRect(
          borderRadius: BorderRadius.circular(12.r),
          child: Column(
            children: [
              const _ItemsTableHeader(),
              ...invoice.items.map((item) => _ItemRow(item: item, isAr: isAr)),
            ],
          ),
        ),
      ],
    );
  }
}

class _ItemsTableHeader extends StatelessWidget {
  const _ItemsTableHeader();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.mainAppColor,
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
      child: Row(
        children: [
          _cell('item'.tr(), flex: 3, align: TextAlign.start),
          _cell('discount_percentage'.tr(), flex: 2),
          _cell('quantity'.tr(), flex: 2),
          _cell('price'.tr(), flex: 2),
          _cell('total'.tr(), flex: 2),
        ],
      ),
    );
  }

  Widget _cell(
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

class _ItemRow extends StatelessWidget {
  final InvoiceDetailsItem item;
  final bool isAr;

  const _ItemRow({required this.item, required this.isAr});

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final textColor = isDark ? AppColors.white : AppColors.black;
    final qty = item.unitName?.isNotEmpty == true
        ? '${_num(item.quantity)} ${item.unitName}'
        : _num(item.quantity);
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.codGray : Colors.white,
        border: Border(bottom: BorderSide(color: Colors.grey.shade300)),
      ),
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 10.h),
      child: Row(
        children: [
          _cell(
            item.displayName(isAr),
            textColor,
            flex: 3,
            align: TextAlign.start,
            bold: true,
          ),
          _cell(guardedPrice(_num(item.discount)), textColor, flex: 2),
          _cell(qty, textColor, flex: 2),
          _cell(
            guardedPrice(item.price.toStringAsFixed(3)),
            textColor,
            flex: 2,
          ),
          _cell(
            guardedPrice(item.totalValue.toStringAsFixed(3)),
            textColor,
            flex: 2,
          ),
        ],
      ),
    );
  }

  Widget _cell(
    String text,
    Color color, {
    required int flex,
    TextAlign align = TextAlign.center,
    bool bold = false,
  }) {
    return Expanded(
      flex: flex,
      child: Text(
        text,
        textAlign: align,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTextTheme.caption.copyWith(
          fontSize: 11.sp,
          color: color,
          fontWeight: bold ? FontWeight.w600 : FontWeight.w400,
        ),
      ),
    );
  }
}
