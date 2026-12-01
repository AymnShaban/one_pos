part of '../../new_invoice_imports.dart';

class _PrintSheetBody extends StatelessWidget {
  const _PrintSheetBody({
    required this.invoice,
    required this.paper,
    required this.state,
    required this.busy,
    required this.selectedMac,
    required this.onSelectMac,
    required this.onRefresh,
    required this.onPrintBuiltIn,
    required this.onPrintPdf,
    required this.onPreview,
    required this.onPrintBluetooth,
  });

  final InvoiceDetailsModel invoice;
  final ReceiptPaperWidth paper;
  final PrinterState state;
  final bool busy;
  final String? selectedMac;
  final ValueChanged<String> onSelectMac;
  final VoidCallback onRefresh;
  final VoidCallback onPrintBuiltIn;
  final VoidCallback onPrintPdf;
  final VoidCallback onPreview;
  final VoidCallback onPrintBluetooth;

  @override
  Widget build(BuildContext context) {
    final thermal = paper.isThermal;
    final caption = AppTextTheme.caption.copyWith(color: AppColors.grey);
    return SafeArea(
      child: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 16.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _SheetGrabber(),
              SizedBox(height: 12.h),
              Text(
                'printing.title'.tr(),
                style: AppTextTheme.titleSmallBold.copyWith(
                  color: AppColors.black,
                ),
              ),
              SizedBox(height: 12.h),
              Text('printing.paper_size'.tr(), style: caption),
              SizedBox(height: 6.h),
              _PaperInfoBanner(paper: paper),
              if (!thermal) ...[
                SizedBox(height: 6.h),
                Text('printing.thermal_needs_roll'.tr(), style: caption),
              ],
              SizedBox(height: 12.h),
              if (state.isBuiltInPrinter && thermal)
                Padding(
                  padding: EdgeInsets.only(bottom: 12.h),
                  child: _SheetButton(
                    filledColor: AppColors.tealAccentColor,
                    onPressed: busy ? null : onPrintBuiltIn,
                    icon: const Icon(Icons.print, color: Colors.white),
                    label: 'printing.built_in_print'.tr(),
                  ),
                ),
              if (thermal) ...[
                _PrinterPickerHeader(onRefresh: busy ? null : onRefresh),
                _PrinterDeviceList(
                  state: state,
                  selectedMac: selectedMac,
                  onSelected: onSelectMac,
                ),
                SizedBox(height: 16.h),
              ],
              _SheetButton(
                key: const ValueKey('print_sheet_pdf'),
                filledColor: AppColors.mainAppColor,
                onPressed: busy ? null : onPrintPdf,
                icon: const Icon(
                  Icons.picture_as_pdf_outlined,
                  color: Colors.white,
                ),
                label: 'printing.pdf_print'.tr(),
              ),
              SizedBox(height: 10.h),
              _SheetButton(
                key: const ValueKey('print_sheet_preview'),
                onPressed: busy ? null : onPreview,
                icon: const Icon(Icons.visibility_outlined),
                label: 'printing.preview'.tr(),
              ),
              SizedBox(height: 10.h),
              _ShareSaveRow(invoice: invoice, busy: busy),
              if (thermal) ...[
                SizedBox(height: 10.h),
                _SheetButton(
                  onPressed: (selectedMac == null || busy)
                      ? null
                      : onPrintBluetooth,
                  icon: busy
                      ? SizedBox(
                          width: 18.w,
                          height: 18.w,
                          child: const CircularProgressIndicator(
                            color: AppColors.mainAppColor,
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(Icons.bluetooth),
                  label: busy
                      ? 'printing.printing'.tr()
                      : 'printing.bluetooth_print'.tr(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
