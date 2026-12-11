import 'package:flutter/material.dart';
import '../theme.dart';
import '../config.dart';
import '../services/clinic_service.dart';
import '../services/location_service.dart';
import 'clinic_detail.dart';
import 'place_map.dart';

/// 병원 찾기.
/// 위치 권한은 첫 실행이 아니라 이 화면을 처음 열 때 이유와 함께 묻는다.
/// 거부해도 기능을 잠그지 않는다. 정렬 기준만 바뀐다.
class ClinicScreen extends StatefulWidget {
  const ClinicScreen({super.key});
  @override
  State<ClinicScreen> createState() => _ClinicScreenState();
}

class _ClinicScreenState extends State<ClinicScreen> {
  bool? located; // null = 아직 묻지 않음
  bool loading = false;
  bool deniedForever = false;
  List<Clinic> clinics = [];
  String filter = '전체';
  bool mapMode = false;

  static const filters = ['전체', '지금 진료중', '고양이 내과', '정형외과', '응급', '치과'];

  Future<void> _requestLocation() async {
    setState(() => loading = true);
    final r = await LocationService.request();
    if (!mounted) return;

    if (r == LocationResult.granted) {
      final list = await ClinicService.nearby();
      if (!mounted) return;
      setState(() {
        located = true;
        clinics = list;
        loading = false;
      });
    } else {
      setState(() {
        located = false;
        deniedForever = r == LocationResult.deniedForever;
        loading = false;
      });
      _loadWithoutLocation();
    }
  }

