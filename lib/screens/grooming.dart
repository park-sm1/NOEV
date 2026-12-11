import 'package:flutter/material.dart';
import '../main.dart';
import '../models.dart';
import '../theme.dart';
import '../config.dart';
import '../logic/cards.dart';
import '../services/clinic_service.dart';
import '../services/location_service.dart';
import '../services/link_service.dart';
import 'place_map.dart';

/// 미용실 찾기.
/// 병원 검색과 같은 지도 API를 쓰되 검색어만 다르다.
/// 미용은 의료가 아니므로 진단 관련 안내는 하지 않고,
/// 대신 맡기기 전에 확인할 것과 미용 후 관찰할 것을 안내한다.
class GroomingScreen extends StatefulWidget {
  const GroomingScreen({super.key});
  @override
  State<GroomingScreen> createState() => _GroomingScreenState();
}

class _GroomingScreenState extends State<GroomingScreen> {
  bool? located;
  bool loading = false;
  List<Clinic> shops = [];

  Future<void> _load({bool useLocation = true}) async {
    setState(() => loading = true);
    if (useLocation) {
      final r = await LocationService.request();
      if (!mounted) return;
      located = r == LocationResult.granted;
    } else {
      located = false;
    }
    final list = await ClinicService.nearby(
      keyword: '애견미용',
      lat: located == true ? null : 35.1796,
      lng: located == true ? null : 129.0756,
    );
    if (!mounted) return;
    setState(() {
      shops = list;
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = store.pet!;
    final breed = PetLogic.breedOf(p.species, p.breedName);
    final coat = breed?.traits ?? '';
    final risks = PetLogic.risksOf(p).map((r) => r.name).join(' ');

    // 미용 전에 꼭 알려야 하는 것들
    final tells = <String>[];
    if (risks.contains('단두') || risks.contains('기관') || risks.contains('호흡')) {
      tells.add('숨이 짧은 체형이라 미용 중 헐떡임이 심할 수 있어요. 미리 알리고 쉬는 시간을 요청하세요.');
    }
    if (risks.contains('심근') || risks.contains('승모판') || risks.contains('심장')) {
      tells.add('심장 관련 보고가 있는 품종이에요. 장시간 보정이 부담이 될 수 있어 미리 알리세요.');
    }
    if (risks.contains('슬개골') || risks.contains('관절') || risks.contains('디스크')) {
      tells.add('관절이 약한 편이라 미용대 위에서 미끄러지지 않게 해달라고 요청하세요.');
    }
    if (risks.contains('아토피') || risks.contains('피부') || risks.contains('말라세지아')) {
      tells.add('피부가 예민해요. 쓰는 샴푸를 물어보고, 미용 후 붉어지는지 확인하세요.');
    }
    if (coat.contains('장모')) {
      tells.add('털이 길어 뭉치기 쉬워요. 심하게 뭉쳤다면 무리하게 빗기보다 짧게 깎는 편이 덜 아픕니다.');
    }
    if (coat.contains('무모')) {
      tells.add('털이 없어 피부가 직접 자극을 받아요. 목욕 위주로 부드럽게 요청하세요.');
    }
    final age = PetLogic.ageYears(p);
    if (age != null && age >= 9) {
      tells.add('나이가 있어 오래 서 있기 힘들 수 있어요. 짧게 나눠서 하는 방법을 상의해 보세요.');
    }

    return Scaffold(
      backgroundColor: T.appBg,
      appBar: AppBar(
        backgroundColor: T.appBg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: T.soft, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('미용실 찾기',
            style: TextStyle(
                fontFamily: T.body,
                fontSize: 14.5,
                fontWeight: FontWeight.w500,
                color: T.ink)),
        titleSpacing: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 4, 18, 28),
        children: [
          // 우리 아이 특성
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
                color: T.deep, borderRadius: BorderRadius.circular(T.radiusCard)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${p.name}의 미용 전 참고',
                  style: T.label.copyWith(color: const Color(0x99DDE8E2))),
              const SizedBox(height: 6),
              Text('${PetLogic.breedLabel(p)} · ${PetLogic.ageLabel(p)}${coat.isEmpty ? '' : ' · $coat'}',
                  style: const TextStyle(
                      fontFamily: T.body,
                      fontSize: 14,
                      color: Color(0xFFFCFDFA))),
            ]),
          ),

          if (tells.isNotEmpty) ...[
            const SizedBox(height: 18),
            Text('미용실에 꼭 말씀하세요', style: T.label),
            const SizedBox(height: 8),
            ...tells.map((t) => Padding(
                  padding: const EdgeInsets.only(bottom: T.cardGap),
                  child: NCard(child: Text(t, style: T.bodyS)),
                )),
          ],

          const SizedBox(height: 18),
          Text('미용 후에 봐주세요', style: T.label),
          const SizedBox(height: 8),
          NCard(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text('· 피부가 붉어지거나 오돌토돌해지지 않았는지',
                      style: T.bodyS),
                  SizedBox(height: 4),
                  Text('· 귀 안쪽이 붉거나 냄새가 나지 않는지', style: T.bodyS),
                  SizedBox(height: 4),
                  Text('· 발톱 주변이나 발가락 사이에 상처가 없는지', style: T.bodyS),
                  SizedBox(height: 4),
                  Text('· 평소보다 심하게 처지거나 숨을 헐떡이지 않는지', style: T.bodyS),
                ]),
          ),
          const SizedBox(height: 8),
          NButton('변화가 있으면 기록해 두기', secondary: true, onTap: () {
            store.addLog(LogType.note, text: '미용 후 관찰 — ');
            ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('기록에 항목을 만들었어요')));
          }),

          // 목록
          const SizedBox(height: 22),
          Text('근처 미용실', style: T.label),
          const SizedBox(height: 8),
          if (located == null && !loading) ...[
            NCard(
              dashed: true,
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('위치를 알려주시면 가까운 곳부터 보여드릴게요', style: T.bodyS),
                    const SizedBox(height: 10),
                    NButton('위치 허용하고 찾기', onTap: () => _load()),
                    const SizedBox(height: 8),
                    NButton('지역으로 찾기',
                        secondary: true, onTap: () => _load(useLocation: false)),
                  ]),
            ),
          ] else if (loading) ...[
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 30),
              child: Center(child: CircularProgressIndicator(color: T.teal)),
            ),
          ] else ...[
            if (!Config.hasKakaoKey || ClinicService.usedFallback)
              Padding(
                padding: const EdgeInsets.only(bottom: T.cardGap),
                child: NCard(
                  dashed: true,
                  child: Text(
                      Config.hasKakaoKey
                          ? '미용실 정보를 불러오지 못했어요.'
                          : '지도 연동 전이라 예시로 보여드리고 있어요. 카카오 API 키를 넣으면 실제 미용실이 표시됩니다.',
                      style: T.sub),
                ),
              ),
            if (!ClinicService.usedFallback && shops.isNotEmpty) ...[
              PlaceMap(places: shops, height: 220, onTap: _sheet),
              const SizedBox(height: 12),
            ],
            ...shops.map((s) => Padding(
                  padding: const EdgeInsets.only(bottom: T.cardGap),
                  child: NCard(
                    onTap: () => _sheet(s),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(s.name,
                                      style: const TextStyle(
                                          fontFamily: T.body,
                                          fontSize: 14.5,
                                          color: T.ink)),
                                ),
                                Text(
                                    located == true
                                        ? '${s.distanceKm.toStringAsFixed(1)}km'
                                        : '지역 내',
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

          const SizedBox(height: 10),
          const Text(
              '미용실 정보는 지도 서비스가 제공하는 것입니다. NOEV가 미용 실력이나 서비스를 평가하지 않으며, '
              '예약과 이용은 각 업체와 직접 진행하셔야 합니다.',
              style: T.fine),
        ],
      ),
    );
  }

  void _sheet(Clinic s) {
    showModalBottomSheet(
      context: context,
      backgroundColor: T.appBg,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(18),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(s.name, style: T.h2),
          const SizedBox(height: 6),
          Text(s.address, style: T.sub, textAlign: TextAlign.center),
          const SizedBox(height: 14),
          if (s.phone != null)
            Padding(
              padding: const EdgeInsets.only(bottom: T.cardGap),
              child: NCard(
                onTap: () => LinkService.call(s.phone!),
                child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(s.phone!,
                          style: const TextStyle(
                              fontFamily: T.body, fontSize: 13.5, color: T.ink)),
                      const Icon(Icons.call, size: 16, color: T.teal),
                    ]),
              ),
            ),
          NCard(
            onTap: () => LinkService.openMap(
                name: s.name, lat: s.lat, lng: s.lng, placeUrl: s.url),
            child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Text('지도 앱에서 열기',
                      style: TextStyle(
                          fontFamily: T.body, fontSize: 13.5, color: T.ink)),
                  Icon(Icons.map_outlined, size: 16, color: T.teal),
                ]),
          ),
        ]),
      ),
    );
  }
}
