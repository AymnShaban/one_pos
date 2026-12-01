import 'failure.dart';

class WriteOutcome {
  const WriteOutcome._();

  static const String unknownResultKey = 'write_result_unknown';

  static bool isUncertain(Failure failure) =>
      failure is ResponseTimeOutFailure ||
      failure is SendTimeOutFailure ||
      failure is ConnectionLostFailure ||
      failure is ServiceUnavailableFailure ||
      failure is UnknownFailure;

  static String messageFor(Failure failure, {String? unknownKey}) =>
      isUncertain(failure) ? (unknownKey ?? unknownResultKey) : failure.message;
}
