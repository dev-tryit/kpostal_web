// Kept at this path so imports written for 0.0.x keep working.
export '../src/js_util_stub.dart'
    if (dart.library.js_interop) '../src/js_util_web.dart';
