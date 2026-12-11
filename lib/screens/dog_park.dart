import 'package:flutter/material.dart';
import '../theme.dart';
import '../services/clinic_service.dart';
import '../services/link_service.dart';
import '../services/location_service.dart';
import 'place_map.dart';

/// 근처 반려견 놀이터 찾기.
///
/// 병원·미용실과 같은 지도 검색을 쓰되 검색어만 다르다.
/// 지도 키가 없거나 검색에 실패하면 병원 예시 데이터를 놀이터처럼 보여주지 않고,
/// 카카오맵 검색으로 바로 넘긴다.
class DogParkScreen extends StatefulWidget {
  const DogParkScreen({super.key});
  @override
  State<DogParkScreen> createState() => _DogParkScreenState();
}

class _DogParkScreenState extends State<DogParkScreen> {
  static const keyword = '반려견놀이터';
  bool? located;
  bool loading = false;
  bool failed = false;
  List<Clinic> parks = [];

  static String get _mapSearch =>
      'https://map.kakao.com/link/search/${Uri.encodeComponent('반려견 놀이터')}';

  Future<void> _load() async {
    setState(() => loading = true);
    final r = await LocationService.request();
    if (!mounted) return;
    located = r == LocationResult.granted;
    if (located != true) {
      setState(() {
        loading = false;
        failed = true;
      });
      return;
    }
    final list = await ClinicService.nearby(keyword: keyword);
    if (!mounted) return;
    setState(() {
      loading = false;
      failed = ClinicService.usedFallback;
      parks = failed ? [] : list;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SubPage(
      title: '반려견 놀이터',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 4, 18, 28),
        children: [
          const Text(
              '목줄을 풀고 뛰어놀 수 있도록 울타리를 친 공간이에요. '
              '지자체가 운영하는 곳이 많고, 곳마다 이용 시간과 규칙이 달라요.',
              style: T.bodyS),
          const SizedBox(height: 14),
          if (located == null && !loading)
            NCard(
              dashed: true,
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('위치를 알려주시면 가까운 놀이터부터 보여드릴게요', style: T.bodyS),
                    const SizedBox(height: 10),
                    NButton('위치 허용하고 찾기', onTap: _load),
                    const SizedBox(height: 8),
                    NButton('카카오맵에서 찾기',
                        secondary: true,
                        onTap: () => LinkService.openUrl(_mapSearch)),
                  ]),
            )
          else if (loading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 30),
              child: Center(child: CircularProgressIndicator(color: T.teal)),
            )
          else if (failed || parks.isEmpty)
            NCard(
              dashed: true,
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                        located != true
                            ? '위치를 쓸 수 없어 앱 안에서 찾지 못했어요.'
                            : (failed
                                ? '지도 연동 전이라 앱 안에서 찾지 못했어요.'
                                : '가까운 곳에서 찾지 못했어요.'),
                        style: T.bodyS),
                    const SizedBox(height: 10),
                    NButton('카카오맵에서 찾기',
                        onTap: () => LinkService.openUrl(_mapSearch)),
                  ]),
            )
          else ...[
            PlaceMap(
                places: parks,
                height: 240,
                onTap: (s) => LinkService.openMap(
                    name: s.name, lat: s.lat, lng: s.lng, placeUrl: s.url)),
            const SizedBox(height: 12),
            ...parks.map((s) => Padding(
                  padding: const EdgeInsets.only(bottom: T.cardGap),
                  child: NCard(
                    onTap: () => LinkService.openMap(
                        name: s.name, lat: s.lat, lng: s.lng, placeUrl: s.url),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(children: [
                            Expanded(
                              child: Text(s.name,
                                  style: const TextStyle(
                                      fontFamily: T.body,
                                      fontSize: 14.5,
                                      color: T.ink)),
                            ),
                            Text('${s.distanceKm.toStringAsFixed(1)}km',
                                style: T.label),
                          ]),
                          if (s.address.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(s.address,
                                style: T.sub,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis),
                          ],
                        ]),
                  ),
                )),
          ],

          const SectionLabel('들어가기 전에'),
          const NCard(
            child: Text(
                '· 입구 안내문에서 이용 시간, 크기별 구역, 출입 조건을 먼저 확인하세요.\n'
                '· 안에서는 목줄을 풀어도 되지만, 들어가고 나올 때는 다시 채워요.\n'
                '· 배변봉투를 챙기고 바로 치워요.\n'
                '· 다른 개와 긴장하는 모습이 보이면 바로 불러 나오세요.\n'
                '· 발정 중이거나 아픈 날은 쉬어 가요.',
                style: T.bodyS),
          ),
          const SizedBox(height: 10),
          const Text(
              '놀이터 정보는 지도 서비스가 제공하는 것입니다. 운영 여부와 규칙은 각 운영 기관에 확인해 주세요.',
              style: T.fine),
        ],
      ),
    );
  }
}
