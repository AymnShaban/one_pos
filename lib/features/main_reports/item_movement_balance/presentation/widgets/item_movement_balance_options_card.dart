import '../../item_movement_balance_import.dart';

class ItemMovementBalanceReportOptions {
  const ItemMovementBalanceReportOptions({
    this.arabic = true,
    this.showPrice = true,
    this.showTotal = true,
    this.groupByGroup = false,
    this.showEmpty = false,
    this.outputAtCost = true,
    this.lastPeriod = false,
  });

  final bool arabic;
  final bool showPrice;
  final bool showTotal;
  final bool groupByGroup;
  final bool showEmpty;
  final bool outputAtCost;
  final bool lastPeriod;

  ItemMovementBalanceReportOptions copyWith({
    bool? arabic,
    bool? showPrice,
    bool? showTotal,
    bool? groupByGroup,
    bool? showEmpty,
    bool? outputAtCost,
    bool? lastPeriod,
  }) {
    return ItemMovementBalanceReportOptions(
      arabic: arabic ?? this.arabic,
      showPrice: showPrice ?? this.showPrice,
      showTotal: showTotal ?? this.showTotal,
      groupByGroup: groupByGroup ?? this.groupByGroup,
      showEmpty: showEmpty ?? this.showEmpty,
      outputAtCost: outputAtCost ?? this.outputAtCost,
      lastPeriod: lastPeriod ?? this.lastPeriod,
    );
  }
}

class ItemMovementBalanceOptionsCard extends StatelessWidget {
  const ItemMovementBalanceOptionsCard({
    super.key,
    required this.options,
    required this.onChanged,
  });

  final ItemMovementBalanceReportOptions options;
  final ValueChanged<ItemMovementBalanceReportOptions> onChanged;

  @override
  Widget build(BuildContext context) {
    final o = options;
    return ReportToggleOptionsCard(
      options: [
        ReportToggleOption(
          titleKey: 'arabic',
          value: o.arabic,
          onChanged: (v) => onChanged(o.copyWith(arabic: v)),
        ),
        ReportToggleOption(
          titleKey: 'show_price',
          value: o.showPrice,
          onChanged: (v) => onChanged(o.copyWith(showPrice: v)),
        ),
        ReportToggleOption(
          titleKey: 'show_total',
          value: o.showTotal,
          onChanged: (v) => onChanged(o.copyWith(showTotal: v)),
        ),
        ReportToggleOption(
          titleKey: 'group_by_group',
          value: o.groupByGroup,
          onChanged: (v) => onChanged(o.copyWith(groupByGroup: v)),
        ),
        ReportToggleOption(
          titleKey: 'show_empty',
          value: o.showEmpty,
          onChanged: (v) => onChanged(o.copyWith(showEmpty: v)),
        ),
        ReportToggleOption(
          titleKey: 'output_at_cost',
          value: o.outputAtCost,
          onChanged: (v) => onChanged(o.copyWith(outputAtCost: v)),
        ),
        ReportToggleOption(
          titleKey: 'last_period',
          value: o.lastPeriod,
          onChanged: (v) => onChanged(o.copyWith(lastPeriod: v)),
        ),
      ],
    );
  }
}
