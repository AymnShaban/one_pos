part of '../../document_printing_imports.dart';

class DocumentContext {
  const DocumentContext({
    required this.paper,
    required this.isAr,
    required this.company,
    required this.generatedAt,
    this.logoAsset = '',
    this.rtl,
  });

  final ReceiptPaperWidth paper;

  final bool isAr;

  final CompanyReceiptConfig company;

  final DateTime generatedAt;

  final String logoAsset;

  final bool? rtl;

  bool get isRtl => rtl ?? isAr;

  bool get isThermal => paper.isThermal;

  bool get isNarrow => paper == ReceiptPaperWidth.mm58;

  double get width => paper.dots.toDouble();

  DocumentTypography get type => DocumentTypography.of(paper);

  bool get hasLogo => company.logoPath.isNotEmpty || logoAsset.isNotEmpty;

  ImageProvider? get logo {
    if (company.logoPath.isNotEmpty) return FileImage(File(company.logoPath));
    if (logoAsset.isNotEmpty) return AssetImage(logoAsset);
    return null;
  }

  String get generatedAtText =>
      '${DocumentDates.day(generatedAt)}  '
      '${DocumentDates.two(generatedAt.hour)}:'
      '${DocumentDates.two(generatedAt.minute)}';

  static DocumentContext load(
    ReceiptTemplateStore store, {
    required bool isAr,
    bool? rtl,
    DateTime? now,
  }) {
    final template = store.loadForPrint().template;
    return DocumentContext(
      paper: template.paperWidth,
      isAr: isAr,
      company: store.loadCompany(),
      generatedAt: now ?? DateTime.now(),
      rtl: rtl,
      logoAsset: template.useDefaultLogo
          ? ReceiptTemplate.defaultLogoAsset
          : '',
    );
  }

  DocumentContext withPaper(ReceiptPaperWidth paper) => DocumentContext(
    paper: paper,
    isAr: isAr,
    company: company,
    generatedAt: generatedAt,
    logoAsset: logoAsset,
    rtl: rtl,
  );
}

class DocumentDates {
  const DocumentDates._();

  static String two(int v) => v.toString().padLeft(2, '0');

  static String day(DateTime d) => '${two(d.day)}-${two(d.month)}-${d.year}';

  static final String _lri = String.fromCharCode(0x2066);

  static final String _pdi = String.fromCharCode(0x2069);

  static String isolate(String text) => '$_lri$text$_pdi';

  static String range(DateTime from, DateTime to) =>
      '${day(from)} - ${day(to)}';
}
