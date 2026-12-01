# kpostal_web

[![pub package](https://img.shields.io/pub/v/kpostal_web.png)](https://pub.dev/packages/kpostal_web)
[![pub points](https://img.shields.io/pub/points/kpostal_web.png)](https://pub.dev/packages/kpostal_web/score)
[![CI](https://img.shields.io/github/actions/workflow/status/dev-tryit/kpostal_web/ci.yml.png?label=CI)](https://github.com/dev-tryit/kpostal_web/actions/workflows/ci.yml)
[![license: MIT](https://img.shields.io/badge/license-MIT-blue.png)](https://github.com/dev-tryit/kpostal_web/blob/main/LICENSE)

**English** | [한국어](#한국어)

Korean address search that you put **straight into a Flutter Web form**, powered by the Kakao Postcode service.

<img src="https://raw.githubusercontent.com/dev-tryit/kpostal_web/main/screenshots/demo-mobile.gif" alt="Tap the field, search, pick: the form is filled" width="300">

**[Try the live demo](https://dev-tryit.github.io/kpostal_web/)**, built with `--wasm`.

## 30-second example

```sh
flutter pub add kpostal_web
```

```dart
import 'package:kpostal_web/kpostal_web.dart';

// A form field: tap it, search, and the picked address shows in it.
KakaoAddressField(
  onChanged: (address) => print(address.roadAddress), // 경기 성남시 분당구 판교역로 166
)

// Or open the search from anywhere and get the result back.
// A bottom sheet on phones, a dialog on wider screens.
final address = await showKakaoAddressSearch(context);
print(address?.postCode); // 13529
```

| Form field | Searching | Results | Filled |
| :-: | :-: | :-: | :-: |
| <img src="https://raw.githubusercontent.com/dev-tryit/kpostal_web/main/screenshots/wasm-6-field-empty.png" width="180"> | <img src="https://raw.githubusercontent.com/dev-tryit/kpostal_web/main/screenshots/wasm-7-searching.png" width="180"> | <img src="https://raw.githubusercontent.com/dev-tryit/kpostal_web/main/screenshots/wasm-8-results.png" width="180"> | <img src="https://raw.githubusercontent.com/dev-tryit/kpostal_web/main/screenshots/wasm-9-field-filled.png" width="180"> |

## Why kpostal_web

- **Embed anywhere.** Put the search in a form field, a dialog, a bottom sheet or next to your inputs. No new route, no extra `Scaffold`.
- **No intermediate page.** Kakao's script runs inside your own app on your own domain. `scriptUrl` can point at a copy you host yourself.
- **Wasm ready.** Built on `package:web` and `dart:js_interop`, tested in Chrome with both the JavaScript and the `--wasm` build.
- **One dependency.** Only `package:web`. Works with Flutter 3.22 and later.

## How is it different from kpostal?

[`kpostal`](https://pub.dev/packages/kpostal) is the established package for Korean address search. It covers Android, iOS, macOS and web through `webview_flutter`, and adds geocoding. Choose it when you want one package for mobile and web. Choose `kpostal_web` when you build for the web and want the search inside your form.

| | kpostal 2.0.1 | kpostal_web |
| :- | :- | :- |
| Platforms | Android, iOS, macOS, Web | Web |
| How the search is shown on the web | `webview_flutter` page in an iframe, opened with `Navigator.push` | Kakao's script embedded in your widget tree |
| Inside a dialog, bottom sheet or form, no `Scaffold` | On its roadmap | Yes |
| Search page on your own domain | On its roadmap | Yes, no intermediate page; `scriptUrl` can point at your own copy |
| Wasm build | Not stated | Yes, tested |
| Geocoding | Yes | No, pass the address to a geocoding API |
| Dependencies | `webview_flutter`, `geocoding`, `web` | `web` |
| Minimum Flutter | 3.38 | 3.22 |

Facts about kpostal come from its pub.dev page and README on 2026-12-01.

## Usage

| What you want | Use |
| :- | :- |
| A field in a form | `KakaoAddressField(onChanged: ...)` |
| Open the search, size picked for you | `await showKakaoAddressSearch(context)` |
| Always a dialog | `await showKakaoAddressDialog(context)` |
| Always a bottom sheet | `await showKakaoAddressBottomSheet(context)` |
| The search inside your own layout | `KakaoAddressWidget(onComplete: ...)` in a sized box |

**Your own field design.** `KakaoAddressField` draws a simple outlined box. To use your design system, pass `builder` and call `openSearch`:

```dart
KakaoAddressField(
  onChanged: (address) => setState(() => _address = address),
  builder: (context, address, openSearch) => TextFormField(
    key: ValueKey(address?.roadAddress),
    initialValue: address?.roadAddress,
    readOnly: true,
    onTap: openSearch,
    decoration: const InputDecoration(labelText: '주소'),
  ),
)
```

**Inline search.** Give `KakaoAddressWidget` a size. After a pick it resets for the next search:

```dart
SizedBox(
  height: 480,
  child: KakaoAddressWidget(
    onComplete: (address) => setState(() => _address = address),
    onError: (error) => debugPrint('$error'),
  ),
)
```

| Dialog | Inline next to a result |
| :-: | :-: |
| <img src="https://raw.githubusercontent.com/dev-tryit/kpostal_web/main/screenshots/wasm-2-dialog-result.png" width="360"> | <img src="https://raw.githubusercontent.com/dev-tryit/kpostal_web/main/screenshots/wasm-3-inline-result.png" width="360"> |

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

## Platforms and Wasm

| Web | Android | iOS | macOS | Windows | Linux |
| :-: | :-: | :-: | :-: | :-: | :-: |
| ✅ | notice only | notice only | notice only | notice only | notice only |

"Notice only" means the package compiles and the search area shows a short message, so an app that also targets mobile can depend on it. Use `kpostal` there, for example behind `kIsWeb`.

```sh
flutter build web          # JavaScript
flutter build web --wasm   # WebAssembly
```

The example app is tested in Chrome with both builds, from typing a search to getting the address back.

## FAQ

**Do I need an API key?**
No. Kakao Postcode is free and needs no key.

**My site uses a Content Security Policy.**
Allow `https://t1.kakaocdn.net` in `script-src` and `https://postcode.map.kakao.com` in `frame-src`. Kakao recommends allowing `*.kakaocdn.net`.

**Can I host the script myself?**
Yes. Copy Kakao's `postcode.v2.js` to your domain and pass its address as `scriptUrl`. The search results still come from Kakao.

**Can I get coordinates?**
Kakao Postcode does not return coordinates. Pass the address to a geocoding API such as the Kakao Local API, which needs your own key.

**I am upgrading from 0.0.x.**
Your code keeps compiling. `onClose` is now optional, `JsUtil` is deprecated and will be removed in 2.0.0, and the script now loads from `t1.kakaocdn.net`. The [CHANGELOG](https://github.com/dev-tryit/kpostal_web/blob/main/CHANGELOG.md) has step-by-step notes.

## Versioning and roadmap

kpostal_web follows semantic versioning. The 1.x API is stable, and any breaking change will ship as 2.0.0.

- ✅ `package:web`, `dart:js_interop` and Wasm
- ✅ Form field, dialog, bottom sheet and inline widget
- ✅ Example app and live demo
- ⬜ Chrome end-to-end test in CI

## Contributing

Issues and pull requests are welcome at [dev-tryit/kpostal_web](https://github.com/dev-tryit/kpostal_web). Before a pull request, run `dart format .`, `flutter analyze` and `flutter test`.

---

## 한국어

Flutter Web **폼 안에 바로 넣는** 한국 주소 검색 패키지예요. 카카오 우편번호 서비스를 써요. **[데모 열기](https://dev-tryit.github.io/kpostal_web/)**

```dart
// 폼 필드: 누르면 검색이 열리고, 고른 주소가 칸에 들어가요.
KakaoAddressField(onChanged: (address) => print(address.roadAddress))

// 어디서든 검색을 열고 결과를 받아요. 휴대폰은 바텀시트, 넓은 화면은 다이얼로그예요.
final address = await showKakaoAddressSearch(context);
```

- **어디든 넣기:** 폼 필드, 다이얼로그, 바텀시트, 입력 칸 옆에 바로 넣어요. 새 화면이나 `Scaffold`가 필요 없어요.
- **중간 페이지 없음:** 카카오 스크립트가 내 앱, 내 도메인 안에서 돌아요. `scriptUrl`로 직접 올린 스크립트 사본을 쓸 수도 있어요.
- **Wasm 지원:** JavaScript 빌드와 `--wasm` 빌드 모두 Chrome에서 검색부터 결과 반환까지 시험했어요.
- 모바일과 웹을 한 패키지로 쓰고 지오코딩까지 필요하면 `kpostal`이 맞아요. 웹만 만들고 폼 안에 바로 넣고 싶다면 `kpostal_web`이 맞아요.
- 보안 정책을 쓰는 사이트는 `script-src`에 `https://t1.kakaocdn.net`, `frame-src`에 `https://postcode.map.kakao.com`을 허용해 주세요.
- 0.0.x 코드는 그대로 컴파일돼요. 1.x의 API는 고정이고, 기존 코드를 깨는 변경은 2.0.0으로 내요.
- 이슈와 PR은 [dev-tryit/kpostal_web](https://github.com/dev-tryit/kpostal_web)에서 받아요.

## License

MIT
