import 'package:geolocator/geolocator.dart';

/// 위치 권한과 좌표 조회.
///
/// 권한은 앱 첫 실행이 아니라 병원 화면을 처음 열 때 요청한다.
/// 거부해도 기능을 잠그지 않는다. 정렬 기준만 바뀐다.
enum LocationResult { granted, denied, deniedForever, serviceOff }

class LocationService {
  static Position? last;

  /// 현재 위치를 가져온다. 실패해도 예외를 던지지 않고 결과만 알려준다.
  static Future<LocationResult> request() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return LocationResult.serviceOff;
    }

    var p = await Geolocator.checkPermission();
    if (p == LocationPermission.denied) {
      p = await Geolocator.requestPermission();
    }
    if (p == LocationPermission.denied) return LocationResult.denied;
    if (p == LocationPermission.deniedForever) {
      return LocationResult.deniedForever;
    }

    try {
      last = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 10),
        ),
      );
      return LocationResult.granted;
    } catch (_) {
      // 시간 초과 시 마지막으로 알려진 위치라도 써 본다.
      last = await Geolocator.getLastKnownPosition();
      return last != null ? LocationResult.granted : LocationResult.denied;
    }
  }

  /// 설정 화면 열기. 영구 거부 상태에서만 안내한다.
  static Future<void> openSettings() => Geolocator.openAppSettings();

  static double distanceKm(double lat, double lng) {
    if (last == null) return 0;
    return Geolocator.distanceBetween(
            last!.latitude, last!.longitude, lat, lng) /
        1000;
  }
}
