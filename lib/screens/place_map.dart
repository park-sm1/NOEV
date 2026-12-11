import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../theme.dart';
import '../services/clinic_service.dart';
import '../services/link_service.dart';
import '../services/location_service.dart';

/// 장소 지도.
///
/// 병원·미용실·반려견 놀이터·장례식장 화면에서 같이 쓴다.
/// 바탕 지도는 OpenStreetMap, 장소는 카카오 로컬 API 검색 결과다.
///
/// 지키는 것
///   예시 데이터는 지도에 올리지 않는다. 실제 거리에 가짜 병원이 찍히면
///   보호자가 그곳을 실제 병원으로 믿을 수 있다. [places] 에는 실제 검색 결과만 넘긴다.
///   OpenStreetMap 바탕 지도는 출처 표기가 의무라서 오른쪽 아래에 남긴다.
///
/// 운영 단계에서는 바탕 지도를 상용 타일(카카오·네이버 지도 SDK 등)로 바꾼다.
/// OpenStreetMap 공용 서버는 대량 트래픽용이 아니다.
class PlaceMap extends StatelessWidget {
  final List<Clinic> places;
  final double? centerLat;
  final double? centerLng;
  final double height;
  final void Function(Clinic)? onTap;
  final String? emptyNote;

  const PlaceMap({
    super.key,
    required this.places,
    this.centerLat,
    this.centerLng,
    this.height = 260,
    this.onTap,
    this.emptyNote,
  });

  // 위치를 모를 때 쓰는 기본 지역 (부산 시청). 병원 목록의 기본값과 같다.
  static const _defaultLat = 35.1796;
  static const _defaultLng = 129.0756;

  @override
  Widget build(BuildContext context) {
    final me = LocationService.last;
    final center = LatLng(
      centerLat ?? me?.latitude ?? _defaultLat,
      centerLng ?? me?.longitude ?? _defaultLng,
    );
    final points = places
        .where((p) => p.lat != 0 && p.lng != 0)
        .map((p) => LatLng(p.lat, p.lng))
        .toList();

    // 장소가 둘 이상이면 모두 보이게 맞추고, 아니면 중심에서 시작한다.
    final options = points.length >= 2
        ? MapOptions(
            initialCameraFit: CameraFit.coordinates(
              coordinates: [...points, if (me != null) center],
              padding: const EdgeInsets.all(36),
              maxZoom: 16,
            ),
          )
        : MapOptions(
            initialCenter: points.isEmpty ? center : points.first,
            initialZoom: 14,
          );

    return ClipRRect(
      borderRadius: BorderRadius.circular(T.radiusCard),
      child: Container(
        height: height,
        decoration: BoxDecoration(
          border: Border.all(color: T.rule),
          borderRadius: BorderRadius.circular(T.radiusCard),
        ),
        child: Stack(children: [
          FlutterMap(
            // 검색 결과가 바뀌면 카메라를 다시 맞추도록 새로 그린다.
            key: ValueKey(places.map((e) => e.id).join(',')),
            options: options,
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.noev.app',
              ),
              MarkerLayer(markers: [
                if (me != null)
                  Marker(
                    point: LatLng(me.latitude, me.longitude),
                    width: 22,
                    height: 22,
                    child: Container(
                      decoration: BoxDecoration(
                        color: T.teal,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                        boxShadow: const [
                          BoxShadow(color: Color(0x33000000), blurRadius: 4)
                        ],
                      ),
                    ),
                  ),
                for (final p in places.where((p) => p.lat != 0 && p.lng != 0))
                  Marker(
                    point: LatLng(p.lat, p.lng),
                    width: 34,
                    height: 34,
                    alignment: Alignment.topCenter,
                    child: GestureDetector(
                      onTap: onTap == null ? null : () => onTap!(p),
                      child: Tooltip(
                        message: p.name,
                        child: Icon(Icons.location_on,
                            size: 34,
                            color: p.registered ? T.teal : T.stamp),
                      ),
                    ),
                  ),
              ]),
              RichAttributionWidget(
                attributions: [
                  TextSourceAttribution(
                    'OpenStreetMap contributors',
                    onTap: () => LinkService.openUrl(
                        'https://www.openstreetmap.org/copyright'),
                  ),
                ],
              ),
            ],
          ),
          if (places.isEmpty && emptyNote != null)
            Positioned(
              left: 10,
              right: 10,
              top: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                decoration: BoxDecoration(
                  color: T.card.withValues(alpha: 0.95),
                  borderRadius: BorderRadius.circular(T.radiusBtn),
                  border: Border.all(color: T.rule2),
                ),
                child: Text(emptyNote!, style: T.sub),
              ),
            ),
        ]),
      ),
    );
  }
}

/// 목록 / 지도 전환 버튼
class ListMapToggle extends StatelessWidget {
  final bool map;
  final ValueChanged<bool> onChanged;
  const ListMapToggle({super.key, required this.map, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    Widget seg(String label, IconData icon, bool v) {
      final on = map == v;
      return InkWell(
        onTap: () => onChanged(v),
        borderRadius: BorderRadius.circular(6),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
          decoration: BoxDecoration(
            color: on ? T.card : Colors.transparent,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 14, color: on ? T.deep : T.faint),
            const SizedBox(width: 4),
            Text(label,
                style: TextStyle(
                    fontFamily: T.body,
                    fontSize: 12.5,
                    color: on ? T.deep : T.soft)),
          ]),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
          color: T.wash, borderRadius: BorderRadius.circular(T.radiusBtn)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        seg('목록', Icons.list, false),
        seg('지도', Icons.map_outlined, true),
      ]),
    );
  }
}
