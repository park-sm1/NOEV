import 'package:flutter/material.dart';
import '../main.dart';
import '../models.dart';
import '../theme.dart';
import '../config.dart';
import '../logic/cards.dart';
import '../services/clinic_service.dart';
import '../services/location_service.dart';
import 'place_map.dart';
import '../services/link_service.dart';
import '../widgets/logo.dart';

/// 작별 안내.
///
/// 이 화면을 보는 분은 방금 아이를 떠나보냈을 수 있습니다.
/// 그래서 이 화면에는 다음을 두지 않습니다.
///   · 업체 추천이나 순위
///   · 서두르게 만드는 문구
///   · 비용을 앞세운 안내
///
/// 대신 법으로 정해진 절차와, 몰라서 나중에 곤란해지는 것들을 담습니다.
/// 특히 동물등록이 되어 있으면 30일 안에 말소신고를 해야 하는데,
/// 이걸 모르고 지나쳐 과태료를 무는 경우가 많습니다.
class FarewellScreen extends StatefulWidget {
  const FarewellScreen({super.key});
  @override
  State<FarewellScreen> createState() => _FarewellScreenState();
}

class _FarewellScreenState extends State<FarewellScreen> {
  int tab = 0;
  bool? located;
  bool loading = false;
  List<Clinic> places = [];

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
      keyword: '동물장묘업 반려동물 장례식장',
      lat: located == true ? null : 35.1796,
      lng: located == true ? null : 129.0756,
    );
    if (!mounted) return;
    setState(() {
      places = list;
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = store.pet;
    return Scaffold(
      backgroundColor: T.appBg,
      appBar: AppBar(
        backgroundColor: T.appBg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: T.ink, size: 24),
          onPressed: () => Navigator.pop(context),
        ),
        title: const KoText('작별 안내',
            style: TextStyle(
                fontFamily: T.body,
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: T.ink)),
        titleSpacing: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          // 인사
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: T.card,
              borderRadius: BorderRadius.circular(T.radiusCard),
            ),
            child: Column(children: [
              PetMark(
                  height: 48,
                  dog: p?.species == Species.dog,
                  color: T.faint,
                  eye: T.card),
              const SizedBox(height: 14),
              KoText(
                  p == null
                      ? '많이 힘드시겠습니다.'
                      : '${p.name}와 함께한 시간이 있었습니다.',
                  style: T.h2,
                  textAlign: TextAlign.center),
              const SizedBox(height: 8),
              KoText(
                  '서두르지 않으셔도 됩니다. 오늘 안에 다 하지 않아도 괜찮아요. '
                  '다만 알아두시면 나중에 곤란하지 않을 것들을 정리해 두었습니다.',
                  style: T.bodyS,
                  textAlign: TextAlign.center),
            ]),
          ),

          const SizedBox(height: 18),
          Row(children: [
            Expanded(child: _tabBtn(0, '지금')),
            const SizedBox(width: 8),
            Expanded(child: _tabBtn(1, '장례')),
            const SizedBox(width: 8),
            Expanded(child: _tabBtn(2, '신고')),
            const SizedBox(width: 8),
            Expanded(child: _tabBtn(3, '이후')),
          ]),
          const SizedBox(height: 16),

          if (tab == 0) ..._now(),
          if (tab == 1) ..._funeral(),
          if (tab == 2) ..._report(p),
          if (tab == 3) ..._after(p),
        ],
      ),
    );
  }

  Widget _tabBtn(int i, String label) {
    final on = tab == i;
    return InkWell(
      onTap: () => setState(() => tab = i),
      borderRadius: BorderRadius.circular(T.radiusBtn),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: on ? T.soft : Colors.transparent,
          borderRadius: BorderRadius.circular(T.radiusBtn),
          border: Border.all(color: on ? T.soft : T.rule2),
        ),
        child: KoText(label,
            style: TextStyle(
                fontFamily: T.body,
                fontSize: 15,
                fontWeight: on ? FontWeight.w500 : FontWeight.w400,
                color: on ? Colors.white : T.soft)),
      ),
    );
  }

  // ══════ 지금 ══════
  List<Widget> _now() => [
        NCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            KoText('지금 해두시면 좋은 것', style: T.label),
            const SizedBox(height: 10),
            _line('편안한 자리를 만들어 주세요',
                '평소 쓰던 담요나 방석 위에 눕혀 주세요. 눈이 감기지 않았다면 손으로 살며시 감겨 주셔도 됩니다.'),
            _line('시원하고 건조한 곳에 두세요',
                '계절에 따라 다르지만 12시간이 지나면 상태 변화가 빨라집니다. 직사광선과 난방을 피해 주세요.'),
            _line('인사할 시간을 가지세요',
                '가족이 모두 인사할 시간이 필요하다면, 그 시간을 먼저 가지셔도 됩니다.'),
            _line('사진을 남기고 싶다면 지금',
                '나중에 후회하시는 분들이 많습니다. 발 도장이나 털 한 줌을 남기는 분들도 있습니다.'),
          ]),
        ),
        const SizedBox(height: T.cardGap),
        NCard(
          dashed: true,
          child: KoText(
              '병원에서 임종을 맞았다면 병원에 잠시 맡아두실 수 있는지 물어보셔도 됩니다. '
              '마음이 정리될 때까지 시간이 필요하실 수 있습니다.',
              style: T.sub),
        ),
      ];

  // ══════ 장례 ══════
  List<Widget> _funeral() => [
        NCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            KoText('법으로 정해진 방법은 세 가지입니다', style: T.label),
            const SizedBox(height: 4),
            KoText('무엇이 옳다고 말씀드리지 않겠습니다. 선택은 보호자의 몫입니다.',
                style: T.sub),
            const SizedBox(height: 12),
            _way('1', '동물장묘업 등록 시설',
                '화장, 건조장, 수분해장으로 처리합니다. 장례확인서를 받을 수 있어 이후 신고에 쓰입니다. 반드시 등록된 시설인지 확인하세요.'),
            _way('2', '동물병원에 위탁',
                '병원에서 의료폐기물로 처리합니다. 임종을 병원에서 맞았다면 그 자리에서 상의하실 수 있습니다.'),
            _way('3', '생활폐기물 종량제 봉투',
                '법으로 허용된 방법입니다. 정서적으로 받아들이기 어려워하시는 분이 많지만, 불법이 아니라는 점은 알고 계셔야 합니다.'),
          ]),
        ),
        const SizedBox(height: T.cardGap),
        NoticeBox(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const KoText('마당이나 산에 묻는 것은 법으로 금지되어 있습니다',
                style: TextStyle(
                    fontFamily: T.body,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: T.stampInk)),
            const SizedBox(height: 6),
            const KoText(
                '내 땅이라도 마찬가지입니다. 사체를 아무 곳에나 두면 경범죄로 범칙금이나 과태료가 부과될 수 있습니다. '
                '무허가 업체를 이용하면 장례확인서를 받지 못해 이후 신고에도 어려움이 생깁니다.',
                style: TextStyle(
                    fontFamily: T.body,
                    fontWeight: FontWeight.w400,
                    fontSize: 15,
                    height: 1.65,
                    color: T.stampInk)),
          ]),
        ),
        const SizedBox(height: 18),
        KoText('등록된 업체인지 꼭 확인하세요', style: T.label),
        const SizedBox(height: 8),
        NCard(
          onTap: () => LinkService.openUrl('https://www.animal.go.kr'),
          child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const KoText('국가동물보호정보시스템에서 확인',
                            style: TextStyle(
                                fontFamily: T.body,
                                fontSize: 16,
                                color: T.ink)),
                        const SizedBox(height: 3),
                        KoText('업체정보 → 동물장묘업에서 등록 현황을 볼 수 있어요',
                            style: T.sub),
                      ]),
                ),
                const Icon(Icons.arrow_outward, size: 16, color: T.teal),
              ]),
        ),

        if (Config.hasKakaoKey) ...[
        const SizedBox(height: 18),
        KoText('근처 장례식장', style: T.label),
        const SizedBox(height: 8),
        if (located == null && !loading)
          NCard(
            dashed: true,
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  KoText('위치를 알려주시면 가까운 곳부터 찾아드릴게요', style: T.bodyS),
                  const SizedBox(height: 10),
                  NButton('위치 허용하고 찾기', onTap: () => _load()),
                  const SizedBox(height: 8),
                  NButton('지역으로 찾기',
                      secondary: true, onTap: () => _load(useLocation: false)),
                ]),
          )
        else if (loading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 30),
            child: Center(child: CircularProgressIndicator(color: T.teal)),
          )
        else ...[
          if (!Config.hasKakaoKey || ClinicService.usedFallback)
            Padding(
              padding: const EdgeInsets.only(bottom: T.cardGap),
              child: NCard(
                dashed: true,
                child: KoText(
                    Config.hasKakaoKey
                        ? '정보를 불러오지 못했어요. 위 시스템에서 직접 확인해 주세요.'
                        : '지도 연동 전이라 예시로 보여드리고 있어요. 실제 업체는 위 시스템에서 확인해 주세요.',
                    style: T.sub),
              ),
            ),
          if (!ClinicService.usedFallback && places.isNotEmpty) ...[
            PlaceMap(places: places, height: 220, onTap: _sheet),
            const SizedBox(height: 12),
          ],
          ...places.map((s) => Padding(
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
                                child: KoText(s.name,
                                    style: const TextStyle(
                                        fontFamily: T.body,
                                        fontSize: 16,
                                        color: T.ink)),
                              ),
                              KoText(
                                  located == true
                                      ? '${s.distanceKm.toStringAsFixed(1)}km'
                                      : '지역 내',
                                  style: T.label),
                            ]),
                        if (s.address.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          KoText(s.address,
                              style: T.sub,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis),
                        ],
                      ]),
                ),
              )),
        ],

        ],

        const SizedBox(height: 16),
        NCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            KoText('업체에 물어보실 것', style: T.label),
            const SizedBox(height: 8),
            const KoText('· 동물장묘업 등록 업체가 맞는지', style: T.bodyS),
            const SizedBox(height: 4),
            const KoText('· 개별 화장인지, 여러 마리를 함께 하는지', style: T.bodyS),
            const SizedBox(height: 4),
            const KoText('· 화장하는 모습을 볼 수 있는지', style: T.bodyS),
            const SizedBox(height: 4),
            const KoText('· 전체 비용에 무엇까지 포함되는지', style: T.bodyS),
            const SizedBox(height: 4),
            const KoText('· 장례확인서를 발급해 주는지', style: T.bodyS),
          ]),
        ),
        const SizedBox(height: 10),
        const KoText(
            '비용은 아이의 체중과 지역, 장례 방식에 따라 크게 다릅니다. NOEV는 업체를 추천하거나 비용을 안내하지 않으며, '
            '반드시 여러 곳에 직접 문의해 확인하세요. 일부 지자체는 장례 비용을 지원하는 사업을 운영하니 거주지 시·군·구청에도 문의해 보세요.',
            style: T.fine),
      ];

  // ══════ 신고 ══════
  List<Widget> _report(Pet? p) => [
        NoticeBox(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const KoText('동물등록을 하셨다면 30일 안에 말소신고를 해야 합니다',
                style: TextStyle(
                    fontFamily: T.body,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: T.stampInk)),
            const SizedBox(height: 6),
            const KoText(
                '기한 안에 신고하지 않으면 50만원 이하의 과태료가 부과될 수 있습니다. '
                '슬픔 속에서 놓치기 쉬운 부분이라 미리 알려드립니다.',
                style: TextStyle(
                    fontFamily: T.body,
                    fontWeight: FontWeight.w400,
                    fontSize: 15,
                    height: 1.65,
                    color: T.stampInk)),
          ]),
        ),
        if (p != null && p.memorialAt != null) ...[
          const SizedBox(height: T.cardGap),
          NCard(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  KoText('신고 기한', style: T.label),
                  const SizedBox(height: 5),
                  Builder(builder: (context) {
                    final due = p.memorialAt!.add(const Duration(days: 30));
                    final left = due.difference(DateTime.now()).inDays;
                    return KoText(
                        '${due.year}.${due.month}.${due.day}까지'
                        '${left >= 0 ? ' · $left일 남았어요' : ' · 기한이 지났어요'}',
                        style: TextStyle(
                            fontFamily: T.body,
                            fontSize: 17,
                            color: left < 7 ? T.stamp : T.ink));
                  }),
                ]),
          ),
        ],
        const SizedBox(height: 18),
        KoText('이렇게 하시면 됩니다', style: T.label),
        const SizedBox(height: 8),
        NCard(
          onTap: () => LinkService.openUrl('https://www.animal.go.kr'),
          child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const KoText('온라인으로 신고하기',
                            style: TextStyle(
                                fontFamily: T.body,
                                fontSize: 16,
                                color: T.ink)),
                        const SizedBox(height: 3),
                        KoText('국가동물보호정보시스템 → 등록동물 정보 변경', style: T.sub),
                      ]),
                ),
                const Icon(Icons.arrow_outward, size: 16, color: T.teal),
              ]),
        ),
        const SizedBox(height: T.cardGap),
        NCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const KoText('시·군·구청에 직접 방문해서도 가능합니다',
                style: TextStyle(
                    fontFamily: T.body, fontSize: 16, color: T.ink)),
            const SizedBox(height: 8),
            KoText('필요한 것', style: T.label),
            const SizedBox(height: 5),
            const KoText('· 동물등록 변경신고서', style: T.bodyS),
            const SizedBox(height: 3),
            const KoText('· 동물등록증', style: T.bodyS),
            const SizedBox(height: 3),
            const KoText('· 폐사 증명 서류 — 장례식장 장례확인서 또는 동물병원 사망확인서',
                style: T.bodyS),
          ]),
        ),
        const SizedBox(height: T.cardGap),
        NCard(
          dashed: true,
          child: KoText(
              '신고하지 않으면 행정 기록에는 아이가 계속 살아 있는 것으로 남습니다. '
              '번거로운 절차처럼 느껴지지만, 이별을 마무리하는 과정의 하나로 생각해 주시면 좋겠습니다.',
              style: T.sub),
        ),
      ];

  // ══════ 이후 ══════
  List<Widget> _after(Pet? p) => [
        NCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            KoText('마음에 대해', style: T.label),
            const SizedBox(height: 10),
            KoText(
                '반려동물을 떠나보낸 뒤 오는 슬픔은 가족을 잃은 것과 같습니다. '
                '식욕이 없거나, 잠을 못 자거나, 아무 일도 손에 잡히지 않는 것은 이상한 일이 아닙니다.',
                style: T.bodyS),
            const SizedBox(height: 10),
            KoText(
                '"고작 동물인데"라는 말에 상처받지 않으셔도 됩니다. '
                '그 시간과 관계는 보호자만 아는 것입니다.',
                style: T.bodyS),
            const SizedBox(height: 10),
            KoText(
                '슬픔이 오래 이어지거나 일상이 어려울 정도라면, 혼자 견디지 마시고 '
                '주변 사람이나 전문가의 도움을 받아 보시는 것도 좋습니다.',
                style: T.bodyS),
          ]),
        ),
        const SizedBox(height: T.cardGap),
        NCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            KoText('남겨둔 물건에 대해', style: T.label),
            const SizedBox(height: 8),
            const KoText('· 급하게 정리하지 않으셔도 됩니다', style: T.bodyS),
            const SizedBox(height: 4),
            const KoText('· 남은 사료나 약은 유기동물 보호소에서 받는 경우가 있습니다',
                style: T.bodyS),
            const SizedBox(height: 4),
            const KoText('· 준비가 되었을 때 하시면 됩니다', style: T.bodyS),
          ]),
        ),
        if (p != null) ...[
          const SizedBox(height: T.cardGap),
          NCard(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  KoText('${p.name}의 기록', style: T.label),
                  const SizedBox(height: 7),
                  KoText(
                      '앱에 남긴 기록은 지우지 않고 그대로 보관됩니다. '
                      '보고 싶을 때 언제든 열어보실 수 있고, 파일로 내보내 간직하실 수도 있습니다.',
                      style: T.bodyS),
                  const SizedBox(height: 10),
                  NButton('기록 내보내기', secondary: true, onTap: () async {
                    final msg =
                        await LinkService.shareExport(store.exportText(), p.name);
                    if (!mounted || msg.isEmpty) return;
                    ScaffoldMessenger.of(context)
                        .showSnackBar(SnackBar(content: KoText(msg)));
                  }),
                ]),
          ),
        ],
        const SizedBox(height: 14),
        const KoText(
            '이 화면의 절차 안내는 동물보호법과 관련 제도에 근거한 일반 정보입니다. '
            '지역과 상황에 따라 다를 수 있으니 자세한 사항은 거주지 시·군·구청에 확인해 주세요.',
            style: T.fine),
      ];

  Widget _line(String title, String body) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          KoText(title,
              style: const TextStyle(
                  fontFamily: T.body,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: T.ink)),
          const SizedBox(height: 4),
          KoText(body, style: T.bodyS),
        ]),
      );

  Widget _way(String n, String title, String body) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 20,
            height: 20,
            alignment: Alignment.center,
            decoration: BoxDecoration(
                shape: BoxShape.circle, border: Border.all(color: T.soft)),
            child: KoText(n,
                style: const TextStyle(
                    fontFamily: T.mono, fontSize: 14, color: T.soft)),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              KoText(title,
                  style: const TextStyle(
                      fontFamily: T.body,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: T.ink)),
              const SizedBox(height: 4),
              KoText(body, style: T.bodyS),
            ]),
          ),
        ]),
      );

  void _sheet(Clinic s) {
    showModalBottomSheet(
      context: context,
      backgroundColor: T.appBg,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(18),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          KoText(s.name, style: T.h2),
          const SizedBox(height: 6),
          KoText(s.address, style: T.sub, textAlign: TextAlign.center),
          const SizedBox(height: 14),
          NCard(
            dashed: true,
            child: KoText('연락 전에 동물장묘업 등록 업체가 맞는지 확인해 주세요.',
                style: T.sub),
          ),
          const SizedBox(height: T.cardGap),
          if (s.phone != null)
            Padding(
              padding: const EdgeInsets.only(bottom: T.cardGap),
              child: NCard(
                onTap: () => LinkService.call(s.phone!),
                child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      KoText(s.phone!,
                          style: const TextStyle(
                              fontFamily: T.body, fontSize: 16, color: T.ink)),
                      const Icon(Icons.call, size: 16, color: T.soft),
                    ]),
              ),
            ),
          NCard(
            onTap: () => LinkService.openMap(
                name: s.name, lat: s.lat, lng: s.lng, placeUrl: s.url),
            child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  KoText('지도 앱에서 열기',
                      style: TextStyle(
                          fontFamily: T.body, fontSize: 16, color: T.ink)),
                  Icon(Icons.map_outlined, size: 16, color: T.soft),
                ]),
          ),
        ]),
      ),
    );
  }
}
