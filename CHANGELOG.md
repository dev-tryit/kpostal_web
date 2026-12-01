## 1.1.0

* Added `KakaoAddressField`, a form field that opens the search on tap and shows the picked address. Pass `builder` to use your own field design.
* Added `showKakaoAddressSearch`, which opens a bottom sheet on narrow screens and a dialog on wider ones.
* README: real screenshots and a GIF from the example app, badges that show on pub.dev, a shorter 30-second example.
* No breaking changes. Existing names stay as they are.

## 1.0.1

* Documentation only. The README now covers features, a comparison with kpostal, platform support, setup, migration, roadmap and contributing. No API changes.

## 1.0.0

First stable release, rebuilt for current Flutter. The public API is now fixed: from here on, breaking changes go to 2.0.0. Code written for 0.0.x keeps compiling.

The repository moved to [dev-tryit/kpostal_web](https://github.com/dev-tryit/kpostal_web).

* Moved from `dart:html` and `package:js` to `package:web` and `dart:js_interop`. The package now builds with `flutter build web --wasm`. 0.0.6 no longer compiled on recent Flutter because `package:js` dropped the APIs it used.
* Load the Kakao Postcode script from `t1.kakaocdn.net`. Kakao announced the end of resources served from `daumcdn.net` and recommends `t1.kakaocdn.net`.
* Added `showKakaoAddressDialog` and `showKakaoAddressBottomSheet`. Both return `Future<KakaoAddress?>`.
* `KakaoAddressWidget.onClose` is now optional. Added `onError`, `scriptUrl` and `maxSuggestItems`.
* Each `KakaoAddressWidget` gets its own element, so several can live on one page. The old version shared one fixed element id.
* The script loads once and only when the widget is shown. No more fixed one-second delay and no `eval`.
* `KakaoAddress.fromJson` turns missing fields into empty strings instead of throwing. Added `KakaoAddress.toJson`.
* On Android, iOS and desktop the package now compiles and shows a short notice, so apps that also target mobile can depend on it. Use `kpostal` there.
* Removed the unused `uuid` dependency.
* Deprecated `JsUtil`. It will be removed in 2.0.0.
* New example app with sign-up, shipping, dialog and inline demos. Added tests.

### Migrating from 0.0.x

1. Change the constraint to `kpostal_web: ^1.0.0` and run `flutter pub get`. Your existing code compiles without changes.
2. Optional: replace your own dialog around `KakaoAddressWidget` with one call.

   ```dart
   // 0.0.x
   showDialog(
     context: context,
     builder: (_) => KakaoAddressWidget(
       onComplete: (address) => setState(() => _address = address),
       onClose: () => Navigator.pop(context),
     ),
   );

   // 1.0.0
   final address = await showKakaoAddressDialog(context);
   ```

3. If you used `JsUtil`, move to `dart:js_interop` and `package:web`. `JsUtil` still works in 1.x and shows a deprecation warning.
4. If your site sets a Content Security Policy, allow `https://t1.kakaocdn.net` in `script-src` and `https://postcode.map.kakao.com` in `frame-src`.

## 0.0.6 (2024-08-06)

* Lowered the `uuid` version constraint.

## 0.0.3 to 0.0.5 (2024-06-24)

* Reworked `KakaoAddressWidget` loading and embedding.

## 0.0.2 (2023-06-30)

* Second release. See the git history.

## 0.0.1 (2023-06-21)

* Initial release: Kakao Postcode search inside the Flutter Web widget tree.