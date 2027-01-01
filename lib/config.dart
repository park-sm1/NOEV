/// 아직 열지 않은 기능.
///
/// v0.5 에서는 기록 · 일정 · 진료 준비 · 품종 가이드만 남겼다.
/// 병원 찾기, 진료비, 병원 등록, 산책, 미용, 펫시터, 스토어, 보험, 도우미 화면은
/// 파일을 지우지 않고 그대로 두었다. 실제로 동작할 준비(지도 키, 서버, 제휴)가
/// 끝난 것부터 [later] 를 켜고 메뉴에 다시 연결한다.
class Features {
  static const later = false;
}

/// 앱 설정값.
///
/// [kakaoRestApiKey] 는 카카오 개발자 사이트에서 발급받아 넣습니다.
/// 발급 방법은 배포 안내서 3장을 참고하세요.
///
/// 키를 넣지 않아도 앱은 정상 동작합니다.
/// 이 경우 병원 목록이 예시 데이터로 표시되고 화면에 안내가 뜹니다.
///
/// 주의: 이 파일을 공개 저장소에 그대로 올리지 마세요.
/// 실제 운영에서는 --dart-define 으로 주입하는 방식을 권장합니다.
///   flutter run --dart-define=KAKAO_KEY=발급받은키
class Config {
  static const kakaoRestApiKey =
      String.fromEnvironment('KAKAO_KEY', defaultValue: '');

  static bool get hasKakaoKey => kakaoRestApiKey.isNotEmpty;

  /// 병원 검색 반경 (미터)
  static const searchRadius = 5000;

  /// 한 번에 가져올 병원 수
  static const searchLimit = 15;
}
