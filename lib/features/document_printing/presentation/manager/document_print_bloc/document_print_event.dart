part of '../../../document_printing_imports.dart';

sealed class DocumentPrintEvent {
  const DocumentPrintEvent();
}

sealed class DocumentJobEvent extends DocumentPrintEvent {
  const DocumentJobEvent({required this.job, required this.rasterizer});

  final DocumentPrintJob job;

  final DocumentRasterizer rasterizer;
}

class DocumentShareRequested extends DocumentJobEvent {
  const DocumentShareRequested({
    required super.job,
    required super.rasterizer,
    this.origin,
  });

  final ui.Rect? origin;
}

class DocumentSaveRequested extends DocumentJobEvent {
  const DocumentSaveRequested({required super.job, required super.rasterizer});
}

class DocumentPreviewRequested extends DocumentJobEvent {
  const DocumentPreviewRequested({
    required super.job,
    required super.rasterizer,
  });
}

class DocumentPrintRequested extends DocumentJobEvent {
  const DocumentPrintRequested({
    required super.job,
    required super.rasterizer,
    required this.target,
  });

  final DocumentPrinterTarget target;
}

class DocumentAutoPrintRequested extends DocumentJobEvent {
  const DocumentAutoPrintRequested({
    required super.job,
    required super.rasterizer,
  });
}

class DocumentRetryRequested extends DocumentPrintEvent {
  const DocumentRetryRequested();
}
