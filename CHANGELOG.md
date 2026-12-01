## 0.1.0

Renewal for current Flutter. Code written for 0.0.x keeps compiling.

* Moved from `dart:html` and `package:js` to `package:web` and `dart:js_interop`. The package now builds with `flutter build web --wasm`. 0.0.6 no longer compiled on recent Flutter because `package:js` dropped the APIs it used.
* Load the Kakao Postcode script from `t1.kakaocdn.net`. Kakao announced the end of resources served from `daumcdn.net` and recommends `t1.kakaocdn.net`.
* Added `showKakaoAddressDialog` and `showKakaoAddressBottomSheet`. Both return `Future<KakaoAddress?>`.
* `KakaoAddressWidget.onClose` is now optional. Added `onError`, `scriptUrl` and `maxSuggestItems`.
* Each `KakaoAddressWidget` gets its own element, so several can live on one page. The old version shared one fixed element id.
* The script loads once and only when the widget is shown. No more fixed one-second delay and no `eval`.
* `KakaoAddress.fromJson` turns missing fields into empty strings instead of throwing. Added `KakaoAddress.toJson`.
* On Android, iOS and desktop the package now compiles and shows a short notice, so apps that also target mobile can depend on it. Use `kpostal` there.
* Removed the unused `uuid` dependency.
* Deprecated `JsUtil`. It will be removed in 0.2.0.
* New example app with sign-up, shipping, dialog and inline demos. Added tests.

## 0.0.6 (2024-08-06)

* Lowered the `uuid` constraint for compatibility with more apps.

## 0.0.3 to 0.0.5 (2024-06-24)

* Reworked `KakaoAddressWidget` loading and embedding.

## 0.0.2 (2023-06-30)

* Example app and repository setup.

## 0.0.1 (2023-06-21)

* Initial release: Kakao Postcode search inside the Flutter Web widget tree.