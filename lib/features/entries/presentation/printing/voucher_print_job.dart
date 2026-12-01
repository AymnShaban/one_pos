import '../../../document_printing/document_printing_imports.dart';
import '../../../main_reports/shared/branches/branches_import.dart'
    show BranchesBloc;
import '../../../main_reports/shared/presentation/widgets/report_branch_filter.dart';
import '../../entries_imports.dart';
import 'voucher_document.dart';

class VoucherPrintJob {
  const VoucherPrintJob._();

  static String? _pick(bool isAr, String? ar, String? en) =>
      isAr || en == null || en.trim().isEmpty ? (ar ?? en) : en;

  static VoucherDocumentData? fromSaved(
    BuildContext context, {
    required PostEntryRequestModel? request,
    required PostEntryResponseModel response,
  }) {
    if (request == null) return null;
    final isAr = context.isArabic;
    final line = request.voucherAccounts.firstOrNull;
    final patterns = context.read<EntriesBloc>().state.data ?? const [];
    final pattern = patterns
        .where((p) => p.frmNum == request.voucherType)
        .firstOrNull;
    final cash = (context.read<FillAccountsBloc>().state.data ?? const [])
        .where((a) => a.acID == request.cashAcId)
        .firstOrNull;
    final branch = context
        .read<BranchesBloc>()
        .state
        .branches
        .where((b) => b.id == request.branchId)
        .firstOrNull;
    final currency = context
        .read<CurrenciesBloc>()
        .state
        .currencies
        .where((c) => c.currencyID == request.currencyId)
        .firstOrNull;
    final date = DateTime.tryParse(request.creationDateTime);
    final due = DateTime.tryParse(request.checkDueDate ?? '');
    const e = DocumentReportFilters.entry;
    final isReceipt = (line?.credit ?? 0) > 0;
    return VoucherDocumentData(
      isReceipt: isReceipt,
      number: '${response.entryNumber ?? '-'}',
      date: date == null ? request.creationDateTime : DocumentDates.day(date),
      amount: formatNumber(request.voucherValue, decimals: 3),
      notes: request.notes ?? '',
      details: DocumentFilterEntry.compact([
        e(
          'voucher_type',
          _pick(isAr, pattern?.arName, pattern?.enName) ?? request.entryNature,
        ),
        e('account', line?.acNameAr),
        e(
          'document_printing.cash_account',
          _pick(isAr, cash?.acName, cash?.acEName),
        ),
        e('received_from', request.receivedFrom),
        e(
          'currency',
          _pick(isAr, currency?.currencyName, currency?.currencyEName),
        ),
        e(
          'exchange_rate',
          request.currencyRate == 1 ? null : '${request.currencyRate}',
        ),
        e(
          'discount',
          request.discountValue == 0
              ? null
              : formatNumber(request.discountValue, decimals: 3),
        ),
        e('check_number', request.checkNumber),
        e('due_date', due == null ? null : DocumentDates.day(due)),
        e(
          'branch',
          branch == null ? null : ReportBranchFilter.branchLabel(branch, isAr),
        ),
      ]),
    );
  }

  static DocumentPrintJob build(
    DocumentContext doc,
    VoucherDocumentData data,
  ) => DocumentPrintJob(
    type: data.isReceipt
        ? PrintableDocumentType.receiptVoucher
        : PrintableDocumentType.paymentVoucher,
    context: doc,
    reference: data.number,
    builder: (c) => VoucherDocument(doc: c, data: data),
  );

  static const String requestKey = 'request';
}
