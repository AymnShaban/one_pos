part of '../../../invoice_collection_imports.dart';

class CollectionLabeled extends StatelessWidget {
  final String label;
  final Widget child;
  final Color? color;

  const CollectionLabeled({
    super.key,
    required this.label,
    required this.child,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextTheme.caption.copyWith(
            color: color ?? AppColors.black,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 4.h),
        child,
      ],
    );
  }
}

OutlineInputBorder _collectionBorder(Color color, {double width = 1}) =>
    OutlineInputBorder(
      borderRadius: BorderRadius.circular(8.r),
      borderSide: BorderSide(color: color, width: width),
    );

class CollectionTextField extends StatelessWidget {
  final TextEditingController? controller;
  final bool readOnly;
  final String? hint;
  final TextInputType keyboardType;
  final String? Function(String?)? validator;

  const CollectionTextField({
    super.key,
    this.controller,
    this.readOnly = false,
    this.hint,
    this.keyboardType = TextInputType.text,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      readOnly: readOnly,
      keyboardType: keyboardType,
      validator: validator,
      style: AppTextTheme.caption.copyWith(color: AppColors.black),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: AppTextTheme.caption.copyWith(color: AppColors.grey),
        filled: true,
        fillColor: readOnly ? AppColors.backgroundColor : AppColors.whiteColor,
        isDense: true,
        contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
        border: _collectionBorder(Colors.grey.shade300),
        enabledBorder: _collectionBorder(Colors.grey.shade300),
        focusedBorder: _collectionBorder(AppColors.mainAppColor, width: 1.5),
      ),
    );
  }
}

class CollectionDropdown<T> extends StatelessWidget {
  final T? value;
  final String hint;
  final List<T> items;
  final String Function(T item) labelOf;
  final ValueChanged<T?> onChanged;

  const CollectionDropdown({
    super.key,
    required this.value,
    required this.hint,
    required this.items,
    required this.labelOf,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<T>(
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: AppTextTheme.caption.copyWith(color: AppColors.grey),
        filled: true,
        fillColor: AppColors.whiteColor,
        isDense: true,
        contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 0),
        border: _collectionBorder(Colors.grey.shade300),
        enabledBorder: _collectionBorder(Colors.grey.shade300),
        focusedBorder: _collectionBorder(AppColors.mainAppColor, width: 1.5),
      ),
      items: items
          .map(
            (item) => DropdownMenuItem<T>(
              value: item,
              child: Text(labelOf(item), overflow: TextOverflow.ellipsis),
            ),
          )
          .toList(),
      onChanged: onChanged,
      style: AppTextTheme.caption.copyWith(color: AppColors.black),
    );
  }
}

class CollectionLoadingField extends StatelessWidget {
  const CollectionLoadingField({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40.h,
      decoration: BoxDecoration(
        color: AppColors.backgroundColor,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Center(
        child: SizedBox(
          width: 16.w,
          height: 16.w,
          child: const CircularProgressIndicator(
            strokeWidth: 2,
            color: AppColors.mainAppColor,
          ),
        ),
      ),
    );
  }
}

class CollectionActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  const CollectionActionButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, color: Colors.white),
      label: Text(
        label,
        style: AppTextTheme.caption.copyWith(color: Colors.white),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xff186FDC),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
        elevation: 0,
      ),
    );
  }
}
