import 'package:flutter/material.dart';
import '../main.dart';
import '../models.dart';
import '../theme.dart';
import '../data/allergy.dart';

/// 접종 후 관찰.
///
/// 이 화면이 존재하는 이유:
/// 접종 후에 생긴 변화를 그때 기록해 두지 않으면, 몇 달 뒤 증상이 이어질 때
/// 원인을 되짚을 수 없다. 실제로 접종 후 시작된 피부 문제로 오래 고생하는
/// 사례가 있다. 앱은 원인을 판단하지 않지만, 시기를 남겨 수의사가
/// 판단할 수 있게 돕는다.
class VaccineWatchScreen extends StatefulWidget {
  final VaccineRecord vaccine;
  const VaccineWatchScreen({super.key, required this.vaccine});
  @override
  State<VaccineWatchScreen> createState() => _VaccineWatchScreenState();
}

class _VaccineWatchScreenState extends State<VaccineWatchScreen> {
  final selected = <String>{};
  final other = TextEditingController();

  @override
  void dispose() {
    other.dispose();
    super.dispose();
  }

  /// 가벼운 반응과 응급 신호를 나눠서 보여준다.
  static const mild = [
    '평소보다 처져 있다',
    '접종 부위를 신경 쓴다',
    '식욕이 조금 줄었다',
    '미열이 있는 것 같다',
  ];

  @override
  Widget build(BuildContext context) {
    final v = widget.vaccine;
    final hours = DateTime.now().difference(v.at).inHours;
    final mins = DateTime.now().difference(v.at).inMinutes;

    return Scaffold(
      backgroundColor: T.appBg,
      appBar: AppBar(
        backgroundColor: T.appBg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: T.soft, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const KoText('접종 후 관찰',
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
          NCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              KoText(v.name,
                  style: const TextStyle(
                      fontFamily: T.body,
                      fontSize: 17,
                      fontWeight: FontWeight.w500,
                      color: T.ink)),
              const SizedBox(height: 4),
              KoText('${v.clinic} · ${v.at.month}월 ${v.at.day}일', style: T.sub),
              const SizedBox(height: 8),
              KoText(
                  mins < 60
                      ? '접종 후 $mins분 지났어요'
                      : '접종 후 $hours시간 지났어요',
                  style: T.label.copyWith(color: T.teal)),
            ]),
          ),

          // ── 응급 신호 ──
          const SizedBox(height: T.cardGap),
          NoticeBox(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const KoText('아래 신호가 보이면 바로 병원에 연락하세요',
                  style: TextStyle(
                      fontFamily: T.body,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: T.stampInk)),
              const SizedBox(height: 8),
              ...AllergyData.vaccineEmergency.map((s) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: KoText('· $s',
                        style: const TextStyle(
                            fontFamily: T.body,
                            fontWeight: FontWeight.w400,
                            fontSize: 15,
                            height: 1.6,
                            color: T.stampInk)),
                  )),
              const SizedBox(height: 6),
              const KoText(
                  '급성 반응은 가볍게 시작해도 빠르게 나빠질 수 있어서, 지켜보지 말고 바로 연락하는 편이 안전합니다.',
                  style: TextStyle(
                      fontFamily: T.body,
                      fontWeight: FontWeight.w400,
                      fontSize: 15,
                      height: 1.6,
                      color: T.stampInk)),
            ]),
          ),

          // ── 관찰 구간 ──
          const SizedBox(height: 20),
          KoText('언제까지 지켜보나요', style: T.label),
          const SizedBox(height: 8),
          ...AllergyData.vaccineWatch.map((w) => Padding(
                padding: const EdgeInsets.only(bottom: T.cardGap),
                child: NCard(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        KoText(w[0],
                            style: const TextStyle(
                                fontFamily: T.body,
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: T.ink)),
                        const SizedBox(height: 4),
                        KoText(w[1], style: T.bodyS),
                      ]),
                ),
              )),

          // ── 기록 ──
          const SizedBox(height: 20),
          KoText('지금 보이는 변화가 있나요', style: T.label),
          const SizedBox(height: 4),
          KoText('없으면 아래 "이상 없음"을 눌러주세요', style: T.sub),
          const SizedBox(height: 10),
          Wrap(
            children: [
              ...mild.map((m) => NPill(m,
                  on: selected.contains(m),
                  onTap: () => setState(() => selected.contains(m)
                      ? selected.remove(m)
                      : selected.add(m)))),
              ...AllergyData.vaccineEmergency.take(3).map((m) => NPill(m,
                  on: selected.contains(m),
                  onTap: () => setState(() => selected.contains(m)
                      ? selected.remove(m)
                      : selected.add(m)))),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            controller: other,
            style: T.bodyM,
            decoration: InputDecoration(
              hintText: '그 밖에 눈에 띄는 점',
              hintStyle: T.sub,
              filled: true,
              fillColor: T.appBg,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 13, vertical: 13),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(T.radiusBtn),
                  borderSide: const BorderSide(color: T.rule2)),
              enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(T.radiusBtn),
                  borderSide: const BorderSide(color: T.rule2)),
            ),
          ),
          const SizedBox(height: 14),
          NButton('변화 기록하기',
              onTap: selected.isEmpty && other.text.trim().isEmpty
                  ? null
                  : _saveReaction),
          const SizedBox(height: 9),
          NButton('이상 없음 · 관찰 마치기', secondary: true, onTap: () {
            store.updateVaccine(v.id, watchDone: true);
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: KoText('관찰을 마쳤어요')));
          }),
          const SizedBox(height: 14),
          const NCard(
            dashed: true,
            child: KoText(
                '접종 후 며칠이 지나 가려움이나 피부 변화가 나타나는 경우도 있어요. '
                '지금 이상이 없어도, 나중에 변화가 보이면 기록 화면에서 남겨주세요. '
                '접종 날짜와 함께 남아 있으면 수의사가 시기를 되짚기 쉬워집니다.',
                style: T.sub),
          ),
        ],
      ),
    );
  }

  void _saveReaction() {
    final v = widget.vaccine;
    final text = [
      ...selected,
      if (other.text.trim().isNotEmpty) other.text.trim(),
    ].join(', ');

    store.updateVaccine(v.id, reaction: text, watchDone: true);
    // 기록 타임라인에도 남긴다
    store.addLog(LogType.symptom, text: '접종 후 반응 · $text (${v.name})');
    // 알레르기 항목으로도 등록해 진료 준비 카드에 뜨게 한다
    store.addAllergy(AllergyRecord(
      id: store.uid(),
      trigger: v.name,
      kind: '접종',
      noticedAt: DateTime.now(),
      symptom: text,
      note: '${v.clinic}에서 접종 · ${v.product ?? '제품 미기록'}',
    ));
    store.addQuestion(
        '${v.at.month}월 ${v.at.day}일 ${v.name} 접종 후 "$text" 증상이 있었는데, '
        '접종과 관련이 있을까요? 다음 접종 때 주의할 점이 있나요?');

    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: KoText('기록했어요. 진료 준비 카드에 질문으로 담았어요')));
  }
}
