part of '../../new_invoice_imports.dart';

class _PrinterDeviceList extends StatelessWidget {
  const _PrinterDeviceList({
    required this.state,
    required this.selectedMac,
    required this.onSelected,
  });

  final PrinterState state;
  final String? selectedMac;
  final ValueChanged<String> onSelected;

  Widget _message(String text, Color color, double vertical) => Padding(
    padding: EdgeInsets.symmetric(vertical: vertical),
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: AppTextTheme.caption.copyWith(color: color),
    ),
  );

  @override
  Widget build(BuildContext context) {
    if (state.devicesStatus == Status.loading) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 20.h),
        child: const AppLoadingView(),
      );
    }
    if (state.devicesStatus == Status.failure) {
      return _message(
        state.errorMessage ?? 'printing.no_bluetooth'.tr(),
        AppColors.red,
        16.h,
      );
    }
    if (state.devices.isEmpty) {
      return _message('printing.no_printers'.tr(), AppColors.grey, 16.h);
    }
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: 220.h),
      child: ListView.separated(
        shrinkWrap: true,
        itemCount: state.devices.length,
        separatorBuilder: (_, __) =>
            Divider(height: 1, color: Colors.grey.shade200),
        itemBuilder: (context, i) {
          final d = state.devices[i];
          final selected = d.macAdress == selectedMac;
          return ListTile(
            dense: true,
            leading: Icon(
              Icons.print_outlined,
              color: selected ? AppColors.mainAppColor : AppColors.grey,
            ),
            title: Text(
              d.name.isNotEmpty ? d.name : d.macAdress,
              style: AppTextTheme.captionBold.copyWith(color: AppColors.black),
            ),
            subtitle: Text(
              d.macAdress,
              style: AppTextTheme.labelSmall.copyWith(color: AppColors.grey),
            ),
            trailing: selected
                ? const Icon(Icons.check_circle, color: AppColors.mainAppColor)
                : null,
            onTap: () => onSelected(d.macAdress),
          );
        },
      ),
    );
  }
}
