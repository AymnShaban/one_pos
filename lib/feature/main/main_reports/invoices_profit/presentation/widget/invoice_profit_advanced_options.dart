class InvoiceProfitAdvancedOptions {
  final String viewMode;
  final String sortBy;
  final String groupBy;
  final bool showRemaining;
  final bool zeroInvoices;
  final bool costFromLastPurchase;
  final bool freeCost;
  final bool showPaid;
  final bool showClientBranch;
  final bool totalWeight;
  final bool hideDiscount;
  final bool totalReps;
  final double discountPercent;

  const InvoiceProfitAdvancedOptions({
    this.viewMode = 'analytical',
    this.sortBy = 'date',
    this.groupBy = 'pattern',
    this.showRemaining = false,
    this.zeroInvoices = false,
    this.costFromLastPurchase = false,
    this.freeCost = false,
    this.showPaid = true,
    this.showClientBranch = false,
    this.totalWeight = false,
    this.hideDiscount = false,
    this.totalReps = false,
    this.discountPercent = 0.0,
  });

  factory InvoiceProfitAdvancedOptions.fromResult(Map<String, dynamic> map) {
    return InvoiceProfitAdvancedOptions(
      viewMode: map['viewMode'] ?? 'analytical',
      sortBy: map['sortBy'] ?? 'date',
      groupBy: map['groupBy'] ?? 'pattern',
      showRemaining: map['showRemaining'] ?? false,
      zeroInvoices: map['zeroInvoices'] ?? false,
      costFromLastPurchase: map['costFromLastPurchase'] ?? false,
      freeCost: map['freeCost'] ?? false,
      showPaid: map['showPaid'] ?? true,
      showClientBranch: map['showClientBranch'] ?? false,
      totalWeight: map['totalWeight'] ?? false,
      hideDiscount: map['hideDiscount'] ?? false,
      totalReps: map['totalReps'] ?? false,
      discountPercent: map['discountPercent'] ?? 0.0,
    );
  }

  static const Map<String, int> _modes = {
    'analytical': 1,
    'monthly': 2,
    'daily': 3,
    'weekly': 4,
  };

  static const Map<String, int> _groups = {
    'none': 0,
    'customer': 1,
    'date': 2,
    'pattern': 3,
  };

  static const Map<String, int> _orders = {
    'date': 0,
    'invoice_number': 1,
  };

  int get apiMode => _modes[viewMode] ?? 1;

  int get apiGroupBy => _groups[groupBy] ?? 0;

  int get apiOrderBy => _orders[sortBy] ?? 0;
}