  Future<void> _loadWithoutLocation() async {
    // 부산 시청 좌표를 기본 지역으로 쓴다. 실제 앱에서는 지역 선택 화면을 붙인다.
    final list = await ClinicService.nearby(lat: 35.1796, lng: 129.0756);
    if (!mounted) return;
    setState(() {
      clinics = list;
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (located == null) return _permission();
    if (loading) {
      return const Center(child: CircularProgressIndicator(color: T.teal));
    }

    var rows = clinics.where((c) {
      if (filter == '전체') return true;
      if (filter == '지금 진료중') return c.hours != null && c.hours != '영업시간 미등록';
      return c.fields.contains(filter);
    }).toList();
    if (located!) rows.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));

    return RefreshIndicator(
      color: T.teal,
      onRefresh: () async =>
          located! ? await _requestLocation() : await _loadWithoutLocation(),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
        children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Row(mainAxisSize: MainAxisSize.min, children: [
              const Text('동물병원', style: T.h2),
              const SizedBox(width: 8),
              Text(located! ? '거리순' : '지역 내', style: T.label),
            ]),
            ListMapToggle(
                map: mapMode, onChanged: (v) => setState(() => mapMode = v)),
          ]),
          const SizedBox(height: 12),
          if (!Config.hasKakaoKey || ClinicService.usedFallback)
            Padding(
              padding: const EdgeInsets.only(bottom: T.cardGap),
              child: NCard(
                dashed: true,
                child: Text(
                  Config.hasKakaoKey
                      ? '병원 정보를 불러오지 못했어요. 예시 데이터를 보여드리고 있어요.'
                      : '지도 연동 전이라 예시 데이터를 보여드리고 있어요. '
                          '카카오 REST API 키를 넣으면 실제 근처 병원이 표시됩니다.',
                  style: T.sub,
                ),
              ),
            ),
          if (!located!) ...[
            NCard(
              dashed: true,
              onTap: deniedForever
                  ? () => LocationService.openSettings()
                  : _requestLocation,
              child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                          deniedForever
                              ? '설정에서 위치 권한을 켜면 거리순으로 볼 수 있어요'
                              : '위치 허용하고 거리순으로 보기',
                          style: T.sub.copyWith(color: T.teal)),
                    ),
                    const Icon(Icons.arrow_forward, size: 15, color: T.teal),
                  ]),
            ),
            const SizedBox(height: 12),
          ],
          Wrap(
            children: filters
                .map((f) => NPill(f,
                    on: filter == f, onTap: () => setState(() => filter = f)))
                .toList(),
          ),
          const SizedBox(height: 10),
          if (mapMode) ...[
            PlaceMap(
              // 예시 데이터는 지도에 올리지 않는다
              places: ClinicService.usedFallback ? const [] : rows,
              height: 340,
              onTap: (c) => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => ClinicDetailScreen(clinic: c))),
              emptyNote: ClinicService.usedFallback
                  ? '예시 데이터는 지도에 표시하지 않아요. 카카오 키를 넣으면 실제 근처 병원이 핀으로 나타나요.'
                  : '이 조건에 맞는 병원이 근처에 없어요.',
            ),
            const SizedBox(height: 6),
            const Text('핀을 누르면 병원 정보가 열려요. 초록 핀은 NOEV 등록 병원이에요.', style: T.fine),
            const SizedBox(height: 12),
          ],
          if (rows.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 40),
              child: Center(
                  child: Text('이 조건에 맞는 병원이 없어요.\n다른 분야를 선택해 보세요.',
                      textAlign: TextAlign.center, style: T.sub)),
            ),
          ...rows.map(_card),
          const SizedBox(height: 8),
          const Text(
              '병원 위치와 영업시간은 지도 서비스가 제공하는 정보입니다. '
              '방문 전에 병원에 직접 확인해 주세요.',
              style: T.fine),
        ],
      ),
    );
  }

  Widget _card(Clinic c) => Padding(
        padding: const EdgeInsets.only(bottom: T.cardGap),
        child: NCard(
          onTap: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => ClinicDetailScreen(clinic: c))),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Expanded(
                  child: Text(c.name,
                      style: const TextStyle(
                          fontFamily: T.body, fontSize: 14.5, color: T.ink))),
              Text(
                  located!
                      ? '${c.distanceKm.toStringAsFixed(1)}km'
                      : '지역 내',
                  style: T.label),
            ]),
            if (c.address.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(c.address, style: T.sub, maxLines: 1, overflow: TextOverflow.ellipsis),
            ],
            if (c.registered) ...[
              const SizedBox(height: 6),
              Row(children: [
                if (c.score != null) ...[
                  Text('★ ${c.score!.total.toStringAsFixed(1)}',
                      style: const TextStyle(
                          fontFamily: T.mono, fontSize: 12, color: T.gold)),
                  const SizedBox(width: 7),
                  Text('후기 ${c.score!.count}', style: T.sub),
                  const SizedBox(width: 7),
                ],
                if (c.vets.isNotEmpty)
                  Text('수의사 ${c.vets.length}명', style: T.sub),
              ]),
              const SizedBox(height: 6),
              Wrap(children: [
                const NTag('등록 병원'),
                ...c.fields.map((f) => NTag(f)),
              ]),
            ],
            if (c.hours != null) ...[
              const SizedBox(height: 4),
              Text(c.hours!, style: T.sub),
            ],
          ]),
        ),
      );

  Widget _permission() => ListView(
        padding: const EdgeInsets.fromLTRB(18, 40, 18, 28),
        children: [
          const Center(child: ProgressRing(value: 1, size: 62)),
          const SizedBox(height: 20),
          const Text('근처 병원을 찾으려면\n위치를 알아야 해요',
              textAlign: TextAlign.center, style: T.h1),
          const SizedBox(height: 10),
          Text('위치는 병원 목록을 정렬하는 데만 쓰고\n저장하거나 다른 곳에 보내지 않아요',
              textAlign: TextAlign.center, style: T.sub),
          const SizedBox(height: 22),
          NCard(
            child: Column(
              children: ['거리순으로 병원 정렬', '지금 진료 중인 곳만 보기', '응급 시 가장 가까운 곳']
                  .map((s) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 5),
                        child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(s,
                                  style: const TextStyle(
                                      fontFamily: T.body,
                                      fontSize: 13,
                                      color: T.ink)),
                              const Icon(Icons.check, size: 15, color: T.teal),
                            ]),
                      ))
                  .toList(),
            ),
          ),
          const SizedBox(height: 20),
          NButton('위치 허용하기', onTap: _requestLocation),
          const SizedBox(height: 9),
          NButton('지역을 직접 고를게요', secondary: true, onTap: () {
            setState(() {
              located = false;
              loading = true;
            });
            _loadWithoutLocation();
          }),
        ],
      );
}
