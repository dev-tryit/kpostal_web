import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kpostal_web/kpostal_web.dart';

/// An example result shaped like the Kakao Postcode `oncomplete` data.
const Map<String, Object?> _sample = {
  'zonecode': '13529',
  'address': '경기 성남시 분당구 판교역로 166',
  'addressEnglish': '166 Pangyoyeok-ro, Bundang-gu, Seongnam-si, Gyeonggi-do',
  'roadAddress': '경기 성남시 분당구 판교역로 166',
  'roadAddressEnglish':
      '166 Pangyoyeok-ro, Bundang-gu, Seongnam-si, Gyeonggi-do',
  'jibunAddress': '',
  'jibunAddressEnglish': '',
  'autoJibunAddress': '경기 성남시 분당구 백현동 532',
  'autoJibunAddressEnglish': '532 Baekhyeon-dong, Bundang-gu, Seongnam-si',
  'buildingCode': '4113510900105320000000001',
  'buildingName': '카카오 판교아지트',
  'apartment': 'N',
  'addressType': 'R',
  'sido': '경기',
  'sigungu': '성남시 분당구',
  'roadname': '판교역로',
  'bname': '백현동',
  'query': '판교역로 166',
  'userSelectedType': 'R',
  'userLanguageType': 'K',
};

void main() {
  group('KakaoAddress.fromJson', () {
    test('reads the main fields', () {
      final address = KakaoAddress.fromJson(_sample);
      expect(address.postCode, '13529');
      expect(address.roadAddress, '경기 성남시 분당구 판교역로 166');
      expect(address.buildingName, '카카오 판교아지트');
    });

    test('falls back to autoJibunAddress when jibunAddress is empty', () {
      final address = KakaoAddress.fromJson(_sample);
      expect(address.jibunAddress, '경기 성남시 분당구 백현동 532');
      expect(address.jibunAddressEng,
          '532 Baekhyeon-dong, Bundang-gu, Seongnam-si');
    });

    test('turns missing keys into empty strings instead of throwing', () {
      final address = KakaoAddress.fromJson(const {'zonecode': '06236'});
      expect(address.postCode, '06236');
      expect(address.sidoEng, '');
      expect(address.bname1, '');
    });

    test('userSelectedAddress follows the picked type and language', () {
      final road = KakaoAddress.fromJson(_sample);
      expect(road.userSelectedAddress, road.roadAddress);

      final jibunEnglish = KakaoAddress.fromJson({
        ..._sample,
        'userSelectedType': 'J',
        'userLanguageType': 'E',
      });
      expect(jibunEnglish.userSelectedAddress, jibunEnglish.jibunAddressEng);
    });

    test('toJson round-trips through fromJson', () {
      final address = KakaoAddress.fromJson(_sample);
      final again = KakaoAddress.fromJson(address.toJson());
      expect(again.toJson(), address.toJson());
    });
  });

  group('outside the web', () {
    Widget app(Widget Function(BuildContext) builder) => WidgetsApp(
          color: const Color(0xFFFFFFFF),
          pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
              pageBuilder: (context, _, __) => builder(context)),
          home: Builder(builder: builder),
        );

    testWidgets('KakaoAddressWidget shows the web-only notice', (tester) async {
      await tester
          .pumpWidget(app((_) => KakaoAddressWidget(onComplete: (_) {})));
      expect(find.textContaining('Flutter Web only'), findsOneWidget);
    });

    testWidgets('the dialog opens and closes with null', (tester) async {
      KakaoAddress? result = _placeholder;
      await tester.pumpWidget(app((context) => GestureDetector(
            onTap: () async => result = await showKakaoAddressDialog(context),
            child: const Text('open'),
          )));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text('주소 검색'), findsOneWidget);

      await tester.tap(find.text('✕'));
      await tester.pumpAndSettle();
      expect(find.text('주소 검색'), findsNothing);
      expect(result, isNull);
    });

    testWidgets('the bottom sheet uses the given title', (tester) async {
      await tester.pumpWidget(app((context) => GestureDetector(
            onTap: () => showKakaoAddressBottomSheet(context, title: '배송지 검색'),
            child: const Text('open'),
          )));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text('배송지 검색'), findsOneWidget);
    });

    testWidgets('showKakaoAddressSearch picks a sheet on a narrow screen',
        (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(app((context) => GestureDetector(
            onTap: () => showKakaoAddressSearch(context, title: '좁은 화면'),
            child: const Text('open'),
          )));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      final panel = tester.getRect(find.text('좁은 화면'));
      // The sheet takes 90% of the height, so its title sits low on screen.
      expect(panel.top, greaterThan(844 * 0.05));
      expect(panel.top, lessThan(844 * 0.2));
    });

    testWidgets('KakaoAddressField shows the hint, then the initial value',
        (tester) async {
      await tester.pumpWidget(app((_) => KakaoAddressField(onChanged: (_) {})));
      expect(find.text('주소 검색'), findsOneWidget);

      await tester.pumpWidget(app((_) => KakaoAddressField(
            key: const ValueKey('withValue'),
            initialValue: KakaoAddress.fromJson(_sample),
            onChanged: (_) {},
          )));
      expect(find.text('(13529) 경기 성남시 분당구 판교역로 166'), findsOneWidget);
    });

    testWidgets(
        'KakaoAddressField opens the search and keeps the value on close',
        (tester) async {
      var changed = 0;
      await tester.pumpWidget(app((_) => KakaoAddressField(
            hintText: '주소를 검색하세요',
            title: '주소 찾기',
            onChanged: (_) => changed++,
          )));
      await tester.tap(find.text('주소를 검색하세요'));
      await tester.pumpAndSettle();
      expect(find.text('주소 찾기'), findsOneWidget);

      await tester.tap(find.text('✕'));
      await tester.pumpAndSettle();
      expect(find.text('주소를 검색하세요'), findsOneWidget);
      expect(changed, 0);
    });

    testWidgets('KakaoAddressField builder gets openSearch', (tester) async {
      await tester.pumpWidget(app((_) => KakaoAddressField(
            onChanged: (_) {},
            builder: (context, address, openSearch) => GestureDetector(
              onTap: openSearch,
              child: Text(address?.roadAddress ?? 'custom'),
            ),
          )));
      await tester.tap(find.text('custom'));
      await tester.pumpAndSettle();
      expect(find.text('주소 검색'), findsOneWidget);
    });
  });
}

final KakaoAddress _placeholder = KakaoAddress.fromJson(const {});
