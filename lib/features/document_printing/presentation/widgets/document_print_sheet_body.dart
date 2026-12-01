part of '../../document_printing_imports.dart';

class DocumentPrintSheetBody extends StatelessWidget {
  const DocumentPrintSheetBody({
    super.key,
    required this.paper,
    required this.printers,
    required this.state,
    required this.selectedMac,
    required this.onSelectMac,
    required this.onRefresh,
    required this.onPrintBuiltIn,
    required this.onPrintBluetooth,
    required this.onPrintSystem,
    required this.onPreview,
    required this.onShare,
    required this.onSave,
    required this.onRetry,
  });

  final ReceiptPaperWidth paper;
  final PrinterState printers;
  final DocumentPrintState state;
  final String? selectedMac;
  final ValueChanged<String> onSelectMac;
  final VoidCallback onRefresh;
  final VoidCallback onPrintBuiltIn;
  final VoidCallback onPrintBluetooth;
  final VoidCallback onPrintSystem;
  final VoidCallback onPreview;
  final VoidCallback onShare;
  final VoidCallback onSave;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final busy = state.isBusy;
    final thermal = paper.isThermal;
    final caption = AppTextTheme.caption.copyWith(color: AppColors.grey);
    VoidCallback? when(VoidCallback cb) => busy ? null : cb;
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 16.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'printing.title'.tr(),
              style: AppTextTheme.titleSmallBold.copyWith(
                color: AppColors.black,
              ),
            ),
            SizedBox(height: 6.h),
            Text(
              '${'printing.paper_size'.tr()}: ${paper.label}',
              style: caption,
            ),
            if (!thermal)
              Text('printing.thermal_needs_roll'.tr(), style: caption),
            if (busy) ...[
              SizedBox(height: 10.h),
              const LinearProgressIndicator(color: AppColors.mainAppColor),
            ],
            if (state.status == Status.failure && state.error != null)
              _ErrorBanner(
                message: state.error!,
                onRetry: state.canRetry && !busy ? onRetry : null,
              ),
            SizedBox(height: 12.h),
            if (thermal && printers.isBuiltInPrinter)
              _SheetAction(
                key: const ValueKey('document_print_builtin'),
                icon: Icons.print,
                label: 'printing.built_in_print'.tr(),
                filled: true,
                onPressed: when(onPrintBuiltIn),
              ),
            if (thermal) ...[
              Row(
                children: [
                  Expanded(
                    child: Text('printing.select_printer'.tr(), style: caption),
                  ),
                  IconButton(
                    onPressed: when(onRefresh),
                    icon: const Icon(Icons.refresh),
                  ),
                ],
              ),
              if (printers.devices.isEmpty)
                Text(
                  printers.errorMessage ?? 'printing.no_printers'.tr(),
                  style: caption,
                ),
              ...printers.devices.map(
                (d) => ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  enabled: !busy,
                  leading: Icon(
                    Icons.print_outlined,
                    color: d.macAdress == selectedMac
                        ? AppColors.mainAppColor
                        : AppColors.grey,
                  ),
                  trailing: d.macAdress == selectedMac
                      ? const Icon(
                          Icons.check_circle,
                          color: AppColors.mainAppColor,
                        )
                      : null,
                  onTap: () => onSelectMac(d.macAdress),
                  title: Text(d.name),
                  subtitle: Text(d.macAdress, textDirection: TextDirection.ltr),
                ),
              ),
              _SheetAction(
                key: const ValueKey('document_print_bluetooth'),
                icon: Icons.bluetooth,
                label: 'printing.bluetooth_print'.tr(),
                onPressed: selectedMac == null ? null : when(onPrintBluetooth),
              ),
            ],
            _SheetAction(
              key: const ValueKey('document_print_system'),
              icon: Icons.picture_as_pdf_outlined,
              label: 'printing.pdf_print'.tr(),
              filled: !thermal,
              onPressed: when(onPrintSystem),
            ),
            _SheetAction(
              key: const ValueKey('document_print_preview'),
              icon: Icons.visibility_outlined,
              label: 'printing.preview'.tr(),
              onPressed: when(onPreview),
            ),
            Row(
              children: [
                Expanded(
                  child: _SheetAction(
                    key: const ValueKey('document_print_share'),
                    icon: Icons.share_outlined,
                    label: 'document_printing.share'.tr(),
                    onPressed: when(onShare),
                  ),
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: _SheetAction(
                    key: const ValueKey('document_print_save'),
                    icon: Icons.download_outlined,
                    label: 'document_printing.save'.tr(),
                    onPressed: when(onSave),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SheetAction extends StatelessWidget {
  const _SheetAction({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.filled = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(10.r),
    );
    final padding = EdgeInsets.symmetric(vertical: 12.h);
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: filled
          ? ElevatedButton.icon(
              onPressed: onPressed,
              icon: Icon(icon, color: Colors.white),
              label: Text(label, style: const TextStyle(color: Colors.white)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.mainAppColor,
                shape: shape,
                padding: padding,
              ),
            )
          : OutlinedButton.icon(
              onPressed: onPressed,
              icon: Icon(icon),
              label: Text(label, overflow: TextOverflow.ellipsis),
              style: OutlinedButton.styleFrom(shape: shape, padding: padding),
            ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message, required this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('document_print_error'),
      margin: EdgeInsets.only(top: 10.h),
      padding: EdgeInsets.all(10.w),
      decoration: BoxDecoration(
        color: AppColors.red.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: AppColors.red),
          SizedBox(width: 8.w),
          Expanded(child: Text(message, style: AppTextTheme.caption)),
          if (onRetry != null)
            TextButton(
              key: const ValueKey('document_print_retry'),
              onPressed: onRetry,
              child: Text('common.retry'.tr()),
            ),
        ],
      ),
    );
  }
}
