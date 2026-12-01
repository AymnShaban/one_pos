part of '../../invoice_collection_imports.dart';

class CollectionMobileLayout extends StatefulWidget {
  final Map<String, dynamic>? editCollection;

  const CollectionMobileLayout({super.key, this.editCollection});

  @override
  State<CollectionMobileLayout> createState() => _CollectionMobileLayoutState();
}

class _CollectionMobileLayoutState extends State<CollectionMobileLayout> {
  final _formKey = GlobalKey<FormState>();
  final _creditController = TextEditingController();
  final _localValueCtrl = TextEditingController();
  final _localValue2Ctrl = TextEditingController();
  final _keyNetCtrl = TextEditingController();
  final _agreementNoCtrl = TextEditingController();
  final _checkNumberCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();

  String _creationDate = formatCollectionDate(DateTime.now());
  String _checkDueDate = formatCollectionDate(DateTime.now());

  bool get _isEdit => widget.editCollection != null;

  @override
  void initState() {
    super.initState();
    _prefillEdit();
  }

  void _prefillEdit() {
    final e = widget.editCollection;
    if (e == null) return;
    _creditController.text = e['BankAcName']?.toString() ?? '';
    _localValueCtrl.text = e['VoucherValue']?.toString() ?? '';
    _localValue2Ctrl.text = e['VoucherValue']?.toString() ?? '';
    _noteCtrl.text = e['Notes']?.toString() ?? '';
    if (e['VoucherAccounts'] != null &&
        (e['VoucherAccounts'] as List).isNotEmpty) {
      _keyNetCtrl.text = e['VoucherAccounts'][0]['KeyNet']?.toString() ?? '';
      _agreementNoCtrl.text =
          e['VoucherAccounts'][0]['AgreementNo']?.toString() ?? '';
    }
  }

  @override
  void dispose() {
    _creditController.dispose();
    _localValueCtrl.dispose();
    _localValue2Ctrl.dispose();
    _keyNetCtrl.dispose();
    _agreementNoCtrl.dispose();
    _checkNumberCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickCustomer() async {
    final name = await CollectionPickers.pickCustomer(context);
    if (name != null) _creditController.text = name;
  }

  Future<void> _pickInvoice() async {
    final isAr = context.isArabic;
    final row = await CollectionPickers.pickInvoice(context);
    if (row == null || !mounted) return;
    _localValueCtrl.text = row.totalValue.toStringAsFixed(2);
    _localValue2Ctrl.text = row.totalValue.toStringAsFixed(2);
    _creditController.text = isAr ? row.customerArName : row.customerEnName;
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final bloc = context.read<InvoiceCollectionBloc>();
    final state = bloc.state;
    final request = CollectionRequestModel(
      branchId: state.selectedBranchId,
      creationDateTime: _creationDate,
      codePw: state.selectedCodePw,
      currencyId: state.selectedCurrencyId,
      currencyRate: state.selectedCurrencyRate,
      voucherValue:
          parseVoucherAmount(_localValue2Ctrl.text)?.toString() ??
          _localValue2Ctrl.text,
      checkNumber: _checkNumberCtrl.text.isEmpty ? '0' : _checkNumberCtrl.text,
      checkDueDate: _checkDueDate,
      notes: _noteCtrl.text,
      voucherType: state.selectedVoucherType,
      invoiceId: state.invoiceId,
      invoiceNo: state.invoiceNo,
      acId: state.acId,
      agreementNo: num.tryParse(_agreementNoCtrl.text) ?? 0,
      keyNet: num.tryParse(_keyNetCtrl.text) ?? 0,
      voucherNumber: _isEdit ? widget.editCollection!['VoucherNumber'] : null,
    );
    bloc.add(_isEdit ? EditCollection(request) : SubmitCollection(request));
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CollectionHeaderSection(
            creditController: _creditController,
            localValueController: _localValueCtrl,
            creationDate: _creationDate,
            onCreationDatePicked: (d) => setState(() => _creationDate = d),
            onPickCustomer: _pickCustomer,
            onPickInvoice: _pickInvoice,
          ),
          SizedBox(height: 16.h),
          CollectionDetailsSection(
            localValueController: _localValue2Ctrl,
            keyNetController: _keyNetCtrl,
            agreementNoController: _agreementNoCtrl,
            checkNumberController: _checkNumberCtrl,
            noteController: _noteCtrl,
            checkDueDate: _checkDueDate,
            onCheckDueDatePicked: (d) => setState(() => _checkDueDate = d),
            isEdit: _isEdit,
            onSave: _save,
          ),
        ],
      ),
    );
  }
}
