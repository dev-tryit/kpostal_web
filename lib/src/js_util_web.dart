import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:web/web.dart' as web;

import 'script_loader_web.dart';

/// A small JavaScript helper that 0.0.x exposed publicly.
@Deprecated(
  'JsUtil was an internal helper and will be removed in 2.0.0. '
  'Use dart:js_interop and package:web directly.',
)
class JsUtil {
  /// Runs [javascriptCode] with the global `eval`.
  void eval(String javascriptCode) {
    globalContext.callMethod('eval'.toJS, javascriptCode.toJS);
  }

  /// Writes [log] to the browser console.
  void consoleLog(String log) {
    web.console.log(log.toJS);
  }

  /// Calls [methodName] on [object], or on `globalThis` when it is null.
  void call({
    Object? object,
    required String methodName,
    List<Object?> args = const [],
  }) {
    final target = object == null ? globalContext : object as JSObject;
    target.callMethodVarArgs(
      methodName.toJS,
      [for (final arg in args) arg.jsify()],
    );
  }

  /// Loads the script at [url] once.
  Future<void> importUrl({required String url}) => loadScript(url);
}
