import 'dart:convert';

import 'receipt_enums.dart';
import 'receipt_layout.dart';
import 'receipt_spacing.dart';

export 'receipt_enums.dart';
export 'receipt_layout.dart';
export 'receipt_spacing.dart';

part 'receipt_template_codec.dart';
part 'receipt_default_template.dart';

class ReceiptTemplateDecodeResult {
  final ReceiptTemplate template;
  final bool usedDefault;
  final String? error;
  final List<String> warnings;

  const ReceiptTemplateDecodeResult(
    this.template, {
    this.usedDefault = false,
    this.error,
    this.warnings = const [],
  });

  bool get hasError => error != null;
}

class ReceiptTemplate {
  static const int currentSchemaVersion = 2;

  final int schemaVersion;
  final String name;
  final ReceiptPaperWidth paperWidth;
  final ReceiptStyle style;
  final List<ReceiptRow> rows;

  final int elementSpacing;

  static const String defaultLogoAsset =
      'assets/images/receipt_default_logo.png';

  final bool useDefaultLogo;

  const ReceiptTemplate({
    this.schemaVersion = currentSchemaVersion,
    this.name = 'Default',
    this.paperWidth = ReceiptPaperWidth.mm80,
    this.style = ReceiptStyle.classic,
    this.rows = const [],
    this.elementSpacing = ReceiptSpacing.normal,
    this.useDefaultLogo = false,
  });

  List<ReceiptElement> get elements => [for (final r in rows) ...r.elements];

  ReceiptTemplate copyWith({
    String? name,
    ReceiptPaperWidth? paperWidth,
    ReceiptStyle? style,
    List<ReceiptRow>? rows,
    int? elementSpacing,
    bool? useDefaultLogo,
  }) => ReceiptTemplate(
    schemaVersion: currentSchemaVersion,
    name: name ?? this.name,
    paperWidth: paperWidth ?? this.paperWidth,
    style: style ?? this.style,
    rows: rows ?? this.rows,
    elementSpacing: ReceiptSpacing.clamp(elementSpacing ?? this.elementSpacing),
    useDefaultLogo: useDefaultLogo ?? this.useDefaultLogo,
  );

  Map<String, dynamic> toJson() => {
    'schemaVersion': schemaVersion,
    'name': name,
    'paperWidth': paperWidth.name,
    'style': style.name,
    'elementSpacing': elementSpacing,
    'defaultLogo': useDefaultLogo,
    'rows': rows.map((r) => r.toJson()).toList(),
  };

  String encode() => jsonEncode(toJson());

  static ReceiptTemplate decode(String? raw, {ReceiptPaperWidth? width}) =>
      tryDecode(raw, width: width).template;

  static ReceiptTemplateDecodeResult tryDecode(
    String? raw, {
    ReceiptPaperWidth? width,
  }) => _tryDecodeTemplate(raw, width: width);

  static List<ReceiptRow> migrateElements(
    List<ReceiptElement> elements, {
    int offset = 0,
  }) => [
    for (var i = 0; i < elements.length; i++)
      ReceiptRow.single('row_mig_${i + offset}_${elements[i].id}', elements[i]),
  ];

  static ReceiptTemplate defaultTemplate({ReceiptPaperWidth? width}) =>
      _buildDefaultTemplate(width);

  static const double defaultLogoHeight = 64;
  static const int defaultTopGap = 3;
  static const int defaultLogoGap = 6;
}
