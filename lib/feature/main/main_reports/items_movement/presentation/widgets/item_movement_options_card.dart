import '../../items_movement_import.dart';

class ItemMovementReportOptions {
  const ItemMovementReportOptions({
    this.showQtyPrevBalance = false,
    this.isGroup = false,
    this.zeroValueOnly = false,
    this.isMaterialMotionAnalysis = false,
    this.isPriceRelatedTotalWeight = false,
    this.isCustomerMaterialMotion = false,
    this.showSerials = false,
    this.expireDate = false,
    this.explanationItem = false,
    this.maxPurchaseFromAdditions = false,
    this.arabic = false,
    this.multiDb = false,
  });

  final bool showQtyPrevBalance;
  final bool isGroup;
  final bool zeroValueOnly;
  final bool isMaterialMotionAnalysis;
  final bool isPriceRelatedTotalWeight;
  final bool isCustomerMaterialMotion;
  final bool showSerials;
  final bool expireDate;
  final bool explanationItem;
  final bool maxPurchaseFromAdditions;
  final bool arabic;
  final bool multiDb;

  ItemMovementReportOptions copyWith({
    bool? showQtyPrevBalance,
    bool? isGroup,
    bool? zeroValueOnly,
    bool? isMaterialMotionAnalysis,
    bool? isPriceRelatedTotalWeight,
    bool? isCustomerMaterialMotion,
    bool? showSerials,
    bool? expireDate,
    bool? explanationItem,
    bool? maxPurchaseFromAdditions,
    bool? arabic,
    bool? multiDb,
  }) {
    return ItemMovementReportOptions(
      showQtyPrevBalance: showQtyPrevBalance ?? this.showQtyPrevBalance,
      isGroup: isGroup ?? this.isGroup,
      zeroValueOnly: zeroValueOnly ?? this.zeroValueOnly,
      isMaterialMotionAnalysis:
          isMaterialMotionAnalysis ?? this.isMaterialMotionAnalysis,
      isPriceRelatedTotalWeight:
          isPriceRelatedTotalWeight ?? this.isPriceRelatedTotalWeight,
      isCustomerMaterialMotion:
          isCustomerMaterialMotion ?? this.isCustomerMaterialMotion,
      showSerials: showSerials ?? this.showSerials,
      expireDate: expireDate ?? this.expireDate,
      explanationItem: explanationItem ?? this.explanationItem,
      maxPurchaseFromAdditions:
          maxPurchaseFromAdditions ?? this.maxPurchaseFromAdditions,
      arabic: arabic ?? this.arabic,
      multiDb: multiDb ?? this.multiDb,
    );
  }
}

class ItemMovementOptionsCard extends StatelessWidget {
  const ItemMovementOptionsCard({
    super.key,
    required this.options,
    required this.onChanged,
  });

  final ItemMovementReportOptions options;
  final ValueChanged<ItemMovementReportOptions> onChanged;

  @override
  Widget build(BuildContext context) {
    final o = options;
    return ReportToggleOptionsCard(
      options: [
        ReportToggleOption(
          titleKey: 'show_quantity_previous_balance',
          value: o.showQtyPrevBalance,
          onChanged: (v) => onChanged(o.copyWith(showQtyPrevBalance: v)),
        ),
        ReportToggleOption(
          titleKey: 'is_group',
          value: o.isGroup,
          onChanged: (v) => onChanged(o.copyWith(isGroup: v)),
        ),
        ReportToggleOption(
          titleKey: 'zero_value_only',
          value: o.zeroValueOnly,
          onChanged: (v) => onChanged(o.copyWith(zeroValueOnly: v)),
        ),
        ReportToggleOption(
          titleKey: 'material_motion_analysis',
          value: o.isMaterialMotionAnalysis,
          onChanged: (v) => onChanged(o.copyWith(isMaterialMotionAnalysis: v)),
        ),
        ReportToggleOption(
          titleKey: 'price_related_total_weight',
          value: o.isPriceRelatedTotalWeight,
          onChanged: (v) =>
              onChanged(o.copyWith(isPriceRelatedTotalWeight: v)),
        ),
        ReportToggleOption(
          titleKey: 'customer_material_motion',
          value: o.isCustomerMaterialMotion,
          onChanged: (v) => onChanged(o.copyWith(isCustomerMaterialMotion: v)),
        ),
        ReportToggleOption(
          titleKey: 'show_serials',
          value: o.showSerials,
          onChanged: (v) => onChanged(o.copyWith(showSerials: v)),
        ),
        ReportToggleOption(
          titleKey: 'expire_date',
          value: o.expireDate,
          onChanged: (v) => onChanged(o.copyWith(expireDate: v)),
        ),
        ReportToggleOption(
          titleKey: 'explanation_item',
          value: o.explanationItem,
          onChanged: (v) => onChanged(o.copyWith(explanationItem: v)),
        ),
        ReportToggleOption(
          titleKey: 'max_purchase_from_additions',
          value: o.maxPurchaseFromAdditions,
          onChanged: (v) => onChanged(o.copyWith(maxPurchaseFromAdditions: v)),
        ),
        ReportToggleOption(
          titleKey: 'arabic',
          value: o.arabic,
          onChanged: (v) => onChanged(o.copyWith(arabic: v)),
        ),
        ReportToggleOption(
          titleKey: 'multi_db',
          value: o.multiDb,
          onChanged: (v) => onChanged(o.copyWith(multiDb: v)),
        ),
      ],
    );
  }
}
