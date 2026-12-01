part of '../../../invoice_collection_imports.dart';

class CollectionNotesField extends StatelessWidget {
  final TextEditingController controller;

  const CollectionNotesField({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      maxLines: 3,
      style: AppTextTheme.caption.copyWith(color: AppColors.black),
      decoration: InputDecoration(
        hintText: 'invoice_collection.enter_description'.tr(),
        hintStyle: AppTextTheme.caption.copyWith(color: AppColors.grey),
        filled: true,
        fillColor: AppColors.whiteColor,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.r)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.r),
          borderSide: const BorderSide(
            color: AppColors.mainAppColor,
            width: 1.5,
          ),
        ),
        isDense: true,
        contentPadding: EdgeInsets.all(10.w),
      ),
    );
  }
}

class CollectionFormButtons extends StatelessWidget {
  final bool isEdit;
  final VoidCallback onSave;

  const CollectionFormButtons({
    super.key,
    required this.isEdit,
    required this.onSave,
  });

  ButtonStyle _style(Color color) => ElevatedButton.styleFrom(
    backgroundColor: color,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
    padding: EdgeInsets.symmetric(vertical: 14.h),
    elevation: 0,
  );

  @override
  Widget build(BuildContext context) {
    final labelStyle = AppTextTheme.body2Bold.copyWith(color: AppColors.white);
    return Row(
      children: [
        Expanded(
          child: ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: _style(AppColors.black),
            child: Text('common.cancel'.tr(), style: labelStyle),
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child:
              BlocSelector<InvoiceCollectionBloc, InvoiceCollectionState, bool>(
                selector: (state) => state.submitStatus == Status.loading,
                builder: (context, isSubmitting) {
                  if (isSubmitting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  return ElevatedButton(
                    onPressed: onSave,
                    style: _style(
                      isEdit ? Colors.orange : const Color(0xff1E40AF),
                    ),
                    child: Text(
                      'invoice_collection.save'.tr(),
                      style: labelStyle,
                    ),
                  );
                },
              ),
        ),
      ],
    );
  }
}
