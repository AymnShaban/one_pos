part of '../../../invoice_collection_imports.dart';

class CollectionHeaderSection extends StatelessWidget {
  final TextEditingController creditController;
  final TextEditingController localValueController;
  final String creationDate;
  final ValueChanged<String> onCreationDatePicked;
  final VoidCallback onPickCustomer;
  final VoidCallback onPickInvoice;

  const CollectionHeaderSection({
    super.key,
    required this.creditController,
    required this.localValueController,
    required this.creationDate,
    required this.onCreationDatePicked,
    required this.onPickCustomer,
    required this.onPickInvoice,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      decoration: BoxDecoration(
        color: const Color(0xff006296),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                flex: 3,
                child: CollectionLabeled(
                  label: 'invoice_collection.branch'.tr(),
                  color: Colors.white,
                  child: const CollectionBranchField(),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                flex: 2,
                child: CollectionLabeled(
                  label: 'invoice_collection.date'.tr(),
                  color: Colors.white,
                  child: CollectionDateButton(
                    value: creationDate,
                    onPicked: onCreationDatePicked,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                flex: 3,
                child: CollectionLabeled(
                  label: 'invoice_collection.credit_account'.tr(),
                  color: Colors.white,
                  child: CollectionTextField(
                    controller: creditController,
                    readOnly: true,
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              CollectionActionButton(
                icon: Icons.search,
                label: 'common.search'.tr(),
                onPressed: onPickCustomer,
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              Expanded(
                child: CollectionLabeled(
                  label: 'invoice_collection.collection_method'.tr(),
                  color: Colors.white,
                  child: const CollectionPayWayField(),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: CollectionLabeled(
                  label: 'invoice_collection.currency'.tr(),
                  color: Colors.white,
                  child: const CollectionCurrencyField(),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              Expanded(
                child: CollectionLabeled(
                  label: 'invoice_collection.disbursement'.tr(),
                  color: Colors.white,
                  child: CollectionStateHintField<double>(
                    select: (s) => s.selectedCurrencyRate,
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: CollectionLabeled(
                  label: 'invoice_collection.equivalent'.tr(),
                  color: Colors.white,
                  child: CollectionStateHintField<String>(
                    select: (s) => s.equivalentRate,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                flex: 2,
                child: CollectionLabeled(
                  label: 'invoice_collection.local_value'.tr(),
                  color: Colors.white,
                  child: CollectionStateHintField<double>(
                    controller: localValueController,
                    select: (s) => s.voucherValue,
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                flex: 2,
                child: CollectionActionButton(
                  icon: Icons.receipt_long,
                  label: 'invoice_collection.in_voice'.tr(),
                  onPressed: onPickInvoice,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
