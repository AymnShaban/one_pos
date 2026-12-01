import 'dart:typed_data';

import 'package:hive_flutter/hive_flutter.dart';

import '../models/company_receipt_config.dart';
import '../models/receipt_template.dart';
import '../models/receipt_branding.dart';
import '../receipt_layout_log.dart';

abstract interface class KeyValueStore {
  String? read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

class InMemoryKeyValueStore implements KeyValueStore {
  final Map<String, String> _m = {};
  @override
  String? read(String key) => _m[key];
  @override
  Future<void> write(String key, String value) async => _m[key] = value;
  @override
  Future<void> delete(String key) async => _m.remove(key);
}

class HiveKeyValueStore implements KeyValueStore {
  static const String boxName = 'receipt_designer_box';
  Box<String>? _box;

  bool get isPersistent => _box?.path != null;

  Future<void> open() async {
    try {
      _box = await Hive.openBox<String>(boxName);
    } catch (e) {
      ReceiptLayoutLog.error(
        'Receipt designer box could not be opened (${e.runtimeType}); its '
        'file is kept on disk and this session uses a temporary box.',
      );
      _box = await Hive.openBox<String>('${boxName}__mem', bytes: Uint8List(0));
    }
  }

  Box<String> get _opened {
    final box = _box;
    if (box == null) {
      throw StateError('HiveKeyValueStore.open() was not called');
    }
    return box;
  }

  @override
  String? read(String key) => _box?.get(key);
  @override
  Future<void> write(String key, String value) => _opened.put(key, value);
  @override
  Future<void> delete(String key) => _opened.delete(key);
}

class ReceiptTemplateStore {
  final KeyValueStore _kv;
  final String Function() _companyKey;

  ReceiptTemplateStore({
    required KeyValueStore kv,
    required String Function() companyKey,
  }) : _kv = kv,
       _companyKey = companyKey;

  String get _ck => _companyKey().isEmpty ? 'default' : _companyKey();
  String get _activeKey => 'rt_${_ck}_active';
  String get _draftKey => 'rt_${_ck}_draft';
  String get _companyConfigKey => 'rc_${_ck}_company';

  ReceiptTemplate loadActive() => loadActiveResult().template;

  ReceiptTemplateDecodeResult loadActiveResult() =>
      _decodeLogged(_kv.read(_activeKey), 'active');

  ReceiptTemplateDecodeResult loadForPrint() {
    final draftRaw = _kv.read(_draftKey);
    if (draftRaw != null) {
      final draft = _decodeLogged(draftRaw, 'legacy draft');
      if (!draft.usedDefault) return draft;
    }
    return loadActiveResult();
  }

  Future<bool> migrateLegacyDraft() async {
    final draftRaw = _kv.read(_draftKey);
    if (draftRaw == null) return false;
    final draft = _decodeLogged(draftRaw, 'legacy draft');
    if (draft.usedDefault) return false;
    ReceiptLayoutLog.warn('promoting legacy saved draft to active layout');
    await save(draft.template);
    return true;
  }

  Future<bool> adoptLegacyLogo(
    Future<String?> Function(String path) adopt,
  ) async {
    final company = loadCompany();
    if (company.logoPath.isEmpty) return false;
    final stable = await adopt(company.logoPath);
    if (stable == null || stable == company.logoPath) return false;
    await saveCompany(company.copyWith(logoPath: stable));
    ReceiptLayoutLog.warn('receipt logo moved out of the picker cache');
    return true;
  }

  bool get isPersistent {
    final kv = _kv;
    return kv is! HiveKeyValueStore || kv.isPersistent;
  }

  ReceiptTemplateDecodeResult _decodeLogged(String? raw, String which) {
    final r = ReceiptTemplate.tryDecode(raw);
    if (r.hasError) {
      ReceiptLayoutLog.error(
        'Could not read the saved $which receipt layout for company "$_ck"; '
        'falling back to the default layout. ${r.error}',
      );
    }
    for (final w in r.warnings) {
      ReceiptLayoutLog.warn('$which receipt layout: $w');
    }
    return r;
  }

  ReceiptTemplate loadDraft() {
    final raw = _kv.read(_draftKey);
    return raw == null ? loadActive() : _decodeLogged(raw, 'draft').template;
  }

  bool get hasDraft => _kv.read(_draftKey) != null;

  Future<void> saveDraft(ReceiptTemplate t) => _kv.write(_draftKey, t.encode());

  Future<ReceiptTemplate> save(ReceiptTemplate t) async {
    final safe = ReceiptBranding.enforce(t);
    if (!identical(safe, t)) {
      ReceiptLayoutLog.warn(
        'saved layout had no elements; the default layout was stored instead',
      );
    }
    await _kv.write(_activeKey, safe.encode());
    await _kv.delete(_draftKey);
    ReceiptLayoutLog.trace('save', safe);
    return safe;
  }

  Future<void> activate(ReceiptTemplate t) => save(t);

  Future<void> resetToDefault() async {
    await _kv.delete(_activeKey);
    await _kv.delete(_draftKey);
  }

  Future<void> discardDraft() => _kv.delete(_draftKey);

  CompanyReceiptConfig loadCompany() =>
      CompanyReceiptConfig.decode(_kv.read(_companyConfigKey));

  Future<void> saveCompany(CompanyReceiptConfig c) =>
      _kv.write(_companyConfigKey, c.encode());
}
