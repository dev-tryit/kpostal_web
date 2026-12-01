# kpostal_web

Korean postal address search for **Flutter Web**, powered by the Kakao Postcode service.

[한국어 안내는 아래에 있어요.](#한국어)

<img src="screenshots/wasm-1-dialog-open.png" alt="Address search in a dialog" width="640">

## Why

Almost every Korean sign-up or checkout form asks for a postal address, and Kakao Postcode is the de facto standard for that search. The popular [`kpostal`](https://pub.dev/packages/kpostal) package covers Android and iOS but not the web. `kpostal_web` fills that gap for Flutter Web apps.

## Install

```sh
flutter pub add kpostal_web
```

## 30-second example

```dart
import 'package:kpostal_web/kpostal_web.dart';

final address = await showKakaoAddressDialog(context);
if (address != null) {
  postCodeController.text = address.postCode; // 13529
  addressController.text = address.roadAddress; // 경기 성남시 분당구 판교역로 166
}
```

On a phone-sized screen a bottom sheet feels better:

```dart
final address = await showKakaoAddressBottomSheet(context, title: '배송지 검색');
```

To place the search inside your own layout, give `KakaoAddressWidget` a size:

```dart
SizedBox(
  height: 480,
  child: KakaoAddressWidget(
    onComplete: (address) => print(address.roadAddress),
  ),
)
```

## Screenshots

| Dialog result | Inline next to a form | Mobile web sheet |
| :-: | :-: | :-: |
| <img src="screenshots/wasm-2-dialog-result.png" width="260"> | <img src="screenshots/wasm-3-inline-result.png" width="260"> | <img src="screenshots/wasm-4-mobile-sheet.png" width="160"> |

The example app in [`example/`](example) has four demos: sign-up form, shipping address, dialog and inline. Run it with `cd example && flutter run -d chrome`.

## Result fields

`KakaoAddress` keeps the names of the Kakao Postcode result. The ones you will use most:

| Field | Meaning | Example |
| :- | :- | :- |
| `postCode` | 5-digit postal code | `13529` |
| `roadAddress` | Road name address | `경기 성남시 분당구 판교역로 166` |
| `jibunAddress` | Lot number address | `경기 성남시 분당구 백현동 532` |
| `buildingName` | Building name, may be empty | `카카오 판교 아지트` |
| `roadAddressEng` | Road name address in English | `166 Pangyoyeok-ro, Bundang-gu, ...` |
| `sido`, `sigungu`, `bname` | Province, district, neighborhood | `경기`, `성남시 분당구`, `백현동` |
| `userSelectedAddress` | The address in the type and language the user clicked | |

`toJson()` returns every field with the original Kakao keys.

## Wasm

`kpostal_web` uses `package:web` and `dart:js_interop`, so it works with both builds:

```sh
flutter build web          # JavaScript
flutter build web --wasm   # WebAssembly
```

The example app is tested in Chrome with both builds, from typing a search to getting the address back.

## FAQ

**Does it run on Android or iOS?**
It compiles there and shows a short notice, so an app that targets both web and mobile can depend on it. For the actual search on mobile use `kpostal`, for example behind `kIsWeb`.

**Can I get coordinates?**
Kakao Postcode does not return coordinates. Pass the address to a geocoding API such as the Kakao Local API, which needs your own key.

**My site uses a Content Security Policy.**
Allow `https://t1.kakaocdn.net` in `script-src` and `https://postcode.map.kakao.com` in `frame-src`. Kakao recommends allowing `*.kakaocdn.net`.

**I am upgrading from 0.0.x.**
Your code keeps compiling. `onClose` is now optional, `JsUtil` is deprecated, and the script now loads from `t1.kakaocdn.net`. See the [CHANGELOG](CHANGELOG.md).

## Changelog

See [CHANGELOG.md](CHANGELOG.md).

---

## 한국어

Flutter Web에서 카카오 우편번호 검색을 쓰는 패키지예요. 한국 서비스의 회원가입과 결제 화면에는 주소 입력이 거의 꼭 들어가요. 많이 쓰는 `kpostal`은 Android와 iOS만 지원해서, Flutter Web에서는 `kpostal_web`이 그 빈자리를 채워요.

**설치**

```sh
flutter pub add kpostal_web
```

**가장 짧은 사용법**

```dart
final address = await showKakaoAddressDialog(context);
print(address?.postCode);    // 우편번호
print(address?.roadAddress); // 도로명 주소
```

- 휴대폰 화면에서는 `showKakaoAddressBottomSheet`로 아래에서 올라오는 시트를 열어요.
- 화면 안에 바로 넣으려면 크기를 준 `KakaoAddressWidget`을 쓰고, 주소를 고르면 검색 화면이 다시 준비돼요.
- JavaScript 빌드와 Wasm 빌드 모두에서 Chrome으로 검색부터 결과 반환까지 시험했어요.
- 보안 정책을 쓰는 사이트는 `script-src`에 `https://t1.kakaocdn.net`, `frame-src`에 `https://postcode.map.kakao.com`을 허용해 주세요.
- 0.0.x에서 올리면 코드는 그대로 컴파일돼요. 바뀐 점은 [CHANGELOG](CHANGELOG.md)에 있어요.

## License

MIT
