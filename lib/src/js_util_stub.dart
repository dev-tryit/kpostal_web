import 'constants.dart';

/// A small JavaScript helper that 0.0.x exposed publicly.
///
/// Every method throws [UnsupportedError] outside the web.
@Deprecated(
  'JsUtil was an internal helper and will be removed in 0.2.0. '
  'Use dart:js_interop and package:web directly.',
)
class JsUtil {
  /// Not supported outside the web.
  void eval(String javascriptCode) =>
      throw UnsupportedError(kUnsupportedPlatformMessage);

  /// Not supported outside the web.
  void consoleLog(String log) =>
      throw UnsupportedError(kUnsupportedPlatformMessage);

  /// Not supported outside the web.
  void call({
    Object? object,
    required String methodName,
    List<Object?> args = const [],
  }) =>
      throw UnsupportedError(kUnsupportedPlatformMessage);

  /// Not supported outside the web.
  Future<void> importUrl({required String url}) =>
      throw UnsupportedError(kUnsupportedPlatformMessage);
}
