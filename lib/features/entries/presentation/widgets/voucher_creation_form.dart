import 'package:easy_localization/easy_localization.dart';

import '../../entries_imports.dart';
import '../manager/voucher_form_state.dart';
import 'person_account_balance_card.dart';
import 'voucher_account_fields.dart';
import 'voucher_branch_currency_fields.dart';
import 'voucher_input_fields.dart';
import 'voucher_selector_field.dart';

export '../manager/voucher_form_state.dart';

class VoucherFormControllers {
  const VoucherFormControllers({
    required this.amount,
    required this.notes,
    required this.checkNumber,
    required this.discount,
  });

  final TextEditingController amount;
  final TextEditingController notes;
  final TextEditingController checkNumber;
  final TextEditingController discount;
}

class VoucherCreationForm extends StatelessWidget {
  const VoucherCreationForm({
    super.key,
    required this.form,
    required this.controllers,
    required this.onChanged,
    required this.onVoucherTypeChanged,
    required this.onPersonAccountSelected,
    required this.onReloadMainAccounts,
  });

  static const Map<String, int> voucherTypes = {
    'receipt_vouchers': 1,
    'payment_vouchers': 2,
  };
  static final List<String> _voucherTypeNames = voucherTypes.keys.toList(
    growable: false,
  );

  final VoucherFormState form;
  final VoucherFormControllers controllers;
  final VoucherFormUpdater onChanged;
  final ValueChanged<int> onVoucherTypeChanged;
  final ValueChanged<AccountModel?> onPersonAccountSelected;
  final VoidCallback onReloadMainAccounts;

  String get _selectedVoucherTypeName => voucherTypes.entries
      .firstWhere(
        (e) => e.value == form.selectedVoucherTypeId,
        orElse: () => voucherTypes.entries.first,
      )
      .key;

  static const double saveButtonClearance =
      kFloatingActionButtonMargin * 2 + 56;

  @override
  Widget build(BuildContext context) {
    final gap = SizedBox(height: 12.h);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, saveButtonClearance),
      child: Column(
        children: [
          _row(
            VoucherSelectorField(
              label: 'voucher_type'.tr(),
              isRequired: true,
              value: _selectedVoucherTypeName.tr(),
              placeholder: 'select_voucher_type'.tr(),
              isSelected: true,
              icon: Icons.receipt,
              options: _voucherTypeNames.map((k) => k.tr()).toList(),
              enableSearch: false,
              onChanged: (name) {
                final key = _voucherTypeNames.where((k) => k.tr() == name);
                final typeId = key.isEmpty ? null : voucherTypes[key.first];
                if (typeId != null) onVoucherTypeChanged(typeId);
              },
              onClear: () {},
            ),
            VoucherDatePickerField(
              label: 'date'.tr(),
              isRequired: true,
              date: form.selectedDate,
              onPicked: (date) =>
                  onChanged((f) => f.copyWith(selectedDate: date)),
            ),
            5,
            5,
          ),
          gap,
          _buildPatternField(context),
          gap,
          VoucherBranchField(
            onSelected: (branch) {
              onChanged((f) => f.copyWith(selectedBranchId: () => branch.id));
              onReloadMainAccounts();
            },
            onCleared: () {
              onChanged((f) => f.copyWith(selectedBranchId: () => null));
              context.read<FillAccountsBloc>().add(ClearFillAccounts());
            },
          ),
          gap,
          _row(
            VoucherPersonAccountField(
              selectedAccount: form.selectedPersonAccount,
              showValidation: form.validatePersonAccount,
              onSelected: onPersonAccountSelected,
              onCleared: () {
                controllers.amount.clear();
                onChanged(
                  (f) => f.copyWith(
                    selectedPersonAccount: () => null,
                    personAccountBalance: () => null,
                  ),
                );
              },
            ),
            VoucherTextInputField(
              label: 'voucher_value'.tr(),
              isRequired: true,
              controller: controllers.amount,
              hint: '0.000',
              isNumeric: true,
              height: 48.h,
              hasError: form.validateAmount,
              errorMessage: 'please_enter_valid_amount'.tr(),
              textInputAction: TextInputAction.next,
              onChanged: (_) =>
                  onChanged((f) => f.copyWith(validateAmount: false)),
            ),
            6,
            4,
          ),
          gap,
          PersonAccountBalanceCard(
            isLoading: form.isLoadingPersonBalance,
            account: form.selectedPersonAccount,
            balance: form.personAccountBalance,
            isCredit: form.isCreditVoucher,
          ),
          gap,
          VoucherMainAccountField(
            selectedAccount: form.selectedMainAccount,
            showValidation: form.validateMainAccount,
            onSelected: (account) => onChanged(
              (f) => f.copyWith(
                selectedMainAccount: () => account,
                validateMainAccount: false,
              ),
            ),
            onCleared: () =>
                onChanged((f) => f.copyWith(selectedMainAccount: () => null)),
          ),
          gap,
          if (form.showCheckFields) ...[
            VoucherCheckFields(
              checkNumberController: controllers.checkNumber,
              dueDate: form.checkDueDate,
              onDueDatePicked: (date) =>
                  onChanged((f) => f.copyWith(checkDueDate: date)),
            ),
            gap,
          ],
          _row(
            VoucherCurrencyField(
              showValidation: form.validateCurrency,
              onSelected: () =>
                  onChanged((f) => f.copyWith(validateCurrency: false)),
            ),
            const VoucherExchangeRateField(),
            6,
            4,
          ),
          gap,
          VoucherTextInputField(
            label: 'discount_value'.tr(),
            controller: controllers.discount,
            hint: '0.000',
            isNumeric: true,
            textInputAction: TextInputAction.next,
          ),
          gap,
          VoucherTextInputField(
            label: 'notes'.tr(),
            controller: controllers.notes,
            hint: 'optional_notes'.tr(),
            maxLines: 3,
          ),
          SizedBox(height: 16.h),
        ],
      ),
    );
  }

  Widget _row(Widget start, Widget end, int startFlex, int endFlex) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: startFlex, child: start),
        SizedBox(width: 12.w),
        Expanded(flex: endFlex, child: end),
      ],
    );
  }

  Widget _buildPatternField(BuildContext context) {
    final patterns = form.patterns;
    return VoucherSelectorField(
      label: 'pattern'.tr(),
      isRequired: true,
      isLoading: form.isLoadingPatterns,
      emptyMessage: 'no_patterns_available'.tr(),
      value: form.selectedPattern?.arName ?? form.selectedPattern?.enName,
      placeholder: 'select_pattern'.tr(),
      isSelected: form.selectedPattern != null,
      icon: Icons.pattern,
      options: form.patternNames,
      searchHint: 'search_pattern'.tr(),
      onChanged: (selectedName) {
        final pattern = patterns.firstWhere(
          (p) => (p.arName ?? p.enName ?? '') == selectedName,
          orElse: () => patterns.first,
        );
        onChanged(
          (f) => f.clearSelections().copyWith(
            selectedPattern: () => pattern,
            validatePattern: false,
          ),
        );
        onReloadMainAccounts();
      },
      onClear: () {
        onChanged((f) => f.clearSelections());
        context.read<FillAccountsBloc>().add(ClearFillAccounts());
      },
      validationMessage: form.validatePattern && form.selectedPattern == null
          ? 'please_select_pattern'.tr()
          : null,
    );
  }
}
