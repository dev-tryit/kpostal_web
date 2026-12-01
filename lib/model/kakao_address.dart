/// An address the user picked in the Kakao Postcode search.
///
/// Field names follow the Kakao Postcode result object. The most used fields
/// are [postCode], [roadAddress], [jibunAddress] and [buildingName].
class KakaoAddress {
  /// 국가기초구역번호. The 5-digit postal code in use since 2015-08-01.
  final String postCode;

  /// 기본 주소. The default address of the searched type.
  final String address;

  /// 기본 영문 주소. The default address in English.
  final String addressEng;

  /// 도로명 주소. The road name address.
  final String roadAddress;

  /// 영문 도로명 주소. The road name address in English.
  final String roadAddressEng;

  /// 지번 주소. The lot number address. Falls back to `autoJibunAddress`.
  final String jibunAddress;

  /// 영문 지번 주소. The lot number address in English.
  final String jibunAddressEng;

  /// 건물관리번호. The building management number.
  final String buildingCode;

  /// 건물명. The building name, empty when the address has none.
  final String buildingName;

  /// 공동주택 여부. `Y` for apartments, otherwise `N`.
  final String apartment;

  /// 검색된 기본 주소 타입. `R` for road name, `J` for lot number.
  final String addressType;

  /// 도/시 이름. The province or metropolitan city.
  final String sido;

  /// 영문 도/시 이름.
  final String sidoEng;

  /// 시/군/구 이름. The city, county or district.
  final String sigungu;

  /// 영문 시/군/구 이름.
  final String sigunguEng;

  /// 시/군/구 코드.
  final String sigunguCode;

  /// 도로명 코드. The road name code, currently 7 digits.
  final String roadnameCode;

  /// 법정동/법정리 코드.
  final String bcode;

  /// 도로명. The road name without the building number.
  final String roadname;

  /// 영문 도로명.
  final String roadnameEng;

  /// 법정동/법정리 이름.
  final String bname;

  /// 영문 법정동/법정리 이름.
  final String bnameEng;

  /// 법정리의 읍/면 이름.
  final String bname1;

  /// 사용자가 입력한 검색어. The query the user typed.
  final String query;

  /// The address type the user picked in the result list. `R` or `J`.
  final String userSelectedType;

  /// The language of the picked address. `K` for Korean, `E` for English.
  final String userLanguageType;

  /// Creates an address. Most apps get one from the widget instead.
  KakaoAddress({
    required this.postCode,
    required this.address,
    required this.addressEng,
    required this.roadAddress,
    required this.roadAddressEng,
    required this.jibunAddress,
    required this.jibunAddressEng,
    required this.buildingCode,
    required this.buildingName,
    required this.apartment,
    required this.addressType,
    required this.sido,
    required this.sidoEng,
    required this.sigungu,
    required this.sigunguEng,
    required this.sigunguCode,
    required this.roadnameCode,
    required this.roadname,
    required this.roadnameEng,
    required this.bcode,
    required this.bname,
    required this.bnameEng,
    required this.query,
    required this.userSelectedType,
    required this.userLanguageType,
    required this.bname1,
  });

  /// Builds an address from the raw Kakao Postcode result.
  ///
  /// Missing or non-string values become an empty string, so a change in the
  /// Kakao result object does not crash your app.
  factory KakaoAddress.fromJson(Map<dynamic, dynamic> json) {
    String read(String key) {
      final value = json[key];
      return value is String ? value : (value?.toString() ?? '');
    }

    String readWithFallback(String key, String fallbackKey) {
      final value = read(key);
      return value.isNotEmpty ? value : read(fallbackKey);
    }

    return KakaoAddress(
      postCode: read(Constants.postCode),
      address: read(Constants.address),
      addressEng: read(Constants.addressEng),
      roadAddress: read(Constants.roadAddress),
      roadAddressEng: read(Constants.roadAddressEng),
      jibunAddress:
          readWithFallback(Constants.jibunAddress, Constants.autoJibunAddress),
      jibunAddressEng: readWithFallback(
          Constants.jibunAddressEng, Constants.autoJibunAddressEng),
      buildingCode: read(Constants.buildingCode),
      buildingName: read(Constants.buildingName),
      apartment: read(Constants.apartment),
      addressType: read(Constants.addressType),
      sido: read(Constants.sido),
      sidoEng: read(Constants.sidoEng),
      sigungu: read(Constants.sigungu),
      sigunguEng: read(Constants.sigunguEng),
      sigunguCode: read(Constants.sigunguCode),
      roadnameCode: read(Constants.roadnameCode),
      roadname: read(Constants.roadname),
      roadnameEng: read(Constants.roadnameEng),
      bcode: read(Constants.bcode),
      bname: read(Constants.bname),
      bname1: read(Constants.bname1),
      bnameEng: read(Constants.bnameEng),
      query: read(Constants.query),
      userSelectedType: read(Constants.userSelectedType),
      userLanguageType: read(Constants.userLanguageType),
    );
  }

