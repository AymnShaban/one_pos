import '../../../document_printing/document_printing_imports.dart'
    show DocumentFilterEntry, DocumentReportFilters;
import '../cost_centers/data/models/cost_center_model.dart';
import '../currencies/data/models/currency_model.dart';
import '../group/data/models/group_model.dart';
import '../products/data/models/product_model.dart';
import '../store/data/models/store_model.dart';

class InventoryPrintFilters {
  const InventoryPrintFilters._();

  static String? _pick(bool isAr, String? ar, String? en) {
    if (ar == null && en == null) return null;
    if (isAr || en == null || en.trim().isEmpty) return ar ?? en;
    return en;
  }

  static List<DocumentFilterEntry?> entries({
    required bool isAr,
    ProductModel? product,
    GroupModel? group,
    StoreModel? store,
    CostCenterModel? costCenter,
    CurrencyModel? currency,
    List<String> sources = const [],
  }) {
    const e = DocumentReportFilters.entry;
    return [
      e('product', _pick(isAr, product?.mtName, product?.mteName)),
      e('group', _pick(isAr, group?.groupName, group?.groupEName)),
      e('store', _pick(isAr, store?.branchName, store?.branchEName)),
      e(
        'cost_center',
        _pick(
          isAr,
          costCenter?.codeAndArabicName,
          costCenter?.codeAndEnglishName,
        ),
      ),
      e(
        'currency',
        _pick(isAr, currency?.currencyName, currency?.currencyEName),
      ),
      e('report_source', sources.join(', ')),
    ];
  }

  static List<DocumentFilterEntry?> options(Map<String, bool> flags) => flags
      .entries
      .where((f) => f.value)
      .map((f) => DocumentReportFilters.flag(f.key, true))
      .toList();
}
