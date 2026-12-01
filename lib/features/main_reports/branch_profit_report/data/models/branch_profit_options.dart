import 'package:flutter/material.dart';

class BranchProfitOptions {
  final bool byAccount;
  final bool showExpenses;
  final bool analysis;
  final bool postedOnly;
  final bool profitFromLastPrice;
  final bool orderByBranch;
  final bool groupByBranch;

  const BranchProfitOptions({
    this.byAccount = true,
    this.showExpenses = true,
    this.analysis = true,
    this.postedOnly = true,
    this.profitFromLastPrice = true,
    this.orderByBranch = true,
    this.groupByBranch = true,
  });

  BranchProfitOptions copyWith({
    bool? byAccount,
    bool? showExpenses,
    bool? analysis,
    bool? postedOnly,
    bool? profitFromLastPrice,
    bool? orderByBranch,
    bool? groupByBranch,
  }) {
    return BranchProfitOptions(
      byAccount: byAccount ?? this.byAccount,
      showExpenses: showExpenses ?? this.showExpenses,
      analysis: analysis ?? this.analysis,
      postedOnly: postedOnly ?? this.postedOnly,
      profitFromLastPrice: profitFromLastPrice ?? this.profitFromLastPrice,
      orderByBranch: orderByBranch ?? this.orderByBranch,
      groupByBranch: groupByBranch ?? this.groupByBranch,
    );
  }

  List<OptionData> getOptions() {
    return [
      OptionData(
        key: 'showExpenses',
        label: 'show_expenses',
        icon: Icons.money_off,
        value: showExpenses,
      ),
      OptionData(
        key: 'analysis',
        label: 'analysis',
        icon: Icons.analytics,
        value: analysis,
      ),
      OptionData(
        key: 'postedOnly',
        label: 'posted_only',
        icon: Icons.verified,
        value: postedOnly,
      ),
      OptionData(
        key: 'profitFromLastPrice',
        label: 'profit_from_last_price',
        icon: Icons.trending_up,
        value: profitFromLastPrice,
      ),
      OptionData(
        key: 'groupByBranch',
        label: 'group_by_branch',
        icon: Icons.group_work,
        value: groupByBranch,
      ),
    ];
  }

  bool get allSelected => getOptions().every((opt) => opt.value == true);

  BranchProfitOptions toggleAll(bool selectAll) {
    return BranchProfitOptions(
      byAccount: selectAll,
      showExpenses: selectAll,
      analysis: selectAll,
      postedOnly: selectAll,
      profitFromLastPrice: selectAll,
      orderByBranch: selectAll,
      groupByBranch: selectAll,
    );
  }

  BranchProfitOptions updateOption(String key, bool value) {
    switch (key) {
      case 'showExpenses':
        return copyWith(showExpenses: value);
      case 'analysis':
        return copyWith(analysis: value);
      case 'postedOnly':
        return copyWith(postedOnly: value);
      case 'profitFromLastPrice':
        return copyWith(profitFromLastPrice: value);

      case 'groupByBranch':
        return copyWith(groupByBranch: value);
      default:
        return this;
    }
  }
}

class OptionData {
  final String key;
  final String label;
  final IconData icon;
  final bool value;

  const OptionData({
    required this.key,
    required this.label,
    required this.icon,
    required this.value,
  });
}
