class BaseUrlProvider {
  BaseUrlProvider({
    required String? Function() activatedBaseUrl,
    required String Function() defaultBaseUrl,
  }) : _activated = activatedBaseUrl,
       _default = defaultBaseUrl;

  final String? Function() _activated;
  final String Function() _default;

  String resolve() {
    final stored = _activated()?.trim();
    if (stored != null && stored.isNotEmpty && isValidBaseUrl(stored)) {
      return stored;
    }
    return _default();
  }

  bool isTrustedOrigin(Uri uri) {
    final base = Uri.tryParse(resolve());
    if (base == null || base.host.isEmpty) return false;
    return uri.scheme == base.scheme &&
        uri.host.toLowerCase() == base.host.toLowerCase() &&
        uri.port == base.port;
  }

  static bool isValidBaseUrl(String value) {
    final uri = Uri.tryParse(value);
    return uri != null &&
        uri.hasScheme &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
  }
}
