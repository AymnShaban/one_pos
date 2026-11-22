import 'dart:async';

import 'package:hive_flutter/hive_flutter.dart';

import 'models/company_receipt_config.dart';
import 'models/receipt_template.dart';
import '../domain/receipt_branding.dart';
import '../domain/receipt_layout_log.dart';

/// Minimal key/value abstraction so the store is unit-testable without Hive.
abstract interface class KeyValueStore {
  String? read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

/// In-memory implementation (tests / fallback before the box opens).
class InMemoryKeyValueStore implements KeyValueStore {
  final Map<String, String> _m = {};
  @override
  String? read(String key) => _m[key];
  @override
  Future<void> write(String key, String value) async => _m[key] = value;
  @override
  Future<void> delete(String key) async => _m.remove(key);
}

/// Hive-backed implementation. Call [open] once at startup.
class HiveKeyValueStore implements KeyValueStore {
  static const String boxName = 'receipt_designer_box';
  Box<String>? _box;

  Future<void> open() async {
    try {
      _box = await Hive.openBox<String>(boxName);
    } catch (_) {
      // Corrupt box → recreate empty so persistence degrades gracefully.
      await Hive.deleteBoxFromDisk(boxName);
      _box = await Hive.openBox<String>(boxName);
    }
  }

  @override
  String? read(String key) => _box?.get(key);
  @override
  Future<void> write(String key, String value) async => _box?.put(key, value);
  @override
  Future<void> delete(String key) async => _box?.delete(key);
}

/// Company-isolated persistence for the receipt template, its draft, and the
/// company config. Keys are namespaced by [companyKey] (the per-device
/// activation code / tenant id), so one installation serving different
/// companies never shares a template between them.
///
/// Reads are crash-proof: a corrupt or schema-incompatible value falls back to
/// the default template / empty config (see [ReceiptTemplate.decode]).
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

  /// The applied template. Never throws; defaults if unset/corrupt (corruption
  /// is logged — see [loadActiveResult]).
  ReceiptTemplate loadActive() => loadActiveResult().template;

  /// The applied template with decode diagnostics. A saved value that cannot
  /// be used is reported through [ReceiptLayoutLog.error] — it never silently
  /// turns into the default.
  ReceiptTemplateDecodeResult loadActiveResult() =>
      _decodeLogged(_kv.read(_activeKey), 'active');

  /// THE loader every print flow uses (single source of truth). Reads fresh
  /// from storage on every call — nothing is cached — so the next print after
  /// a Save always uses the new layout without restarting the app.
  ///
  /// Migration: before the fix, the designer's Save button only wrote the
  /// draft key, so a layout a user "saved" may still be sitting there. A
  /// pending draft is by definition the last thing the user saved after the
  /// last apply, so it is promoted to the active layout here (once) instead of
  /// being ignored.
  ReceiptTemplateDecodeResult loadForPrint() {
    final draftRaw = _kv.read(_draftKey);
    if (draftRaw != null) {
      final draft = _decodeLogged(draftRaw, 'legacy draft');
      if (!draft.usedDefault) {
        ReceiptLayoutLog.warn('promoting legacy saved draft to active layout');
        // Fire-and-forget: the in-memory/Hive write is applied synchronously
        // to the box cache; we return the decoded draft either way.
        unawaited(
          save(draft.template).then<void>(
            (_) {},
            onError: (Object e) => ReceiptLayoutLog.error(
              'Could not promote the legacy draft layout: $e',
            ),
          ),
        );
        return draft;
      }
    }
    return loadActiveResult();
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

  /// The in-progress draft, or the active template when there is no draft.
  ReceiptTemplate loadDraft() {
    final raw = _kv.read(_draftKey);
    return raw == null ? loadActive() : _decodeLogged(raw, 'draft').template;
  }

  bool get hasDraft => _kv.read(_draftKey) != null;

  Future<void> saveDraft(ReceiptTemplate t) => _kv.write(_draftKey, t.encode());

  /// What the designer's **Save** button does: persists [t] as THE layout
  /// every print uses (same as [activate]). Returns the template actually
  /// stored (branding invariants enforced).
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

  /// Activates a template for printing (kept for API compatibility; the
  /// designer's Save now does this directly via [save]).
  Future<void> activate(ReceiptTemplate t) => save(t);

  /// Back to the built-in default (clears active + draft for this company).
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
