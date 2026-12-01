# kpostal_web

[![pub package](https://img.shields.io/pub/v/kpostal_web.svg)](https://pub.dev/packages/kpostal_web)
[![pub points](https://img.shields.io/pub/points/kpostal_web)](https://pub.dev/packages/kpostal_web/score)
[![CI](https://github.com/dev-tryit/kpostal_web/actions/workflows/ci.yml/badge.svg)](https://github.com/dev-tryit/kpostal_web/actions/workflows/ci.yml)
[![license: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

**English** | [한국어](#한국어)

Korean address search that you drop **straight into a Flutter Web form**, powered by the Kakao Postcode service.

- **Embed anywhere.** Put the search inside a dialog, a bottom sheet or next to your form fields. No new route, no extra `Scaffold`.
- **No intermediate page.** Kakao's script runs inside your own app on your own domain. You can point `scriptUrl` at a copy you host yourself.
- **Wasm ready.** Built on `package:web` and `dart:js_interop`, tested in Chrome with both the JavaScript and the `--wasm` build.

**[Try the live demo](https://dev-tryit.github.io/kpostal_web/)**, built with `--wasm`.

<img src="screenshots/wasm-1-dialog-open.png" alt="Address search in a dialog" width="640">

## Features

- One-line helpers: `showKakaoAddressDialog` and `showKakaoAddressBottomSheet` return `Future<KakaoAddress?>`.
- `KakaoAddressWidget` for inline layouts. After a pick it resets itself for the next search.
- Typed result with postal code, road name address, lot number address, building name, English address and more.
- One dependency: `package:web`. Works with Flutter 3.22 and later.
- Compiles on every platform. Outside the web it shows a short notice, so apps that also target mobile can depend on it.
- Script loads once, only when the search is first shown.

## How is it different from kpostal?

[`kpostal`](https://pub.dev/packages/kpostal) is the established package for Korean address search. It covers Android, iOS, macOS and web through `webview_flutter`, and adds geocoding. Choose it when you want one package for mobile and web.

`kpostal_web` focuses on the web only:

| | kpostal 2.0.1 | kpostal_web 1.0.0 |
| :- | :- | :- |
| Platforms | Android, iOS, macOS, Web | Web |
| How the search is shown on the web | `webview_flutter` page in an iframe, opened with `Navigator.push` | Kakao's script embedded in your widget tree |
| Use inside a dialog, bottom sheet or form, no `Scaffold` | On its roadmap | Yes |
| Search page on your own domain | On its roadmap | Yes. There is no intermediate page; `scriptUrl` can point at your own copy |
| Wasm build | Not stated | Yes, tested |
| Geocoding | Yes | No. Pass the address to a geocoding API |
| Dependencies | `webview_flutter`, `geocoding`, `web` | `web` |
| Minimum Flutter | 3.38 | 3.22 |

Facts about kpostal come from its pub.dev page and README on 2026-12-01.

## Platform support

| Web | Android | iOS | macOS | Windows | Linux |
| :-: | :-: | :-: | :-: | :-: | :-: |
| ✅ | notice only | notice only | notice only | notice only | notice only |

"Notice only" means the package compiles and `KakaoAddressWidget` shows a short message. Use `kpostal` there, for example behind `kIsWeb`.

## Quick start

```sh
flutter pub add kpostal_web
```

```dart
import 'package:kpostal_web/kpostal_web.dart';

final address = await showKakaoAddressDialog(context);
if (address != null) {
  postCodeController.text = address.postCode; // 13529
  addressController.text = address.roadAddress; // 경기 성남시 분당구 판교역로 166
}
```

## Usage

**Dialog**, good on desktop:

```dart
final address = await showKakaoAddressDialog(
  context,
  title: 'Search address',
  closeLabel: 'Close',
);
```

**Bottom sheet**, good on a phone-sized screen:

```dart
final address = await showKakaoAddressBottomSheet(context, title: '배송지 검색');
```

**Inline**, inside your own layout. Give it a size:

```dart
SizedBox(
  height: 480,
  child: KakaoAddressWidget(
    onComplete: (address) => setState(() => _address = address),
    onError: (error) => debugPrint('$error'),
  ),
)
```

| `KakaoAddressWidget` option | Default | Meaning |
| :- | :- | :- |
| `onComplete` | required | Called with the picked `KakaoAddress` |
| `onClose` | `null` | Called after a pick. When it is null the widget resets for the next search |
| `onError` | `null` | Called when the script cannot load |
| `scriptUrl` | `kDefaultPostcodeScriptUrl` | Where the Kakao Postcode script is loaded from |
| `maxSuggestItems` | `5` | Number of suggestions shown while typing |

## Screenshots

| Dialog result | Inline next to a form | Mobile web sheet |
| :-: | :-: | :-: |
| <img src="screenshots/wasm-2-dialog-result.png" width="260"> | <img src="screenshots/wasm-3-inline-result.png" width="260"> | <img src="screenshots/wasm-4-mobile-sheet.png" width="160"> |

The example app in [`example/`](example) has four demos: sign-up form, shipping address, dialog and inline. Run it with `cd example && flutter run -d chrome`, or open the [live demo](https://dev-tryit.github.io/kpostal_web/).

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

## Setup

No API key is needed. Two things to check on your site:

- **Content Security Policy.** Allow `https://t1.kakaocdn.net` in `script-src` and `https://postcode.map.kakao.com` in `frame-src`. Kakao recommends allowing `*.kakaocdn.net`.
- **Self-hosted script.** To load the script from your own domain, copy Kakao's `postcode.v2.js` and pass its address as `scriptUrl`. The search results still come from Kakao.

## Wasm

```sh
flutter build web          # JavaScript
flutter build web --wasm   # WebAssembly
```

The example app is tested in Chrome with both builds, from typing a search to getting the address back.

## Migrating from 0.0.x

Your code keeps compiling with `kpostal_web: ^1.0.0`. `onClose` is now optional, `JsUtil` is deprecated and will be removed in 2.0.0, and the script now loads from `t1.kakaocdn.net`. The [CHANGELOG](CHANGELOG.md) has step-by-step notes.

## Versioning

kpostal_web follows semantic versioning. The 1.x API is stable, and any breaking change will ship as 2.0.0.

## Roadmap

- ✅ `package:web`, `dart:js_interop` and Wasm
- ✅ Dialog, bottom sheet and inline widget
- ✅ Example app and live demo
- ⬜ Chrome end-to-end test in CI
- ⬜ Optional dark theme for the Kakao search page

## FAQ

**Can I get coordinates?**
Kakao Postcode does not return coordinates. Pass the address to a geocoding API such as the Kakao Local API, which needs your own key.

**Does it run on Android or iOS?**
It compiles there and shows a short notice. For the actual search on mobile use `kpostal`.

## Contributing

Issues and pull requests are welcome at [dev-tryit/kpostal_web](https://github.com/dev-tryit/kpostal_web). Before a pull request, run `dart format .`, `flutter analyze` and `flutter test`.

## Changelog

See [CHANGELOG.md](CHANGELOG.md).

---

## 한국어

Flutter Web **폼 안에 바로 넣는** 한국 주소 검색 패키지예요. 카카오 우편번호 서비스를 써요.

- **어디든 넣기:** 다이얼로그, 바텀시트, 입력 칸 옆에 바로 넣어요. 새 화면이나 `Scaffold`가 필요 없어요.
- **중간 페이지 없음:** 카카오 스크립트가 내 앱, 내 도메인 안에서 돌아요. `scriptUrl`로 직접 올린 스크립트 사본을 쓸 수도 있어요.
- **Wasm 지원:** JavaScript 빌드와 `--wasm` 빌드 모두 Chrome에서 검색부터 결과 반환까지 시험했어요.

**[데모 열기](https://dev-tryit.github.io/kpostal_web/)**

**설치와 가장 짧은 사용법**

```sh
flutter pub add kpostal_web
```

```dart
final address = await showKakaoAddressDialog(context);
print(address?.postCode);    // 우편번호
print(address?.roadAddress); // 도로명 주소
```

- 휴대폰 화면에서는 `showKakaoAddressBottomSheet`로 아래에서 올라오는 시트를 열어요.
- 화면 안에 바로 넣으려면 크기를 준 `KakaoAddressWidget`을 쓰고, 주소를 고르면 검색 화면이 다시 준비돼요.
- 모바일과 웹을 한 패키지로 쓰고 지오코딩까지 필요하면 `kpostal`이 맞아요. 웹만 만들고 폼 안에 바로 넣고 싶다면 `kpostal_web`이 맞아요. 두 패키지 비교는 위 표에 있어요.
- 보안 정책을 쓰는 사이트는 `script-src`에 `https://t1.kakaocdn.net`, `frame-src`에 `https://postcode.map.kakao.com`을 허용해 주세요.
- 0.0.x에서 올리면 코드는 그대로 컴파일돼요. 바뀐 점과 옮기는 법은 [CHANGELOG](CHANGELOG.md)에 있어요.
- 1.x의 API는 고정이에요. 기존 코드를 깨는 변경은 2.0.0으로 내요.
- 이슈와 PR은 [dev-tryit/kpostal_web](https://github.com/dev-tryit/kpostal_web)에서 받아요.

## License

MIT
