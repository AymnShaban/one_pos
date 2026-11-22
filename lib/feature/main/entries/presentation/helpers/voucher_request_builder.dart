import '../../entries_imports.dart';

double parseVoucherNumber(String text) =>
    double.tryParse(text.replaceAll(',', '.')) ?? 0;

String? _nonEmpty(String text) => text.isNotEmpty ? text : null;

PostEntryRequestModel buildVoucherRequest({
  required double amount,
  required CurrenciesState currencyState,
  required bool isCredit,
  required VoucherTypeModel? pattern,
  required AccountModel? personAccount,
  required AccountModel? mainAccount,
  required DateTime date,
  required DateTime? checkDueDate,
  required int? branchId,
  required String discountText,
  required String notes,
  required String checkNumber,
  required String receivedFrom,
}) {
  final currencyId = currencyState.selectedCurrencyId ?? 0;
  final currencyRate = currencyState.selectedExchangeRate ?? 1.0;
  final personAccountName = personAccount?.acName ?? '';

  return PostEntryRequestModel(
    voucherType: pattern?.frmNum ?? 0,
    voucherNumber: 0,
    creationDateTime: date.toIso8601String(),
    cashAcId: mainAccount?.acID ?? 0,
    voucherValue: amount,
    currencyId: currencyId,
    currencyRate: currencyRate,
    cvNumber: '',
    isPosted: true,
    checkNumber: _nonEmpty(checkNumber),
    checkDueDate: checkDueDate?.toIso8601String(),
    notes: _nonEmpty(notes),
    employeeId: 0,
    createdBy: '',
    postedBy: '',
    postNumber: 0,
    receivedFrom: _nonEmpty(receivedFrom),
    isCanceled: false,
    branchId: branchId ?? 0,
    entryLevel: 0,
    isFromPaying: false,
    bankAcId: 0,
    discountAcId: 0,
    discountValue: parseVoucherNumber(discountText),
    referenceNO: '',
    entryNature: pattern?.arName ?? '',
    voucherAccounts: [
      VoucherAccountRequestModel(
        acId: personAccount?.acID ?? 0,
        debit: isCredit ? 0 : amount,
        credit: isCredit ? amount : 0,
        currencyId: currencyId,
        currencyRate: currencyRate,
        notes: _nonEmpty(notes),
        acNameAr: personAccountName,
        acNameEn: personAccountName,
      ),
    ],
  );
}
