part of '../../../document_printing_imports.dart';

class DocumentPrintBloc extends Bloc<DocumentPrintEvent, DocumentPrintState> {
  DocumentPrintBloc({
    required DocumentOutputPort port,
    required DocumentPrintPrefs prefs,
    required BluetoothAccessGate access,
  }) : _port = port,
       _prefs = prefs,
       _access = access,
       super(const DocumentPrintState()) {
    on<DocumentShareRequested>(_onShare);
    on<DocumentSaveRequested>(_onSave);
    on<DocumentPreviewRequested>(_onPreview);
    on<DocumentPrintRequested>(_onPrint);
    on<DocumentAutoPrintRequested>(_onAutoPrint);
    on<DocumentRetryRequested>(_onRetry);
  }

  final DocumentOutputPort _port;
  final DocumentPrintPrefs _prefs;
  final BluetoothAccessGate _access;

  final Set<String> _autoHandled = {};
  DocumentJobEvent? _last;
  bool _busy = false;

  static const String renderFailedKey = 'document_printing.render_failed';
  static const String printFailedKey = 'document_printing.print_failed';
  static const String shareFailedKey = 'document_printing.share_failed';
  static const String saveFailedKey = 'document_printing.save_failed';
  static const String thermalNeedsRollKey = 'printing.thermal_needs_roll';
  static const String permissionDeniedKey = 'printing.permission_denied';

  Future<void> _guarded(
    DocumentJobEvent event,
    DocumentPrintAction action,
    Emitter<DocumentPrintState> emit,
    Future<void> Function(ReceiptRaster raster) body, {
    String failureKey = printFailedKey,
    Future<bool> Function()? precheck,
  }) async {
    if (_busy) return;
    _busy = true;
    _last = event;
    emit(state.busy(action));
    try {
      if (precheck != null && !await precheck()) return;
      ReceiptRaster? raster;
      try {
        raster = await event.rasterizer.rasterize(event.job);
      } catch (_) {
        raster = null;
      }
      if (raster == null) {
        emit(state.failed(action, key: renderFailedKey, canRetry: true));
        return;
      }
      await body(raster);
    } catch (_) {
      emit(state.failed(action, key: failureKey, canRetry: true));
    } finally {
      _busy = false;
    }
  }

  Future<void> _onShare(
    DocumentShareRequested event,
    Emitter<DocumentPrintState> emit,
  ) => _guarded(event, DocumentPrintAction.share, emit, (raster) async {
    final pdf = await _port.pdf(raster, event.job.paper);
    await _port.share(pdf, name: event.job.fileName, origin: event.origin);
    emit(state.done(DocumentPrintAction.share));
  }, failureKey: shareFailedKey);

  Future<void> _onSave(
    DocumentSaveRequested event,
    Emitter<DocumentPrintState> emit,
  ) => _guarded(event, DocumentPrintAction.save, emit, (raster) async {
    final pdf = await _port.pdf(raster, event.job.paper);
    final saved = await _port.save(pdf, name: event.job.fileName);
    emit(
      saved
          ? state.done(DocumentPrintAction.save)
          : state.idle(DocumentPrintAction.save),
    );
  }, failureKey: saveFailedKey);

  Future<void> _onPreview(
    DocumentPreviewRequested event,
    Emitter<DocumentPrintState> emit,
  ) => _guarded(event, DocumentPrintAction.preview, emit, (raster) async {
    final pdf = await _port.pdf(raster, event.job.paper);
    emit(state.done(DocumentPrintAction.preview, preview: pdf));
  });

  Future<void> _onPrint(
    DocumentPrintRequested event,
    Emitter<DocumentPrintState> emit,
  ) => _print(event, event.target, DocumentPrintAction.print, emit);

  Future<void> _onAutoPrint(
    DocumentAutoPrintRequested event,
    Emitter<DocumentPrintState> emit,
  ) async {
    final job = event.job;
    if (job.isEmpty || !_autoHandled.add(job.id)) return;
    if (!_prefs.autoPrint(job.type)) return;
    var target = _prefs.target;
    if (target == null) {
      emit(state.idle(DocumentPrintAction.autoPrint, needsPrinterChoice: true));
      return;
    }
    if (target.isThermal && !job.paper.isThermal) {
      target = const DocumentPrinterTarget.system();
    }
    await _print(event, target, DocumentPrintAction.autoPrint, emit);
  }

  Future<void> _onRetry(
    DocumentRetryRequested event,
    Emitter<DocumentPrintState> emit,
  ) async {
    final last = _last;
    if (last == null || _busy || state.status != Status.failure) return;
    add(last is DocumentAutoPrintRequested ? _asManual(last) : last);
  }

  DocumentJobEvent _asManual(DocumentAutoPrintRequested e) {
    final target = _prefs.target ?? const DocumentPrinterTarget.system();
    return DocumentPrintRequested(
      job: e.job,
      rasterizer: e.rasterizer,
      target: target.isThermal && !e.job.paper.isThermal
          ? const DocumentPrinterTarget.system()
          : target,
    );
  }

  Future<void> _print(
    DocumentJobEvent event,
    DocumentPrinterTarget target,
    DocumentPrintAction action,
    Emitter<DocumentPrintState> emit,
  ) async {
    final job = event.job;
    Future<bool> precheck() async {
      if (!target.isThermal) return true;
      if (!job.paper.isThermal) {
        emit(state.failed(action, key: thermalNeedsRollKey));
        return false;
      }
      final access = await _access.ensure();
      if (access == BluetoothAccess.granted) return true;
      emit(
        state.failed(
          action,
          key: permissionDeniedKey,
          permissionBlocked: access == BluetoothAccess.permanentlyDenied,
        ),
      );
      return false;
    }

    await _guarded(event, action, emit, (raster) async {
      if (!target.isThermal) {
        final printed = await _port.printToSystem(
          raster,
          job.paper,
          name: job.fileName,
        );
        if (printed) await _prefs.setTarget(target);
        emit(printed ? state.done(action) : state.idle(action));
        return;
      }
      final bytes = await _port.escPos(raster, job.paper);
      if (bytes == null) {
        emit(state.failed(action, key: renderFailedKey, canRetry: true));
        return;
      }
      final error = await _port.sendThermal(target.mac, bytes);
      if (error != null) {
        emit(state.failed(action, message: error, canRetry: true));
        return;
      }
      await _prefs.setTarget(target);
      emit(state.done(action));
    }, precheck: precheck);
  }
}
