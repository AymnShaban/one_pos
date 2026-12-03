import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;

import 'package:one_pos/core/utils/app_date_format.dart';
import 'dart:typed_data';
import 'dart:ui' as ui show Rect;

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_it/get_it.dart';
import 'package:image/image.dart' as img;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:permission_handler/permission_handler.dart';
import 'package:printing/printing.dart';

import '../../core/bloc/paginated_bloc/paginated_bloc.dart' show Status;
import '../../core/constants/app_colors.dart';
import '../../core/errors/failure.dart';
import '../../core/permissions/bluetooth_permissions.dart';
import '../../core/theme/app_text_theme.dart';
import '../../core/widgets/custom_snack_bar.dart';
import '../../core/widgets/feedback/app_snack_bar.dart'
    show AppSnackBar, AppSnackBarType;
import '../../core/widgets/gradient_app_bar.dart' show AppBarIconButton;
import '../../core/permissions/permission_settings_prompt.dart';
import '../new_invoice/new_invoice_imports.dart'
    show
        InvoicePrintEngine,
        ReceiptBuilder,
        ReceiptPdf,
        ReceiptRaster,
        ReceiptCaptureBoundary,
        PrinterDataSource,
        PrinterDataSourceImpl,
        PrinterBloc,
        PrinterState,
        LoadPairedDevices,
        CheckBuiltInPrinter,
        PrinterPermissionDenied;
import '../receipt_designer/data/datasources/receipt_template_store.dart';
import '../receipt_designer/data/models/company_receipt_config.dart';
import '../receipt_designer/data/models/receipt_branding.dart';
import '../receipt_designer/data/models/receipt_template.dart';
import '../receipt_designer/presentation/widgets/receipt_dashed_line.dart';
import '../receipt_designer/presentation/widgets/receipt_signature_block.dart';

export '../receipt_designer/data/models/company_receipt_config.dart';
export '../receipt_designer/data/models/receipt_template.dart'
    show ReceiptPaperWidth;

part 'data/models/printable_document_type.dart';
part 'data/models/document_filter_entry.dart';
part 'data/models/document_printer_target.dart';
part 'data/models/document_context.dart';
part 'data/models/document_print_job.dart';
part 'data/datasources/document_print_prefs.dart';
part 'data/datasources/document_pdf_builder.dart';
part 'data/datasources/document_output_port.dart';
part 'data/datasources/document_rasterizer.dart';
part 'data/datasources/bluetooth_access_gate.dart';
part 'presentation/manager/document_print_bloc/document_print_event.dart';
part 'presentation/manager/document_print_bloc/document_print_state.dart';
part 'presentation/manager/document_print_bloc/document_print_bloc.dart';
part 'presentation/manager/document_print_settings_bloc/document_print_settings_bloc.dart';
part 'presentation/widgets/layout/document_typography.dart';
part 'presentation/widgets/layout/document_page.dart';
part 'presentation/widgets/layout/document_header.dart';
part 'presentation/widgets/layout/document_blocks.dart';
part 'presentation/widgets/layout/document_table.dart';
part 'presentation/widgets/document_print_actions.dart';
part 'presentation/widgets/document_print_sheet.dart';
part 'presentation/widgets/document_print_sheet_body.dart';
part 'presentation/screens/document_preview_screen.dart';
part 'presentation/screens/document_print_settings_screen.dart';
