part of '../../document_printing_imports.dart';

class DocumentPrintSheet extends StatefulWidget {
  const DocumentPrintSheet({super.key, required this.job});

  final DocumentPrintJob job;

  static Future<void> show(BuildContext context, DocumentPrintJob job) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        backgroundColor: AppColors.whiteColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
        ),
        builder: (_) => MultiBlocProvider(
          providers: [
            BlocProvider(create: (_) => GetIt.instance<PrinterBloc>()),
            BlocProvider(create: (_) => GetIt.instance<DocumentPrintBloc>()),
          ],
          child: DocumentPrintSheet(job: job),
        ),
      );

  @override
  State<DocumentPrintSheet> createState() => _DocumentPrintSheetState();
}

class _DocumentPrintSheetState extends State<DocumentPrintSheet> {
  String? _selectedMac;

  DocumentPrintJob get job => widget.job;

  DocumentRasterizer get _rasterizer => OverlayDocumentRasterizer(context);

  @override
  void initState() {
    super.initState();
    final target = GetIt.instance<DocumentPrintPrefs>().target;
    if (target?.kind == DocumentPrinterKind.bluetooth) {
      _selectedMac = target!.mac;
    }
    if (job.paper.isThermal) _loadPrinters();
  }

  Future<void> _loadPrinters() async {
    final bloc = context.read<PrinterBloc>();
    final access = await GetIt.instance<BluetoothAccessGate>().ensure();
    if (!mounted) return;
    if (access != BluetoothAccess.granted) {
      bloc.add(const PrinterPermissionDenied());
      return;
    }
    bloc
      ..add(const LoadPairedDevices())
      ..add(const CheckBuiltInPrinter());
  }

  void _print(DocumentPrinterTarget target) =>
      context.read<DocumentPrintBloc>().add(
        DocumentPrintRequested(
          job: job,
          rasterizer: _rasterizer,
          target: target,
        ),
      );

  void _printBluetooth() {
    final mac = _selectedMac;
    if (mac == null) return;
    final devices = context.read<PrinterBloc>().state.devices;
    final name = devices.where((d) => d.macAdress == mac).firstOrNull?.name;
    _print(DocumentPrinterTarget.bluetooth(mac: mac, name: name ?? ''));
  }

  Future<void> _onState(BuildContext context, DocumentPrintState state) async {
    if (state.status == Status.success) {
      switch (state.action) {
        case DocumentPrintAction.print:
          showCustomSnackBar(
            context,
            'printing.printed'.tr(),
            type: AppSnackBarType.success,
          );
          Navigator.of(context).pop();
        case DocumentPrintAction.save:
          showCustomSnackBar(
            context,
            'document_printing.pdf_saved'.tr(),
            type: AppSnackBarType.success,
          );
        case DocumentPrintAction.preview:
          final pdf = state.preview;
          if (pdf == null) return;
          await Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) =>
                  DocumentPreviewScreen(pdf: pdf, fileName: job.fileName),
            ),
          );
        default:
          break;
      }
    } else if (state.status == Status.failure && state.permissionBlocked) {
      await PermissionSettingsPrompt.show(
        context,
        messageKey: 'permission.bluetooth_settings',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<DocumentPrintBloc, DocumentPrintState>(
      listenWhen: (p, c) => p.seq != c.seq,
      listener: _onState,
      builder: (context, docState) => BlocBuilder<PrinterBloc, PrinterState>(
        builder: (context, printers) => DocumentPrintSheetBody(
          paper: job.paper,
          printers: printers,
          state: docState,
          selectedMac: _selectedMac,
          onSelectMac: (mac) => setState(() => _selectedMac = mac),
          onRefresh: _loadPrinters,
          onPrintBuiltIn: () => _print(const DocumentPrinterTarget.builtIn()),
          onPrintBluetooth: _printBluetooth,
          onPrintSystem: () => _print(const DocumentPrinterTarget.system()),
          onPreview: () => context.read<DocumentPrintBloc>().add(
            DocumentPreviewRequested(job: job, rasterizer: _rasterizer),
          ),
          onShare: () => context.read<DocumentPrintBloc>().add(
            DocumentShareRequested(job: job, rasterizer: _rasterizer),
          ),
          onSave: () => context.read<DocumentPrintBloc>().add(
            DocumentSaveRequested(job: job, rasterizer: _rasterizer),
          ),
          onRetry: () => context.read<DocumentPrintBloc>().add(
            const DocumentRetryRequested(),
          ),
        ),
      ),
    );
  }
}
