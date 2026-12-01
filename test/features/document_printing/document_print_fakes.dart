import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:one_pos/features/document_printing/document_printing_imports.dart';
import 'package:one_pos/features/new_invoice/new_invoice_imports.dart'
    show ReceiptPdf, ReceiptRaster;
import 'package:one_pos/features/receipt_designer/data/datasources/receipt_template_store.dart';
import 'package:pdf/pdf.dart';

ReceiptRaster fakeRaster() => ReceiptRaster(
  png: Uint8List.fromList([1, 2, 3]),
  widthPx: 10,
  heightPx: 20,
);

ReceiptPdf fakePdf() => (
  bytes: Uint8List.fromList([9]),
  format: PdfPageFormat.roll80,
  pageCount: 1,
  contentWidth: 72.0,
);

DocumentPrintJob testJob({
  ReceiptPaperWidth paper = ReceiptPaperWidth.mm80,
  bool isEmpty = false,
  String reference = 'r1',
  bool isAr = true,
}) => DocumentPrintJob(
  type: PrintableDocumentType.vouchersMovementReport,
  context: DocumentContext(
    paper: paper,
    isAr: isAr,
    company: const CompanyReceiptConfig(name: 'ACME'),
    generatedAt: DateTime(2026, 11, 26, 14, 30),
  ),
  reference: reference,
  isEmpty: isEmpty,
  builder: (c) => const SizedBox(),
);

class FakeRasterizer implements DocumentRasterizer {
  FakeRasterizer({this.fail = false});

  bool fail;
  int calls = 0;

  @override
  Future<ReceiptRaster?> rasterize(DocumentPrintJob job) async {
    calls++;
    return fail ? null : fakeRaster();
  }
}

class FakeAccess implements BluetoothAccessGate {
  BluetoothAccess result = BluetoothAccess.granted;
  int calls = 0;

  @override
  Future<BluetoothAccess> ensure() async {
    calls++;
    return result;
  }
}

class FakePort implements DocumentOutputPort {
  int pdfs = 0;
  int shares = 0;
  int saves = 0;
  int systemPrints = 0;
  final List<String> thermalMacs = [];
  String? thermalError;
  bool systemResult = true;
  bool systemPrintError = false;
  bool saveResult = true;
  bool escPosNull = false;
  Completer<void>? thermalGate;

  @override
  Future<ReceiptPdf> pdf(ReceiptRaster raster, ReceiptPaperWidth paper) async {
    pdfs++;
    return fakePdf();
  }

  @override
  Future<List<int>?> escPos(
    ReceiptRaster raster,
    ReceiptPaperWidth paper,
  ) async => escPosNull ? null : [0x1b, 0x40];

  @override
  Future<String?> sendThermal(String mac, List<int> bytes) async {
    thermalMacs.add(mac);
    await thermalGate?.future;
    return thermalError;
  }

  @override
  Future<bool> printToSystem(
    ReceiptRaster raster,
    ReceiptPaperWidth paper, {
    required String name,
  }) async {
    systemPrints++;
    if (systemPrintError) throw StateError('printer offline');
    return systemResult;
  }

  @override
  Future<void> share(
    ReceiptPdf pdf, {
    required String name,
    ui.Rect? origin,
  }) async {
    shares++;
  }

  @override
  Future<bool> save(ReceiptPdf pdf, {required String name}) async {
    saves++;
    return saveResult;
  }
}

class ThrowingStore implements KeyValueStore {
  @override
  String? read(String key) => throw StateError('closed');

  @override
  Future<void> write(String key, String value) async =>
      throw StateError('closed');

  @override
  Future<void> delete(String key) async => throw StateError('closed');
}

DocumentPrintPrefs memoryPrefs([KeyValueStore? kv, String company = 'acme']) =>
    DocumentPrintPrefs(
      kv: kv ?? InMemoryKeyValueStore(),
      companyKey: () => company,
    );
