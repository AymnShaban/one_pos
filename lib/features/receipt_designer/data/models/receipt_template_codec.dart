part of 'receipt_template.dart';

ReceiptTemplateDecodeResult _tryDecodeTemplate(
  String? raw, {
  ReceiptPaperWidth? width,
}) {
  if (raw == null || raw.trim().isEmpty) {
    return ReceiptTemplateDecodeResult(
      ReceiptTemplate.defaultTemplate(width: width),
    );
  }

  ReceiptTemplateDecodeResult fallback(String why) =>
      ReceiptTemplateDecodeResult(
        ReceiptTemplate.defaultTemplate(width: width),
        usedDefault: true,
        error: why,
      );

  final Object? parsed;
  try {
    parsed = jsonDecode(raw);
  } catch (e) {
    return fallback('Saved receipt layout is not valid JSON: $e');
  }
  if (parsed is! Map) {
    return fallback(
      'Saved receipt layout has the wrong shape '
      '(${parsed.runtimeType}, expected an object).',
    );
  }

  try {
    final j = Map<String, dynamic>.from(parsed);
    final warnings = <String>[];
    final version = (j['schemaVersion'] as num?)?.toInt() ?? 0;
    final name = j['name']?.toString() ?? 'Custom';
    final paper = ReceiptPaperWidth.fromName(j['paperWidth']?.toString());
    final style = ReceiptStyle.fromName(j['style']?.toString());
    final spacing = ReceiptSpacing.clamp(
      (j['elementSpacing'] as num?)?.toInt() ?? ReceiptSpacing.normal,
    );
    final defaultLogo = j['defaultLogo'] == true;

    final rawRows = j['rows'] is List ? j['rows'] as List : const [];
    final rawElements = j['elements'] is List
        ? j['elements'] as List
        : const [];

    var rows = <ReceiptRow>[];
    if (version >= 2) {
      rows = _decodeUniqueRows(rawRows);
      final dropped = _countUnknownElements(rawRows);
      if (dropped > 0) warnings.add('$dropped unknown element(s) dropped');
      final skipped = rawRows.length - rows.length;
      if (skipped > 0) {
        warnings.add('$skipped unreadable/empty row(s) skipped');
      }
    }
    if (version > ReceiptTemplate.currentSchemaVersion) {
      if (rows.isEmpty) {
        return fallback(
          'Saved receipt layout uses schema v$version, newer than this app '
          '(v${ReceiptTemplate.currentSchemaVersion}), and has no readable rows.',
        );
      }
      warnings.add('schema v$version is newer than this app');
    } else if (rows.isEmpty && rawElements.isNotEmpty) {
      rows = ReceiptTemplate.migrateElements(
        _decodeElements(rawElements, warnings),
      );
      if (version >= 2 && rows.isNotEmpty) {
        warnings.add('rows missing/unusable; recovered from legacy elements');
      }
    }

    if (rows.isEmpty) {
      return fallback(
        'Saved receipt layout (schema v$version) contains no usable '
        'rows/elements.',
      );
    }

    return ReceiptTemplateDecodeResult(
      ReceiptTemplate(
        name: name,
        paperWidth: paper,
        style: style,
        rows: rows,
        elementSpacing: spacing,
        useDefaultLogo: defaultLogo,
      ),
      warnings: warnings,
    );
  } catch (e) {
    return fallback('Saved receipt layout could not be read: $e');
  }
}

List<ReceiptElement> _decodeElements(List raw, List<String> warnings) {
  final out = <ReceiptElement>[];
  var dropped = 0;
  for (final e in raw) {
    final el = e is Map
        ? ReceiptElement.fromJson(Map<String, dynamic>.from(e))
        : null;
    if (el == null) {
      dropped++;
    } else {
      out.add(el);
    }
  }
  if (dropped > 0) warnings.add('$dropped unknown element(s) dropped');
  return out;
}

int _countUnknownElements(List rawRows) {
  var n = 0;
  for (final r in rawRows) {
    if (r is! Map || r['columns'] is! List) continue;
    for (final c in r['columns'] as List) {
      if (c is! Map || c['elements'] is! List) continue;
      for (final e in c['elements'] as List) {
        if (e is! Map ||
            ReceiptElement.fromJson(Map<String, dynamic>.from(e)) == null) {
          n++;
        }
      }
    }
  }
  return n;
}

List<ReceiptRow> _decodeUniqueRows(List rawRows) {
  final rows = <ReceiptRow>[];
  final usedIds = <String>{};

  for (var i = 0; i < rawRows.length; i++) {
    final rawRow = rawRows[i];

    if (rawRow is! Map) continue;

    final ReceiptRow? parsed;
    try {
      parsed = ReceiptRow.fromJson(Map<String, dynamic>.from(rawRow));
    } catch (_) {
      continue;
    }

    if (parsed == null || parsed.isEmpty) continue;

    var id = parsed.id.trim();

    if (id.isEmpty || usedIds.contains(id)) {
      id = 'row_recovered_$i';
    }

    var uniqueId = id;
    var suffix = 1;

    while (usedIds.contains(uniqueId)) {
      uniqueId = '${id}_$suffix';
      suffix++;
    }

    usedIds.add(uniqueId);

    rows.add(ReceiptRow(id: uniqueId, columns: parsed.columns));
  }

  return rows;
}
