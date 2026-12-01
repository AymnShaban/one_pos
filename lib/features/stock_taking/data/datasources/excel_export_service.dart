import 'dart:developer' as dev;
import 'dart:math';
import 'dart:typed_data';
import 'package:easy_localization/easy_localization.dart';
import 'package:excel/excel.dart';
import 'package:file_picker/file_picker.dart';
import '../../../../core/utils/quantity.dart';
import '../models/invoice_product.dart';

class ExcelExportService {
  Future<String?> exportInvoice({
    required List<InvoiceProduct> products,
  }) async {
    try {
      final excel = Excel.createExcel();
      final sheet = excel['Invoice'];

      final headerStyle = CellStyle(
        bold: true,
        fontSize: 14,
        horizontalAlign: HorizontalAlign.Center,
        verticalAlign: VerticalAlign.Center,
      );
      final dataStyle = CellStyle(
        horizontalAlign: HorizontalAlign.Center,
        verticalAlign: VerticalAlign.Center,
      );
      final diffSurplusStyle = CellStyle(
        horizontalAlign: HorizontalAlign.Center,
        verticalAlign: VerticalAlign.Center,
        backgroundColorHex: ExcelColor.fromHexString('#C8E6C9'),
      );
      final diffShortageStyle = CellStyle(
        horizontalAlign: HorizontalAlign.Center,
        verticalAlign: VerticalAlign.Center,
        backgroundColorHex: ExcelColor.fromHexString('#FFCDD2'),
      );

      final headers = [
        '#',
        'stock_taking.export_item'.tr(),
        'stock_taking.export_barcode'.tr(),
        'stock_taking.export_stock'.tr(),
        'stock_taking.export_real_qty'.tr(),
        'stock_taking.export_diff'.tr(),
      ];
      for (int c = 0; c < headers.length; c++) {
        final cell = sheet.cell(
          CellIndex.indexByColumnRow(columnIndex: c, rowIndex: 0),
        );
        cell.value = TextCellValue(headers[c]);
        cell.cellStyle = headerStyle;
      }

      for (int i = 0; i < products.length; i++) {
        final p = products[i];
        final rowIndex = i + 1;

        sheet.cell(
            CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: rowIndex),
          )
          ..value = IntCellValue(i + 1)
          ..cellStyle = dataStyle;

        final name = p.productArName.isNotEmpty
            ? p.productArName
            : (p.productEnName.isNotEmpty ? p.productEnName : p.barcode);
        sheet.cell(
            CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: rowIndex),
          )
          ..value = TextCellValue(name)
          ..cellStyle = dataStyle;

        sheet.cell(
            CellIndex.indexByColumnRow(columnIndex: 2, rowIndex: rowIndex),
          )
          ..value = TextCellValue(p.barcode)
          ..cellStyle = dataStyle;

        sheet.cell(
            CellIndex.indexByColumnRow(columnIndex: 3, rowIndex: rowIndex),
          )
          ..value = DoubleCellValue(Quantity.round(p.stockQuantity).toDouble())
          ..cellStyle = dataStyle;

        sheet.cell(
            CellIndex.indexByColumnRow(columnIndex: 4, rowIndex: rowIndex),
          )
          ..value = DoubleCellValue(Quantity.round(p.realQuantity).toDouble())
          ..cellStyle = dataStyle;

        final diff = p.diff;
        sheet.cell(
            CellIndex.indexByColumnRow(columnIndex: 5, rowIndex: rowIndex),
          )
          ..value = DoubleCellValue(diff.toDouble())
          ..cellStyle = diff > 0
              ? diffSurplusStyle
              : diff < 0
              ? diffShortageStyle
              : dataStyle;
      }

      final summaryRowIndex = products.length + 2;
      final summaryStyle = CellStyle(
        bold: true,
        fontSize: 12,
        horizontalAlign: HorizontalAlign.Center,
      );

      final totalReal = Quantity.sum(products.map((p) => p.realQuantity));
      final totalStock = Quantity.sum(products.map((p) => p.stockQuantity));
      final totalDiff = Quantity.difference(totalReal, totalStock);

      sheet.cell(
          CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: summaryRowIndex),
        )
        ..value = TextCellValue(
          'stock_taking.export_item_count'.tr(args: ['${products.length}']),
        )
        ..cellStyle = summaryStyle;
      sheet.cell(
          CellIndex.indexByColumnRow(columnIndex: 3, rowIndex: summaryRowIndex),
        )
        ..value = DoubleCellValue(totalStock.toDouble())
        ..cellStyle = summaryStyle;
      sheet.cell(
          CellIndex.indexByColumnRow(columnIndex: 4, rowIndex: summaryRowIndex),
        )
        ..value = DoubleCellValue(totalReal.toDouble())
        ..cellStyle = summaryStyle;
      sheet.cell(
          CellIndex.indexByColumnRow(columnIndex: 5, rowIndex: summaryRowIndex),
        )
        ..value = DoubleCellValue(totalDiff.toDouble())
        ..cellStyle = summaryStyle;

      final fileBytes = excel.encode();
      if (fileBytes == null) return null;
      final uint8Bytes = Uint8List.fromList(fileBytes);

      final now = DateTime.now();
      final random = Random().nextInt(10000);
      final dateStr = '${now.day}-${now.month}-${now.year}';
      final fileName = '($dateStr $random).xlsx';

      final outputPath = await FilePicker.platform.saveFile(
        dialogTitle: 'stock_taking.export_dialog_title'.tr(),
        fileName: fileName,
        type: FileType.custom,
        allowedExtensions: ['xlsx'],
        bytes: uint8Bytes,
      );

      return outputPath ?? fileName;
    } catch (e, st) {
      dev.log(
        'Error exporting Excel: $e',
        stackTrace: st,
        name: 'barren-export',
      );
      return null;
    }
  }
}
