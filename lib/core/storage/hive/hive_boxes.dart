part of 'hive_service_impl.dart';

abstract final class _HiveBoxes {
  static Box<UserModel>? user;
  static Box<String>? order;
  static Box<AreasModel>? selectedArea;
  static Box<Map>? location;
  static Box? settings;
  static Box<ItemModel>? basket;
  static Box<BarrenInvoiceModel>? invoice;
  static Box<InvoiceProduct>? invoiceLines;

  static HiveEncryption? encryption;

  static final Set<String> openFailures = <String>{};

  static final Map<String, InMemorySecureStorage> testKeyStores = {};

  static const String _legacyAppTextSizeKey = 'app_text_size';

  static const Set<String> _recreatableBoxes = {
    HiveServiceImpl.userBoxName,
    HiveServiceImpl.orderBoxName,
    HiveServiceImpl.selectedAreaBoxName,
    HiveServiceImpl.locationBoxName,
  };

  static void _registerAdapters() {
    void reg<T>(TypeAdapter<T> a) {
      if (!Hive.isAdapterRegistered(a.typeId)) Hive.registerAdapter(a);
    }

    reg(UserModelAdapter());
    reg(ItemModelAdapter());
    reg(AreasModelAdapter());
    reg(InvoiceProductAdapter());
    reg(BarrenInvoiceModelAdapter());
  }

  static Future<void> openAll(SecureStorage secureStorage) async {
    _HiveSession.reset();
    _registerAdapters();
    openFailures.clear();
    final enc = encryption = HiveEncryption(secureStorage: secureStorage);
    await enc.prepare();
    final (u, o, a, l, s, b, i, lines) = await (
      _openSecure<UserModel>(enc, HiveServiceImpl.userBoxName),
      _openSecure<String>(enc, HiveServiceImpl.orderBoxName),
      _openSecure<AreasModel>(enc, HiveServiceImpl.selectedAreaBoxName),
      _openSecure<Map>(enc, HiveServiceImpl.locationBoxName),
      _openSecure<dynamic>(enc, HiveServiceImpl.settingsBoxName),
      _openSecure<ItemModel>(enc, HiveServiceImpl.basketBoxName),
      _openSecure<BarrenInvoiceModel>(enc, HiveServiceImpl.invoiceBoxName),
      _openSecure<InvoiceProduct>(enc, HiveServiceImpl.invoiceLinesBoxName),
    ).wait;
    user = u;
    order = o;
    selectedArea = a;
    location = l;
    settings = s;
    basket = b;
    invoice = i;
    invoiceLines = lines;
    await _removeLegacyTextSize();
  }

  static Future<Box<T>> _openSecure<T>(HiveEncryption enc, String name) async {
    try {
      final opened = await enc.open<T>(
        name,
        openLegacy: () => _openBoxSafely<T>(name),
      );
      if (opened.inMemoryFallback) openFailures.add(name);
      return opened.box;
    } catch (e) {
      logger(
        'Encrypted Hive box "$name" could not be opened (${e.runtimeType}). '
        'Files are kept untouched; using a temporary in-memory box.',
      );
      openFailures.add(name);
      return Hive.openBox<T>('${name}__mem', bytes: Uint8List(0));
    }
  }

  static Future<void> _removeLegacyTextSize() async {
    try {
      if (settings?.containsKey(_legacyAppTextSizeKey) ?? false) {
        await settings?.delete(_legacyAppTextSizeKey);
      }
    } catch (e) {
      logger('Could not remove legacy text size ($e). Ignored.');
    }
  }

  static Future<Box<T>> _openBoxSafely<T>(String name) async {
    try {
      return await Hive.openBox<T>(name);
    } catch (e) {
      if (_recreatableBoxes.contains(name)) {
        logger('Hive box "$name" is incompatible ($e). Recreating it.');
        try {
          await Hive.deleteBoxFromDisk(name);
          return await Hive.openBox<T>(name);
        } catch (e2) {
          logger('Could not recreate Hive box "$name" ($e2).');
        }
      }
      logger(
        'Hive box "$name" could not be opened ($e). Its file is kept on disk '
        'untouched; using a temporary in-memory box for this session.',
      );
      openFailures.add(name);
      return await Hive.openBox<T>(name, bytes: Uint8List(0));
    }
  }
}
