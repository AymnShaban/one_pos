part of '../../new_invoice_imports.dart';

/// The invoice print sheet (print + reprint + preview). All work is delegated
/// to [InvoicePrintEngine]; the sheet only picks the destination. The paper is
/// the one saved in the Invoice Designer — it is shown here, not chosen here.
class PrintReceiptSheet extends StatefulWidget {
  final InvoiceDetailsModel invoice;

  const PrintReceiptSheet({super.key, required this.invoice});

  @override
  State<PrintReceiptSheet> createState() => _PrintReceiptSheetState();
}

class _PrintReceiptSheetState extends State<PrintReceiptSheet> {
  // The SAVED receipt design + the company's locally-saved config, read fresh
  // from the store every time the sheet opens, so the layout and paper the
  // user last saved in the designer are exactly what prints.
  late final ReceiptTemplate _template;
  late final CompanyReceiptConfig _company;

  String? _selectedMac;
  bool _capturing = false;

  ReceiptPaperWidth get _paper => _template.paperWidth;

  String get _docName => InvoicePrintEngine.documentName(widget.invoice);

  @override
  void initState() {
    super.initState();
    final layout = InvoicePrintEngine(
      getIt<ReceiptTemplateStore>(),
    ).loadLayout();
    _template = layout.template;
    _company = layout.company;
    if (layout.error != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          showCustomSnackBar(
            context,
            'printing.layout_load_failed'.tr(),
            type: AppSnackBarType.error,
          );
        }
      });
    }
    _loadPrinters();
  }

  /// PRN-002: on Android 12+ the paired-device list needs the Bluetooth
  /// permission, and the permission used to be requested only by a button
  /// that needs a device from that (empty) list. Ask first, then load.
  Future<void> _loadPrinters() async {
    final bloc = context.read<PrinterBloc>();
    try {
      await _ensurePermissions();
    } catch (_) {
      // No permission plugin on this platform/test host — load anyway.
    }
    if (!mounted) return;
    bloc
      ..add(const LoadPairedDevices())
      ..add(const CheckBuiltInPrinter());
  }

  ReceiptPrintJob _job(bool isAr) => InvoicePrintEngine.job(
    widget.invoice,
    template: _template,
    company: _company,
    isAr: isAr,
  );

  Future<bool> _ensurePermissions() async {
    final statuses = await [
      Permission.bluetoothConnect,
      Permission.bluetoothScan,
    ].request();
    return statuses.values.every((s) => s.isGranted || s.isLimited);
  }

  /// Runs [action] with the rendered receipt, handling the busy flag and a
  /// failed render in one place.
  Future<void> _withRaster(
    Future<void> Function(ReceiptRaster raster) action,
  ) async {
    // PRN-012: synchronous latch — a second tap in the same frame must not
    // start a second render / print.
    if (_capturing) return;
    final isAr = context.locale.languageCode == 'ar';
    setState(() => _capturing = true);
    try {
      final raster = await InvoicePrintEngine.render(
        context,
        _job(isAr),
        isAr: isAr,
      );
      if (raster == null) {
        if (mounted) showCustomSnackBar(context, 'printing.render_failed'.tr());
        return;
      }
      await action(raster);
    } catch (e) {
      if (mounted) showCustomSnackBar(context, 'printing.print_failed'.tr());
    } finally {
      if (mounted) setState(() => _capturing = false);
    }
  }

  Future<void> _printPdf() => _withRaster((raster) async {
    final printed = await InvoicePrintEngine.printToSystem(
      raster,
      _paper,
      name: _docName,
    );
    // PRN-013: only close the sheet when the OS reports a print job;
    // a cancelled dialog leaves the sheet open.
    if (printed && mounted) Navigator.pop(context);
  });

  Future<void> _preview() => _withRaster((raster) async {
    final pdf = await InvoicePrintEngine.pdf(raster, _paper);
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ReceiptPrintPreviewScreen(
          pdf: pdf,
          fileName: _docName,
          onPrint: () =>
              InvoicePrintEngine.printToSystem(raster, _paper, name: _docName),
        ),
      ),
    );
  });

  /// Thermal destinations (Bluetooth / built-in) share one path; only the
  /// target MAC differs.
  Future<void> _printThermal(String mac) async {
    final isAr = context.locale.languageCode == 'ar';
    await _withRaster((raster) async {
      final bytes = await InvoicePrintEngine.escPos(raster, _job(isAr));
      if (bytes == null) {
        if (mounted) showCustomSnackBar(context, 'printing.render_failed'.tr());
        return;
      }
      if (!mounted) return;
      context.read<PrinterBloc>().add(PrintReceipt(mac: mac, bytes: bytes));
    });
  }

  Future<void> _printBluetooth() async {
    final mac = _selectedMac;
    if (mac == null) return;
    final granted = await _ensurePermissions();
    if (!granted) {
      if (mounted) {
        showCustomSnackBar(context, 'printing.permission_denied'.tr());
      }
      return;
    }
    await _printThermal(mac);
  }

  Future<void> _printBuiltIn() =>
      _printThermal(PrinterDataSourceImpl.BUILT_IN_PRINTER_MAC);

  @override
  Widget build(BuildContext context) =>
      _sheetContent(context, context.locale.languageCode == 'ar');

  /// Share / Save PDF row: same PDF as print & preview (via the engine).
  Widget _shareSaveRow(bool busy) {
    Widget button({
      required Key key,
      required IconData icon,
      required String label,
      required void Function(BuildContext buttonContext) onTap,
    }) => Expanded(
      child: SizedBox(
        height: 48.h,
        child: Builder(
          builder: (buttonContext) => OutlinedButton.icon(
            key: key,
            onPressed: busy ? null : () => onTap(buttonContext),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.mainAppColor,
              side: BorderSide(color: AppColors.mainAppColor),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
            icon: Icon(icon),
            label: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextTheme.body2Bold.copyWith(
                color: AppColors.mainAppColor,
              ),
            ),
          ),
        ),
      ),
    );

    return Row(
      children: [
        button(
          key: const ValueKey('print_sheet_share'),
          icon: Icons.share_outlined,
          label: 'printing.share_pdf'.tr(),
          onTap: (c) => InvoicePdfActions.share(
            context,
            widget.invoice,
            origin: InvoicePdfActions.originOf(c),
          ),
        ),
        SizedBox(width: 10.w),
        button(
          key: const ValueKey('print_sheet_save'),
          icon: Icons.download_outlined,
          label: 'printing.save_pdf'.tr(),
          onTap: (_) => InvoicePdfActions.save(context, widget.invoice),
        ),
      ],
    );
  }

  Widget _paperInfo() {
    return Container(
      key: const ValueKey('print_sheet_paper'),
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: AppColors.mainAppColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Row(
        children: [
          Icon(
            Icons.straighten_rounded,
            size: 18.sp,
            color: AppColors.mainAppColor,
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              'printing.paper_from_designer'.tr(
                namedArgs: {'paper': receiptPaperLabel(_paper)},
              ),
              style: AppTextTheme.captionBold.copyWith(
                color: AppColors.mainAppColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sheetContent(BuildContext context, bool isAr) {
    final thermal = _paper.isThermal;
    return BlocConsumer<PrinterBloc, PrinterState>(
      listenWhen: (p, c) => p.printStatus != c.printStatus,
      listener: (context, state) {
        if (state.printStatus == Status.success) {
          showCustomSnackBar(context, 'printing.printed'.tr());
          Navigator.pop(context);
        } else if (state.printStatus == Status.failure) {
          showCustomSnackBar(
            context,
            state.errorMessage ?? 'printing.print_failed'.tr(),
          );
        }
      },
      builder: (context, state) {
        final busy = _capturing || state.printStatus == Status.loading;
        return SafeArea(
          // PRN-021: scrolls instead of overflowing on small / landscape screens.
          child: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 16.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 40.w,
                      height: 4.h,
                      decoration: BoxDecoration(
                        color: AppColors.grey.withValues(alpha: 0.4),
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                    ),
                  ),
                  SizedBox(height: 12.h),
                  Text(
                    'printing.title'.tr(),
                    style: AppTextTheme.titleSmallBold.copyWith(
                      color: AppColors.black,
                    ),
                  ),
                  SizedBox(height: 12.h),

                  Text(
                    'printing.paper_size'.tr(),
                    style: AppTextTheme.caption.copyWith(color: AppColors.grey),
                  ),
                  SizedBox(height: 6.h),
                  _paperInfo(),
                  if (!thermal) ...[
                    SizedBox(height: 6.h),
                    Text(
                      'printing.thermal_needs_roll'.tr(),
                      style: AppTextTheme.caption.copyWith(
                        color: AppColors.grey,
                      ),
                    ),
                  ],
                  SizedBox(height: 12.h),

                  if (state.isBuiltInPrinter && thermal)
                    Padding(
                      padding: EdgeInsets.only(bottom: 12.h),
                      child: SizedBox(
                        height: 48.h,
                        child: ElevatedButton.icon(
                          onPressed: busy ? null : _printBuiltIn,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.tealAccentColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                          ),
                          icon: Icon(Icons.print, color: Colors.white),
                          label: Text(
                            'printing.built_in_print'.tr(),
                            style: AppTextTheme.body2Bold.copyWith(
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),

                  if (thermal) ...[
                    Row(
                      children: [
                        Text(
                          'printing.select_printer'.tr(),
                          style: AppTextTheme.caption.copyWith(
                            color: AppColors.grey,
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          onPressed: busy
                              ? null
                              : () => context.read<PrinterBloc>().add(
                                  const LoadPairedDevices(),
                                ),
                          icon: Icon(
                            Icons.refresh,
                            size: 20.sp,
                            color: AppColors.mainAppColor,
                          ),
                        ),
                      ],
                    ),
                    _deviceList(context, state),
                    SizedBox(height: 16.h),
                  ],

                  SizedBox(
                    height: 48.h,
                    child: ElevatedButton.icon(
                      key: const ValueKey('print_sheet_pdf'),
                      onPressed: busy ? null : _printPdf,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.mainAppColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                      ),
                      icon: const Icon(
                        Icons.picture_as_pdf_outlined,
                        color: Colors.white,
                      ),
                      label: Text(
                        'printing.pdf_print'.tr(),
                        style: AppTextTheme.body2Bold.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 10.h),

                  SizedBox(
                    height: 48.h,
                    child: OutlinedButton.icon(
                      key: const ValueKey('print_sheet_preview'),
                      onPressed: busy ? null : _preview,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.mainAppColor,
                        side: BorderSide(color: AppColors.mainAppColor),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                      ),
                      icon: const Icon(Icons.visibility_outlined),
                      label: Text(
                        'printing.preview'.tr(),
                        style: AppTextTheme.body2Bold.copyWith(
                          color: AppColors.mainAppColor,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 10.h),
                  _shareSaveRow(busy),

                  if (thermal) ...[
                    SizedBox(height: 10.h),
                    SizedBox(
                      height: 48.h,
                      child: OutlinedButton.icon(
                        onPressed: (_selectedMac == null || busy)
                            ? null
                            : _printBluetooth,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.mainAppColor,
                          side: BorderSide(color: AppColors.mainAppColor),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                        ),
                        icon: busy
                            ? SizedBox(
                                width: 18.w,
                                height: 18.w,
                                child: CircularProgressIndicator(
                                  color: AppColors.mainAppColor,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.bluetooth),
                        label: Text(
                          busy
                              ? 'printing.printing'.tr()
                              : 'printing.bluetooth_print'.tr(),
                          style: AppTextTheme.body2Bold.copyWith(
                            color: AppColors.mainAppColor,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _deviceList(BuildContext context, PrinterState state) {
    if (state.devicesStatus == Status.loading) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 20.h),
        child: const Center(child: CircularProgressIndicator()),
      );
    }
    if (state.devicesStatus == Status.failure) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 16.h),
        child: Text(
          state.errorMessage ?? 'printing.no_bluetooth'.tr(),
          textAlign: TextAlign.center,
          style: AppTextTheme.caption.copyWith(color: AppColors.red),
        ),
      );
    }
    if (state.devices.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 16.h),
        child: Text(
          'printing.no_printers'.tr(),
          textAlign: TextAlign.center,
          style: AppTextTheme.caption.copyWith(color: AppColors.grey),
        ),
      );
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
          final selected = d.macAdress == _selectedMac;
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
                ? Icon(Icons.check_circle, color: AppColors.mainAppColor)
                : null,
            onTap: () => setState(() => _selectedMac = d.macAdress),
          );
        },
      ),
    );
  }
}
