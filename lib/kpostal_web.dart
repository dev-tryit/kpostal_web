/// Korean postal address search for Flutter Web, powered by Kakao Postcode.
///
/// Use [showKakaoAddressDialog] or [showKakaoAddressBottomSheet] to open the
/// search and get a [KakaoAddress] back, or place [KakaoAddressWidget] in your
/// own layout.
library;

export 'model/kakao_address.dart';
export 'src/constants.dart' show kDefaultPostcodeScriptUrl;
export 'src/show_kakao_address.dart';
export 'util/js_util.dart';
export 'widget/kakao_address_widget.dart';
