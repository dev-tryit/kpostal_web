import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

final Map<String, Future<void>> _loads = {};

/// Adds a `<script>` tag for [url] once and completes when it has loaded.
///
/// Concurrent callers share one request. A failed load is forgotten so the
/// next call can retry.
Future<void> loadScript(String url) {
  return _loads.putIfAbsent(url, () {
    final completer = Completer<void>();
    final script = web.HTMLScriptElement()
      ..src = url
      ..async = true;
    script.onload = ((web.Event _) {
      if (!completer.isCompleted) completer.complete();
    }).toJS;
    script.onerror = ((web.Event _) {
      _loads.remove(url);
      script.remove();
      if (!completer.isCompleted) {
        completer.completeError(
          StateError('kpostal_web could not load the script at $url'),
        );
      }
    }).toJS;
    web.document.head!.append(script);
    return completer.future;
  });
}
