/// Korean postal address search for Flutter Web, powered by Kakao Postcode.
///
/// - [KakaoAddressField]: a form field that opens the search on tap.
/// - [showKakaoAddressSearch]: opens the search and returns a [KakaoAddress].
///   [showKakaoAddressDialog] and [showKakaoAddressBottomSheet] pick the form
///   yourself.
/// - [KakaoAddressWidget]: the search itself, to place in your own layout.
library;

export 'model/kakao_address.dart';
export 'src/constants.dart' show kDefaultPostcodeScriptUrl;
export 'src/kakao_address_field.dart';
export 'src/show_kakao_address.dart';
export 'util/js_util.dart';
export 'widget/kakao_address_widget.dart';
