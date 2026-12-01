# kpostal_web

Korean postal address search for **Flutter Web**, powered by the Kakao Postcode service.

**[Try the live demo](https://dev-tryit.github.io/kpostal_web/)**, built with `--wasm`.

[한국어 안내는 아래에 있어요.](#한국어)

<img src="screenshots/wasm-1-dialog-open.png" alt="Address search in a dialog" width="640">

## Why

Korean sign-up and checkout forms commonly ask for a postal address, and Kakao Postcode is a widely used way to search for one. When `kpostal_web` was first released in 2023, the popular [`kpostal`](https://pub.dev/packages/kpostal) package did not support the web, so it filled that gap for Flutter Web apps.

Today it is a lightweight, web-only option:

- It embeds Kakao's own script directly. There is no intermediate hosted page between your app and Kakao.
- Its only dependency is `package:web`. No webview plugin.
- It supports Flutter 3.22 and later, and both JavaScript and Wasm builds.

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

**How is it different from kpostal?**
`kpostal` 2.0 added web support in 2026 and covers mobile and macOS too, with geocoding. On the web it shows a search page hosted by its maintainer inside an iframe. Choose `kpostal_web` if you only target the web and want Kakao embedded directly with one small dependency; choose `kpostal` if you want one package for mobile and web.

**Does it run on Android or iOS?**
It compiles there and shows a short notice, so an app that targets both web and mobile can depend on it. For the actual search on mobile use `kpostal`, for example behind `kIsWeb`.

**Can I get coordinates?**
Kakao Postcode does not return coordinates. Pass the address to a geocoding API such as the Kakao Local API, which needs your own key.

**My site uses a Content Security Policy.**
Allow `https://t1.kakaocdn.net` in `script-src` and `https://postcode.map.kakao.com` in `frame-src`. Kakao recommends allowing `*.kakaocdn.net`.

**I am upgrading from 0.0.x.**
Your code keeps compiling. `onClose` is now optional, `JsUtil` is deprecated, and the script now loads from `t1.kakaocdn.net`. The [CHANGELOG](CHANGELOG.md) has step-by-step migration notes.

## Versioning

kpostal_web follows semantic versioning. The 1.x API is stable, and any breaking change will ship as 2.0.0.

## Changelog

See [CHANGELOG.md](CHANGELOG.md).

---

## 한국어

Flutter Web에서 카카오 우편번호 검색을 쓰는 패키지예요. 2023년에 처음 나왔을 때는 많이 쓰는 `kpostal`이 웹을 지원하지 않아서 그 빈자리를 채웠어요. 지금은 웹 전용 가벼운 선택지예요. 카카오 스크립트를 중간 페이지 없이 바로 넣고, 의존성은 `package:web` 하나예요. 모바일과 웹을 한 패키지로 쓰려면 2026년부터 웹을 지원하는 `kpostal`을 쓰면 돼요.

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
- 0.0.x에서 올리면 코드는 그대로 컴파일돼요. 바뀐 점과 옮기는 법은 [CHANGELOG](CHANGELOG.md)에 있어요.
- 1.x의 API는 고정이에요. 기존 코드를 깨는 변경은 2.0.0으로 내요.

## License

MIT
