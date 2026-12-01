import 'dart:async';
import 'dart:js_interop';

import 'package:flutter/widgets.dart';
import 'package:web/web.dart' as web;

import '../model/kakao_address.dart';
import 'constants.dart';
import 'script_loader_web.dart';

@JS('kakao.Postcode')
extension type _Postcode._(JSObject _) implements JSObject {
  external factory _Postcode(_PostcodeOptions options);

  external void embed(web.HTMLElement element);
}

extension type _PostcodeOptions._(JSObject _) implements JSObject {
  external factory _PostcodeOptions({
    JSFunction oncomplete,
    String width,
    String height,
    int maxSuggestItems,
  });
}

/// Embeds the Kakao Postcode search inside the Flutter widget tree.
///
/// Give it a size like any other widget, for example inside an [Expanded] or a
/// [SizedBox]. To open it in a dialog or a bottom sheet, use
/// `showKakaoAddressDialog` or `showKakaoAddressBottomSheet`.
class KakaoAddressWidget extends StatefulWidget {
  /// Called with the address the user picked.
  final ValueChanged<KakaoAddress> onComplete;

  /// Called right before [onComplete], for example to close the route that
  /// shows this widget.
  final VoidCallback? onClose;

  /// Called when the Kakao Postcode script cannot be loaded.
  final ValueChanged<Object>? onError;

  /// The URL of the Kakao Postcode script.
  final String scriptUrl;

  /// How many suggestions the search box shows while typing.
  final int maxSuggestItems;

  /// Creates the address search view.
  const KakaoAddressWidget({
    super.key,
    required this.onComplete,
    this.onClose,
    this.onError,
    this.scriptUrl = kDefaultPostcodeScriptUrl,
    this.maxSuggestItems = 5,
  });

  @override
  State<KakaoAddressWidget> createState() => _KakaoAddressWidgetState();
}

class _KakaoAddressWidgetState extends State<KakaoAddressWidget> {
  Object? _error;
  bool _embedded = false;
  web.HTMLDivElement? _host;

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return const Center(
        child: Text(
          'The address search could not be loaded. Check your connection.',
          textAlign: TextAlign.center,
        ),
      );
    }
    return HtmlElementView.fromTagName(
      tagName: 'div',
      onElementCreated: _onElementCreated,
    );
  }

  void _onElementCreated(Object element) {
    final host = element as web.HTMLDivElement;
    host.style
      ..width = '100%'
      ..height = '100%'
      ..overflow = 'hidden';
    _host = host;
    _embed(host);
  }

  Future<void> _embed(web.HTMLDivElement host) async {
    try {
      await loadScript(widget.scriptUrl);
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = error);
      widget.onError?.call(error);
      return;
    }
    // When the script is already cached this runs before Flutter attaches the
    // element to the page, and Kakao cannot embed into a detached element.
    for (var frame = 0; !host.isConnected && frame < 120; frame++) {
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted) return;
    }
    if (!mounted || _embedded || !host.isConnected) return;
    _embedded = true;
    _Postcode(
      _PostcodeOptions(
        oncomplete: _onComplete.toJS,
        width: '100%',
        height: '100%',
        maxSuggestItems: widget.maxSuggestItems,
      ),
    ).embed(host);
  }

  void _onComplete(JSObject data) {
    if (!mounted) return;
    final address = KakaoAddress.fromJson(data.dartify()! as Map);
    final onClose = widget.onClose;
    if (onClose != null) {
      onClose();
    } else {
      unawaited(_reset());
    }
    widget.onComplete(address);
  }

  /// Kakao clears the view after a pick. When the widget stays on screen,
  /// put a fresh search back so the user can search again.
  /// Runs after Kakao's own cleanup, which removes its iframe.
  Future<void> _reset() async {
    await Future<void>.delayed(Duration.zero);
    final host = _host;
    if (!mounted || host == null) return;
    while (host.firstChild != null) {
      host.removeChild(host.firstChild!);
    }
    _embedded = false;
    _embed(host);
  }
}
