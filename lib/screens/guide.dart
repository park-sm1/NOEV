import 'package:flutter/material.dart';
import '../main.dart';
import '../models.dart';
import '../theme.dart';
import '../data/conditions.dart';
import '../logic/cards.dart';
import 'edit_pet.dart';
import 'allergy.dart';
import '../data/breed_allergy.dart';

/// 품종 가이드.
/// 감수를 통과하지 않은 항목은 상단에 경고를 띄운다.
/// 실제 출시에서는 ReviewStatus.approved 항목만 노출해야 한다.
class GuideScreen extends StatefulWidget {
  const GuideScreen({super.key});
  @override
  State<GuideScreen> createState() => _GuideScreenState();
}

class _GuideScreenState extends State<GuideScreen> {
  int? open;
  int tab = 0;

  static const vax = {
    Species.cat: [
      ['종합백신 (FVRCP)', '1', '생후 16주 미만은 8~12주 1차 후 3주 간격 3회. 16주 이상은 3~4주 간격 2회', '이후 1년마다'],
      ['광견병', '1', '생후 12주 이후', '매년 1회 · 법정 의무'],
      ['백혈병 (FeLV)', '0', '생후 8주 1차 후 3~4주 간격 2회', '외출·합사 시 권장'],
      ['복막염', '0', '일반적으로 권장되지 않음', '수의사 상담 후 결정'],
    ],
    Species.dog: [
      ['종합백신 (DHPPL)', '1', '생후 6~8주 1차 후 2~4주 간격 반복', '이후 1년마다'],
      ['광견병', '1', '생후 12주 이후', '매년 1회 · 법정 의무'],
      ['켄넬코프', '0', '종합백신 일정과 함께', '다른 개와 접촉 많으면 권장'],
      ['코로나 장염', '0', '종합백신 일정과 함께', '자견 시기 권장'],
      ['인플루엔자', '0', '기초 접종 후 매년', '호텔·미용 이용 잦으면 권장'],
    ],
  };