  /// Returns the fields with the same keys as the Kakao Postcode result.
  Map<String, String> toJson() => {
        Constants.postCode: postCode,
        Constants.address: address,
        Constants.addressEng: addressEng,
        Constants.roadAddress: roadAddress,
        Constants.roadAddressEng: roadAddressEng,
        Constants.jibunAddress: jibunAddress,
        Constants.jibunAddressEng: jibunAddressEng,
        Constants.buildingCode: buildingCode,
        Constants.buildingName: buildingName,
        Constants.apartment: apartment,
        Constants.addressType: addressType,
        Constants.sido: sido,
        Constants.sidoEng: sidoEng,
        Constants.sigungu: sigungu,
        Constants.sigunguEng: sigunguEng,
        Constants.sigunguCode: sigunguCode,
        Constants.roadnameCode: roadnameCode,
        Constants.roadname: roadname,
        Constants.roadnameEng: roadnameEng,
        Constants.bcode: bcode,
        Constants.bname: bname,
        Constants.bname1: bname1,
        Constants.bnameEng: bnameEng,
        Constants.query: query,
        Constants.userSelectedType: userSelectedType,
        Constants.userLanguageType: userLanguageType,
      };

  @override
  String toString() {
    return '우편번호: $postCode, 주소: $userSelectedAddress';
  }

  /// The address in the type and language the user actually clicked.
  String get userSelectedAddress {
    if (userSelectedType == 'J') {
      if (userLanguageType == 'E') return jibunAddressEng;
      return jibunAddress;
    }
    if (userLanguageType == 'E') return roadAddressEng;
    return roadAddress;
  }
}

/// Keys of the Kakao Postcode result object.
class Constants {
  Constants._();

  /// The package name used in messages.
  static const String packageName = 'Kpostal';

  /// Korean locale.
  static const String localeKo = 'ko_KR';

  /// English locale.
  static const String localeUs = 'en_US';

  /// Key of [KakaoAddress.postCode].
  static const String postCode = 'zonecode';

  /// Key of [KakaoAddress.address].
  static const String address = 'address';

  /// Key of [KakaoAddress.addressEng].
  static const String addressEng = 'addressEnglish';

  /// Key of [KakaoAddress.roadAddress].
  static const String roadAddress = 'roadAddress';

  /// Key of [KakaoAddress.roadAddressEng].
  static const String roadAddressEng = 'roadAddressEnglish';

  /// Key of [KakaoAddress.jibunAddress].
  static const String jibunAddress = 'jibunAddress';

  /// Key of [KakaoAddress.jibunAddressEng].
  static const String jibunAddressEng = 'jibunAddressEnglish';

  /// Fallback key of [KakaoAddress.jibunAddress].
  static const String autoJibunAddress = 'autoJibunAddress';

  /// Fallback key of [KakaoAddress.jibunAddressEng].
  static const String autoJibunAddressEng = 'autoJibunAddressEnglish';

  /// Key of [KakaoAddress.buildingCode].
  static const String buildingCode = 'buildingCode';

  /// Key of [KakaoAddress.buildingName].
  static const String buildingName = 'buildingName';

  /// Key of [KakaoAddress.apartment].
  static const String apartment = 'apartment';

  /// Key of [KakaoAddress.addressType].
  static const String addressType = 'addressType';

  /// Key of [KakaoAddress.sido].
  static const String sido = 'sido';

  /// Key of [KakaoAddress.sidoEng].
  static const String sidoEng = 'sidoEnglish';

  /// Key of [KakaoAddress.sigungu].
  static const String sigungu = 'sigungu';

  /// Key of [KakaoAddress.sigunguEng].
  static const String sigunguEng = 'sigunguEnglish';

  /// Key of [KakaoAddress.sigunguCode].
  static const String sigunguCode = 'sigunguCode';

  /// Key of [KakaoAddress.roadnameCode].
  static const String roadnameCode = 'roadnameCode';

  /// Key of [KakaoAddress.roadname].
  static const String roadname = 'roadname';

  /// Key of [KakaoAddress.roadnameEng].
  static const String roadnameEng = 'roadnameEnglish';

  /// Key of [KakaoAddress.bcode].
  static const String bcode = 'bcode';

  /// Key of [KakaoAddress.bname].
  static const String bname = 'bname';

  /// Key of [KakaoAddress.bname1].
  static const String bname1 = 'bname1';

  /// Key of [KakaoAddress.bnameEng].
  static const String bnameEng = 'bnameEnglish';

  /// Key of [KakaoAddress.query].
  static const String query = 'query';

  /// Key of [KakaoAddress.userSelectedType].
  static const String userSelectedType = 'userSelectedType';

  /// Key of [KakaoAddress.userLanguageType].
  static const String userLanguageType = 'userLanguageType';
}
