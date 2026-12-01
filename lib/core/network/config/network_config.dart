abstract final class NetworkConfig {
  static const Duration apiConnectTimeout = Duration(seconds: 30);
  static const Duration apiReceiveTimeout = Duration(seconds: 30);
  static const Duration apiSendTimeout = Duration(seconds: 30);

  static const Duration activationConnectTimeout = Duration(seconds: 20);
  static const Duration activationReceiveTimeout = Duration(seconds: 30);
  static const Duration activationSendTimeout = Duration(seconds: 30);

  static const String activationBaseUrl =
      'http://54.39.132.162/CustomerActivationAPI/';

  static const String requestLanguage = 'ar';

  static const Map<String, String> apiDefaultHeaders = {
    'Accept': 'application/json',
    'Accept-Language': requestLanguage,
    'Content-Type': 'application/json',
  };

  static const int maxRetries = 2;
  static const Duration retryDelay = Duration(seconds: 2);
}
