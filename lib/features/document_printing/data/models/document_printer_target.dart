part of '../../document_printing_imports.dart';

enum DocumentPrinterKind { builtIn, bluetooth, system }

class DocumentPrinterTarget extends Equatable {
  const DocumentPrinterTarget._(this.kind, this.mac, this.name);

  const DocumentPrinterTarget.builtIn()
    : this._(
        DocumentPrinterKind.builtIn,
        PrinterDataSourceImpl.BUILT_IN_PRINTER_MAC,
        '',
      );

  const DocumentPrinterTarget.bluetooth({required String mac, String name = ''})
    : this._(DocumentPrinterKind.bluetooth, mac, name);

  const DocumentPrinterTarget.system()
    : this._(DocumentPrinterKind.system, '', '');

  final DocumentPrinterKind kind;

  final String mac;

  final String name;

  bool get isThermal => kind != DocumentPrinterKind.system;

  String encode() => '${kind.name}|$mac|$name';

  static DocumentPrinterTarget? decode(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    final parts = raw.split('|');
    if (parts.length < 3) return null;
    final kind = DocumentPrinterKind.values
        .where((k) => k.name == parts[0])
        .firstOrNull;
    final name = parts.sublist(2).join('|');
    return switch (kind) {
      DocumentPrinterKind.builtIn => const DocumentPrinterTarget.builtIn(),
      DocumentPrinterKind.system => const DocumentPrinterTarget.system(),
      DocumentPrinterKind.bluetooth when parts[1].isNotEmpty =>
        DocumentPrinterTarget.bluetooth(mac: parts[1], name: name),
      _ => null,
    };
  }

  @override
  List<Object?> get props => [kind, mac, name];
}
