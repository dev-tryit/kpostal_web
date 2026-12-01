import 'package:flutter/widgets.dart';

import '../model/kakao_address.dart';
import 'constants.dart';

/// Shows a short notice on platforms other than the web.
///
/// The constructor matches the web version so that apps targeting both web
/// and mobile compile. On Android and iOS use the `kpostal` package instead.
class KakaoAddressWidget extends StatelessWidget {
  /// Called with the address the user picked. Never called on this platform.
  final ValueChanged<KakaoAddress> onComplete;

  /// Called right before [onComplete]. Never called on this platform.
  final VoidCallback? onClose;

  /// Called when the Kakao Postcode script cannot be loaded.
  final ValueChanged<Object>? onError;

  /// The URL of the Kakao Postcode script.
  final String scriptUrl;

  /// How many suggestions the search box shows while typing.
  final int maxSuggestItems;

  /// Creates the notice widget.
  const KakaoAddressWidget({
    super.key,
    required this.onComplete,
    this.onClose,
    this.onError,
    this.scriptUrl = kDefaultPostcodeScriptUrl,
    this.maxSuggestItems = 5,
  });

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(kUnsupportedPlatformMessage, textAlign: TextAlign.center),
    );
  }
}
