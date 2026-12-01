/// The Kakao Postcode script that `kpostal_web` loads on demand.
///
/// Kakao moved the script from `t1.daumcdn.net` to `t1.kakaocdn.net`.
/// Pass another URL to `KakaoAddressWidget.scriptUrl` only if you self-host it.
const String kDefaultPostcodeScriptUrl =
    'https://t1.kakaocdn.net/mapjsapi/bundle/postcode/prod/postcode.v2.js';

/// The message shown by the widget on platforms other than the web.
const String kUnsupportedPlatformMessage =
    'kpostal_web works on Flutter Web only. '
    'Use the kpostal package on Android and iOS.';
