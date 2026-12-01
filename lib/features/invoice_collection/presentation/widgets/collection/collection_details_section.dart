part of '../../../invoice_collection_imports.dart';

class CollectionDetailsSection extends StatelessWidget {
  final TextEditingController localValueController;
  final TextEditingController keyNetController;
  final TextEditingController agreementNoController;
  final TextEditingController checkNumberController;
  final TextEditingController noteController;
  final String checkDueDate;
  final ValueChanged<String> onCheckDueDatePicked;
  final bool isEdit;
  final VoidCallback onSave;

  const CollectionDetailsSection({
    super.key,
    required this.localValueController,
    required this.keyNetController,
    required this.agreementNoController,
    required this.checkNumberController,
    required this.noteController,
    required this.checkDueDate,
    required this.onCheckDueDatePicked,
    required this.isEdit,
    required this.onSave,
  });

  static String? _validateAmount(String? v) {
    if (v == null || v.isEmpty) return 'common.required'.tr();
    return parseVoucherAmount(v) == null
        ? 'please_enter_valid_amount'.tr()
        : null;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      decoration: BoxDecoration(
        color: const Color(0xffEDF3FB),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CollectionLabeled(
            label: 'invoice_collection.type_of_receipt'.tr(),
            child: const CollectionBondTypeField(),
          ),
          SizedBox(height: 8.h),
          CollectionStateHintField<String>(select: (s) => s.selectedBankName),
          SizedBox(height: 8.h),
          CollectionLabeled(
            label: 'invoice_collection.local_value'.tr(),
            child: CollectionTextField(
              controller: localValueController,
              keyboardType: TextInputType.number,
              validator: _validateAmount,
            ),
          ),
          SizedBox(height: 8.h),
          Row(
            children: [
              Expanded(
                child: CollectionLabeled(
                  label: 'invoice_collection.knet_number'.tr(),
                  child: CollectionTextField(
                    controller: keyNetController,
                    keyboardType: TextInputType.number,
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: CollectionLabeled(
                  label: 'invoice_collection.approval_number'.tr(),
                  child: CollectionTextField(
                    controller: agreementNoController,
                    keyboardType: TextInputType.number,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Row(
            children: [
              Expanded(
                child: CollectionLabeled(
                  label: 'invoice_collection.check_number'.tr(),
                  child: CollectionTextField(
                    controller: checkNumberController,
                    keyboardType: TextInputType.number,
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: CollectionLabeled(
                  label: 'invoice_collection.due_date'.tr(),
                  child: CollectionDateButton(
                    value: checkDueDate,
                    onPicked: onCheckDueDatePicked,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          CollectionLabeled(
            label: 'invoice_collection.description'.tr(),
            child: CollectionNotesField(controller: noteController),
          ),
          SizedBox(height: 20.h),
          CollectionFormButtons(isEdit: isEdit, onSave: onSave),
        ],
      ),
    );
  }
}
