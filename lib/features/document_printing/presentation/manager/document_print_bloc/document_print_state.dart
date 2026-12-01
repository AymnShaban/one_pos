part of '../../../document_printing_imports.dart';

enum DocumentPrintAction { none, share, save, preview, print, autoPrint }

class DocumentPrintState extends Equatable {
  const DocumentPrintState({
    this.status = Status.initial,
    this.action = DocumentPrintAction.none,
    this.errorKey,
    this.errorMessage,
    this.preview,
    this.needsPrinterChoice = false,
    this.permissionBlocked = false,
    this.canRetry = false,
    this.seq = 0,
  });

  final Status status;

  final DocumentPrintAction action;

  final String? errorKey;

  final String? errorMessage;

  final ReceiptPdf? preview;

  final bool needsPrinterChoice;

  final bool permissionBlocked;

  final bool canRetry;

  final int seq;

  bool get isBusy => status == Status.loading;

  String? get error => errorMessage ?? errorKey?.tr();

  DocumentPrintState busy(DocumentPrintAction action) =>
      DocumentPrintState(status: Status.loading, action: action, seq: seq);

  DocumentPrintState done(DocumentPrintAction action, {ReceiptPdf? preview}) =>
      DocumentPrintState(
        status: Status.success,
        action: action,
        preview: preview,
        seq: seq + 1,
      );

  DocumentPrintState idle(
    DocumentPrintAction action, {
    bool needsPrinterChoice = false,
  }) => DocumentPrintState(
    action: action,
    needsPrinterChoice: needsPrinterChoice,
    seq: seq + 1,
  );

  DocumentPrintState failed(
    DocumentPrintAction action, {
    String? key,
    String? message,
    bool canRetry = false,
    bool permissionBlocked = false,
  }) => DocumentPrintState(
    status: Status.failure,
    action: action,
    errorKey: key,
    errorMessage: message,
    canRetry: canRetry,
    permissionBlocked: permissionBlocked,
    seq: seq + 1,
  );

  @override
  List<Object?> get props => [
    status,
    action,
    errorKey,
    errorMessage,
    preview?.bytes,
    needsPrinterChoice,
    permissionBlocked,
    canRetry,
    seq,
  ];
}
