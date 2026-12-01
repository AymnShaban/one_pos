part of '../../new_invoice_imports.dart';

class PrintReceiptSheet extends StatefulWidget {
  final InvoiceDetailsModel invoice;

  const PrintReceiptSheet({super.key, required this.invoice});

  @override
  State<PrintReceiptSheet> createState() => _PrintReceiptSheetState();
}

class _PrintReceiptSheetState extends State<PrintReceiptSheet> {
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

  Future<void> _loadPrinters() async {
    final bloc = context.read<PrinterBloc>();
    var access = _BluetoothAccess.granted;
    try {
      access = await _ensurePermissions();
    } catch (_) {}
    if (!mounted) return;
    if (access != _BluetoothAccess.granted) {
      bloc.add(const PrinterPermissionDenied());
      if (access == _BluetoothAccess.permanentlyDenied) {
        await PermissionSettingsPrompt.show(
          context,
          messageKey: 'permission.bluetooth_settings',
        );
      }
      return;
    }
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

  Future<_BluetoothAccess> _ensurePermissions() async {
    final statuses = await bluetoothPrinterPermissions().request();
    if (statuses.values.every((s) => s.isGranted || s.isLimited)) {
      return _BluetoothAccess.granted;
    }
    return statuses.values.any((s) => s.isPermanentlyDenied || s.isRestricted)
        ? _BluetoothAccess.permanentlyDenied
        : _BluetoothAccess.denied;
  }

  Future<void> _withRaster(
    Future<void> Function(ReceiptRaster raster) action,
  ) async {
    if (_capturing) return;
    final isAr = context.isArabic;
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

  Future<void> _printThermal(String mac) async {
    final isAr = context.isArabic;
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
    final access = await _ensurePermissions();
    if (access != _BluetoothAccess.granted) {
      if (!mounted) return;
      if (access == _BluetoothAccess.permanentlyDenied) {
        await PermissionSettingsPrompt.show(
          context,
          messageKey: 'permission.bluetooth_settings',
        );
      } else {
        showCustomSnackBar(context, 'printing.permission_denied'.tr());
      }
      return;
    }
    await _printThermal(mac);
  }

  Future<void> _printBuiltIn() =>
      _printThermal(PrinterDataSourceImpl.BUILT_IN_PRINTER_MAC);

  @override
  Widget build(BuildContext context) {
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
      builder: (context, state) => _PrintSheetBody(
        invoice: widget.invoice,
        paper: _paper,
        state: state,
        busy: _capturing || state.printStatus == Status.loading,
        selectedMac: _selectedMac,
        onSelectMac: (mac) => setState(() => _selectedMac = mac),
        onRefresh: _loadPrinters,
        onPrintBuiltIn: _printBuiltIn,
        onPrintPdf: _printPdf,
        onPreview: _preview,
        onPrintBluetooth: _printBluetooth,
      ),
    );
  }
}

enum _BluetoothAccess { granted, denied, permanentlyDenied }