  Condition? _cond(String name) {
    for (final c in kConditions) {
      if (name.contains(c.key)) return c;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final p = store.pet!;
        final risks = PetLogic.risksOf(p);
        final breed = PetLogic.breedOf(p.species, p.breedName);

        final bp = breedAllergyOf(p.species, p.breedName);

        return Column(children: [
          // 상단 고정: 품종 정보
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(PetLogic.breedLabel(p), style: T.h2),
              const SizedBox(height: 4),
              Text(
                  breed != null
                      ? '${breed.traits} · 기대 수명 ${breed.lifespan}'
                      : '종 공통 정보',
                  style: T.sub),
              const SizedBox(height: 14),
              Row(children: [
                Expanded(child: _tabBtn(0, '건강')),
                const SizedBox(width: 8),
                Expanded(child: _tabBtn(1, '접종')),
                const SizedBox(width: 8),
                Expanded(child: _tabBtn(2, '관리')),
              ]),
            ]),
          ),
          const SizedBox(height: 14),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 28),
              children: [
                if (tab == 0) ..._health(context, p, breed, risks),
                if (tab == 1) ..._vaccine(p),
                if (tab == 2) ..._care(context, p, bp),
              ],
            ),
          ),
        ]);
      },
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
          color: on ? T.teal : Colors.transparent,
          borderRadius: BorderRadius.circular(T.radiusBtn),
          border: Border.all(color: on ? T.teal : T.rule2),
        ),
        child: Text(label,
            style: TextStyle(
                fontFamily: T.body,
                fontSize: 13.5,
                fontWeight: on ? FontWeight.w500 : FontWeight.w400,
                color: on ? Colors.white : T.soft)),
      ),
    );
  }

  // ══════ 건강 ══════
  List<Widget> _health(
      BuildContext context, Pet p, dynamic breed, List<Risk> risks) {
    if (risks.isEmpty) {
      return [
        NCard(
          dashed: true,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('품종을 알려주시면 그 품종이 주의할 것을 보여드릴 수 있어요',
                style: T.bodyS),
            const SizedBox(height: 11),
            NButton('품종 알려주기',
                secondary: true,
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const EditPetScreen()))),
          ]),
        ),
      ];
    }
    return [
      const NoticeBox(
        child: Text('아래 정보는 아직 수의사 검토를 받지 않았어요.',
            style: TextStyle(
                fontFamily: T.body,
                fontWeight: FontWeight.w400,
                fontSize: 13,
                height: 1.65,
                color: T.stampInk)),
      ),
      const SizedBox(height: 14),
      Text('자주 보고되는 건강 이슈', style: T.label),
      const SizedBox(height: 4),
      Text('눌러보면 진단 과정과 치료 방법을 볼 수 있어요', style: T.sub),
      const SizedBox(height: 9),
      ...risks.asMap().entries.map((e) => _riskCard(e.key, e.value)),
      if (breed != null) ...[
        const SizedBox(height: 14),
        InfoBox(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('병원에서 물어볼 것', style: T.label.copyWith(color: T.teal)),
            const SizedBox(height: 5),
            Text(breed.ask,
                style: const TextStyle(
                    fontFamily: T.body,
                    fontWeight: FontWeight.w400,
                    fontSize: 13.5,
                    height: 1.7,
                    color: T.deep)),
          ]),
        ),
        const SizedBox(height: 9),
        NButton('질문에 담기', secondary: true, onTap: () {
          store.addQuestion(breed.ask);
          ScaffoldMessenger.of(context)
              .showSnackBar(const SnackBar(content: Text('질문에 담았어요')));
        }),
      ],
      const SizedBox(height: 14),
      const Text('품종별로 보고되는 일반적인 경향이며 개별 진단을 대신하지 않습니다.',
          style: T.fine),
    ];
  }

  // ══════ 접종 ══════
  List<Widget> _vaccine(Pet p) => [
        NCard(
          dashed: true,
          child: Text('접종은 품종이 아니라 종과 나이가 정해요. 말티즈와 포메라니안이 다른 백신을 맞지는 않아요.',
              style: T.bodyS),
        ),
        const SizedBox(height: 14),
        ...vax[p.species]!.map((v) => Padding(
              padding: const EdgeInsets.only(bottom: T.cardGap),
              child: NCard(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                                child: Text(v[0],
                                    style: const TextStyle(
                                        fontFamily: T.body,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w500,
                                        color: T.ink))),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 7, vertical: 2),
                              decoration: BoxDecoration(
                                  color: v[1] == '1' ? T.stampWash : T.appBg,
                                  borderRadius: BorderRadius.circular(3)),
                              child: Text(v[1] == '1' ? '필수' : '선택',
                                  style: T.label.copyWith(
                                      color:
                                          v[1] == '1' ? T.stamp : T.faint)),
                            ),
                          ]),
                      const SizedBox(height: 8),
                      Text(v[2], style: T.bodyS),
                      const SizedBox(height: 4),
                      Text(v[3], style: T.sub),
                    ]),
              ),
            )),
        const SizedBox(height: 6),
        const Text('실제 일정은 아이의 건강 상태에 따라 달라질 수 있어요. 수의사와 정해 주세요.',
            style: T.fine),
      ];

  // ══════ 관리 ══════
  List<Widget> _care(BuildContext context, Pet p, dynamic bp) => [
        if (bp != null && bp.documented) ...[
          NCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('이 품종이 잘 겪는 피부 문제', style: T.label),
              const SizedBox(height: 8),
              Wrap(children: (bp.conditions as List<String>)
                  .map((c) => NTag(c))
                  .toList()),
              const SizedBox(height: 8),
              Text(bp.watch as String, style: T.bodyS),
            ]),
          ),
          const SizedBox(height: T.cardGap),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            decoration: const BoxDecoration(
              color: T.wash,
              border: Border(left: BorderSide(color: T.teal, width: 2)),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('관리 포인트', style: T.label.copyWith(color: T.teal)),
              const SizedBox(height: 4),
              Text(bp.care as String,
                  style: const TextStyle(
                      fontFamily: T.body,
                      fontWeight: FontWeight.w400,
                      fontSize: 13.5,
                      height: 1.7,
                      color: T.deep)),
            ]),
          ),
        ] else
          NCard(
            dashed: true,
            child: Text('이 품종에 특별히 보고된 피부 문제는 확인되지 않았어요. '
                '그렇다고 안 생기는 것은 아니니, 가려움이 반복되면 기록해 두세요.',
                style: T.bodyS),
          ),
        const SizedBox(height: 18),
        NCard(
          onTap: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const AllergyScreen())),
          child: Row(children: [
            Container(
              width: 34,
              height: 34,
              decoration:
                  const BoxDecoration(color: T.wash, shape: BoxShape.circle),
              child: const Icon(Icons.healing_outlined, size: 17, color: T.teal),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('알레르기와 음식',
                        style: TextStyle(
                            fontFamily: T.body, fontSize: 15, color: T.ink)),
                    const SizedBox(height: 2),
                    Text('조심할 재료와 주면 안 되는 음식', style: T.sub),
                  ]),
            ),
            const Icon(Icons.chevron_right, size: 18, color: T.faint),
          ]),
        ),
      ];

  Widget _riskCard(int i, Risk r) {
    final c = _cond(r.name);
    final isOpen = open == i;
    return Padding(
      padding: const EdgeInsets.only(bottom: T.cardGap),
      child: NCard(
        onTap: c == null ? null : () => setState(() => open = isOpen ? null : i),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              width: 19,
              height: 19,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                  shape: BoxShape.circle, border: Border.all(color: T.stamp)),
              child: Text('${i + 1}',
                  style: const TextStyle(
                      fontFamily: T.mono, fontSize: 10, color: T.stamp)),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(r.name,
                        style: const TextStyle(
                            fontFamily: T.body,
                            fontWeight: FontWeight.w500,
                            fontSize: 14.5,
                            color: T.ink)),
                    const SizedBox(height: 2),
                    Text(r.why, style: T.sub.copyWith(color: T.soft)),
                  ]),
            ),
            if (c != null)
              Text(isOpen ? '−' : '＋',
                  style: TextStyle(
                      fontFamily: T.mono,
                      fontSize: 13,
                      color: isOpen ? T.teal : T.faint)),
          ]),
          if (c != null && isOpen)
            Container(
              margin: const EdgeInsets.only(top: 11),
              padding: const EdgeInsets.fromLTRB(13, 11, 13, 11),
              decoration: const BoxDecoration(
                color: T.appBg,
                border: Border(left: BorderSide(color: T.rule2, width: 2)),
              ),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _dt('진단 과정'),
                    Text(c.dx, style: T.bodyS),
                    const SizedBox(height: 9),
                    _dt('치료 경로'),
                    Text(c.tx, style: T.bodyS),
                    const SizedBox(height: 9),
                    _dt('비용'),
                    Text(c.fee, style: T.bodyS.copyWith(color: T.stamp)),
                  ]),
            ),
        ]),
      ),
    );
  }

  Widget _dt(String s) => Padding(
        padding: const EdgeInsets.only(bottom: 3),
        child: Text(s, style: T.label.copyWith(color: T.teal)),
      );
}
