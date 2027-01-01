import 'package:flutter/material.dart';
import '../main.dart';
import '../models.dart';
import '../config.dart';
import '../theme.dart';
import '../logic/cards.dart';
import '../data/allergy.dart';
import '../data/breed_allergy.dart';
import '../data/food.dart';
import '../services/link_service.dart';

/// 알레르기와 식이 안전.
///
/// 처음 반려동물을 키우는 보호자가 다른 곳을 찾아보지 않아도 되도록
/// 우리 아이 품종에서 무엇을 조심해야 하는지, 증상이 보이면 어떻게 기록하고
/// 병원에서 무엇을 말해야 하는지, 사료를 바꾼다면 어떤 방향인지를 한곳에 모았다.
///
/// 앱은 알레르기를 진단하지 않는다. 검사 키트도 제공하지 않는다.
/// 대신 관찰과 기록을 돕고, 그 기록을 수의사에게 전달할 수 있게 한다.
class AllergyScreen extends StatefulWidget {
  const AllergyScreen({super.key});
  @override
  State<AllergyScreen> createState() => _AllergyScreenState();
}

class _AllergyScreenState extends State<AllergyScreen> {
  int tab = 0;
  int openAllergen = -1;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final p = store.pet!;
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
            title: const KoText('알레르기와 음식',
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
              Row(children: [
                Expanded(child: _tabBtn(0, '우리 아이')),
                const SizedBox(width: 8),
                Expanded(child: _tabBtn(1, '흔한 원인')),
                const SizedBox(width: 8),
                Expanded(child: _tabBtn(2, '금지 음식')),
              ]),
              const SizedBox(height: 16),
              if (tab == 0) ..._mine(p),
              if (tab == 1) ..._common(p),
              if (tab == 2) ..._toxic(p),
            ],
          ),
        );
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
        child: KoText(label,
            style: TextStyle(
                fontFamily: T.body,
                fontSize: 15,
                fontWeight: on ? FontWeight.w500 : FontWeight.w400,
                color: on ? Colors.white : T.soft)),
      ),
    );
  }

  // ══════════ 탭 1 · 우리 아이 ══════════
  List<Widget> _mine(Pet p) {
    final bp = breedAllergyOf(p.species, p.breedName);
    final active = store.activeAllergies;

    return [
      // 품종별 소인
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
            color: T.deep, borderRadius: BorderRadius.circular(T.radiusCard)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          KoText('${PetLogic.breedLabel(p)}가 잘 겪는 피부 문제',
              style: T.label.copyWith(color: T.onInkSoft)),
          const SizedBox(height: 8),
          if (bp == null)
            const KoText('품종을 알려주시면 그 품종이 잘 겪는 문제를 보여드릴 수 있어요',
                style: TextStyle(
                    fontFamily: T.disp, fontSize: 17, color: T.onInk))
          else if (!bp.documented)
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const KoText('알려진 게 확인되지 않았어요',
                  style: TextStyle(
                      fontFamily: T.disp,
                      fontSize: 17,
                      color: T.onInk)),
              const SizedBox(height: 8),
              KoText(bp.care,
                  style: const TextStyle(
                      fontFamily: T.body,
                      fontWeight: FontWeight.w400,
                      fontSize: 15,
                      height: 1.65,
                      color: T.onInkSoft)),
            ])
          else
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Wrap(
                children: bp.conditions
                    .map((c) => Container(
                          margin: const EdgeInsets.only(right: 5, bottom: 5),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 9, vertical: 4),
                          decoration: BoxDecoration(
                              color: const Color(0x33FFFFFF),
                              borderRadius: BorderRadius.circular(3)),
                          child: KoText(c,
                              style: const TextStyle(
                                  fontFamily: T.body,
                                  fontSize: 15,
                                  color: T.onInk)),
                        ))
                    .toList(),
              ),
              const SizedBox(height: 10),
              KoText('이런 모습이 보이면',
                  style: T.label.copyWith(color: T.onInkSoft)),
              const SizedBox(height: 4),
              KoText(bp.watch,
                  style: const TextStyle(
                      fontFamily: T.body,
                      fontWeight: FontWeight.w400,
                      fontSize: 15,
                      height: 1.65,
                      color: T.onInk)),
              const SizedBox(height: 10),
              KoText('관리 포인트',
                  style: T.label.copyWith(color: T.onInkSoft)),
              const SizedBox(height: 4),
              KoText(bp.care,
                  style: const TextStyle(
                      fontFamily: T.body,
                      fontWeight: FontWeight.w400,
                      fontSize: 15,
                      height: 1.65,
                      color: T.onInkSoft)),
            ]),
        ]),
      ),

      // 자료의 한계를 화면에 그대로 밝힌다
      const SizedBox(height: T.cardGap),
      NCard(
        dashed: true,
        child: KoText(
            '품종별로 잘 겪는 문제를 $documentedBreedCount / $totalBreedCount 종에 정리해 뒀어요. '
            '해당된다고 반드시 생기는 것도 아니고, 아니라고 안 생기는 것도 아니에요. '
            '가려움이 반복될 때 "체질일 수 있겠다"고 빨리 떠올리는 데 쓰는 정보입니다. '
            '아직 수의사 감수를 받지 않았습니다.',
            style: T.fine),
      ),

      // 등록된 알레르기
      const SizedBox(height: 20),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        KoText('등록된 알레르기 ${active.length}', style: T.label),
        InkWell(
          onTap: _addSheet,
          child: KoText('추가', style: T.label.copyWith(color: T.teal)),
        ),
      ]),
      const SizedBox(height: 8),
      if (active.isEmpty)
        NCard(
          dashed: true,
          child: KoText(
              '아직 등록된 알레르기가 없어요. 의심되는 게 생기면 바로 남겨두세요. '
              '진료 준비 카드에 함께 담겨서 어느 병원에서든 보여드릴 수 있어요.',
              style: T.sub),
        )
      else
        ...active.map(_allergyCard),

      // 의심 신호
      const SizedBox(height: 20),
      KoText('이런 신호가 보이면', style: T.label),
      const SizedBox(height: 8),
      ...AllergyData.suspectSigns.map((s) => Padding(
            padding: const EdgeInsets.only(bottom: T.cardGap),
            child: NCard(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    KoText(s[0],
                        style: const TextStyle(
                            fontFamily: T.body,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: T.ink)),
                    const SizedBox(height: 4),
                    KoText(s[1], style: T.bodyS),
                  ]),
            ),
          )),

      // 무엇을 해야 하나
      const SizedBox(height: 20),
      KoText('증상이 보이면 이 순서로', style: T.label),
      const SizedBox(height: 8),
      _step(1, '지금 먹는 것을 전부 적어두세요',
          '사료 이름이 아니라 성분표에 적힌 고기 종류를 적으세요. 간식, 영양제, 치약에 들어간 맛까지 포함해요. 원인은 대부분 고기 단백질이라 재료 단위로 봐야 합니다.'),
      _step(2, '증상을 사진과 함께 기록하세요',
          '어느 부위를 언제부터 긁는지, 하루 몇 번인지 남깁니다. 기록 화면에서 사진을 함께 붙일 수 있어요.'),
      _step(3, '임의로 사료를 바꾸지 마세요',
          '병원에 가기 전에 바꾸면 무엇이 원인이었는지 알 수 없게 됩니다. 진단이 오히려 늦어져요.'),
      _step(4, '병원에서 이렇게 말하세요',
          '"언제부터, 어느 부위를, 무엇을 먹은 뒤에" 세 가지를 전하면 가장 도움이 됩니다. 진료 준비 카드에 정리해 드릴게요.'),

      const SizedBox(height: 14),
      NButton('병원에서 물어볼 질문 담기', secondary: true, onTap: () {
        for (final q in AllergyData.vetQuestions) {
          store.addQuestion('[알레르기] $q');
        }
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: KoText('질문 ${AllergyData.vetQuestions.length}개를 담았어요')));
      }),

      // 진단 과정
      const SizedBox(height: 20),
      KoText('병원에서는 어떻게 확인하나요', style: T.label),
      const SizedBox(height: 8),
      NCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          KoText('먹는 걸 하나씩 빼보는 방법',
              style: const TextStyle(
                  fontFamily: T.body,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: T.ink)),
          const SizedBox(height: 6),
          KoText(
              '원인을 찾는 가장 확실한 방법이에요. 알레르기가 잘 안 생기는 사료로 바꿔서 '
              '가려움이 없어지는지 지켜본 다음, 의심되는 음식을 하나씩 다시 먹여보며 반응을 봅니다.\n\n'
              '몇 달이 걸리고, 중간에 다른 걸 하나라도 먹으면 처음부터 다시 해야 해요. '
              '그래서 그동안은 간식과 영양제까지 끊어야 하는 경우가 많습니다.\n\n'
              '가려운 곳에 균이 같이 생겼으면 그것부터 치료해야 해서, 순서는 수의사가 정합니다.',
              style: T.bodyS),
        ]),
      ),
      const SizedBox(height: 14),
      const NCard(
        dashed: true,
        child: KoText(
            'NOEV는 알레르기 검사를 하지 않고 진단하지도 않아요. '
            '기록을 정리해 수의사가 판단하기 쉽게 돕는 역할만 합니다. '
            '증상이 있다면 반드시 진료를 받으세요.',
            style: T.fine),
      ),
    ];
  }

  Widget _step(int n, String title, String body) => Padding(
        padding: const EdgeInsets.only(bottom: T.cardGap),
        child: NCard(
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              width: 21,
              height: 21,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                  color: T.teal, shape: BoxShape.circle),
              child: KoText('$n',
                  style: const TextStyle(
                      fontFamily: T.mono, fontSize: 14, color: Colors.white)),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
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
        ),
      );

  Widget _allergyCard(AllergyRecord a) {
    final confirmed = a.status == AllergyStatus.confirmed;
    return Padding(
      padding: const EdgeInsets.only(bottom: T.cardGap),
      child: NCard(
        bg: confirmed ? T.stampWash : null,
        border: confirmed ? T.stamp : null,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(
              child: KoText('${a.trigger}  ',
                  style: TextStyle(
                      fontFamily: T.body,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: confirmed ? T.stampInk : T.ink)),
            ),
            NTag(a.kind),
            NTag(confirmed ? '수의사 확인' : '의심'),
          ]),
          if (a.symptom != null) ...[
            const SizedBox(height: 5),
            KoText(a.symptom!, style: T.bodyS),
          ],
          if (a.note != null) ...[
            const SizedBox(height: 3),
            KoText(a.note!, style: T.sub),
          ],
          const SizedBox(height: 8),
          Row(children: [
            if (!confirmed)
              InkWell(
                onTap: () =>
                    store.updateAllergyStatus(a.id, AllergyStatus.confirmed),
                child: KoText('수의사 확인으로 변경',
                    style: T.label.copyWith(color: T.teal)),
              ),
            const Spacer(),
            InkWell(
              onTap: () => store.removeAllergy(a.id),
              child: KoText('삭제', style: T.fine),
            ),
          ]),
        ]),
      ),
    );
  }

  // ══════════ 탭 2 · 흔한 원인 ══════════
  List<Widget> _common(Pet p) {
    final list = AllergyData.allergensFor(p.species);
    final species = p.species == Species.cat ? '고양이' : '강아지';
    return [
      NCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          KoText('$species에서 자주 보고되는 원인', style: T.label),
          const SizedBox(height: 7),
          KoText(
              '알레르기를 일으키는 건 대부분 고기 속 단백질이에요. 그래서 브랜드가 아니라 '
              '성분표에 적힌 재료 이름을 봐야 합니다. 몇 년째 잘 먹던 사료라도 어느 날 갑자기 원인이 될 수 있어요.',
              style: T.bodyS),
        ]),
      ),
      const SizedBox(height: 14),
      ...list.asMap().entries.map((e) {
        final a = e.value;
        final open = openAllergen == e.key;
        return Padding(
          padding: const EdgeInsets.only(bottom: T.cardGap),
          child: NCard(
            onTap: () => setState(() => openAllergen = open ? -1 : e.key),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Expanded(
                      child: KoText(a.name,
                          style: const TextStyle(
                              fontFamily: T.body,
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: T.ink)),
                    ),
                    KoText(open ? '−' : '+',
                        style: TextStyle(
                            fontFamily: T.mono,
                            fontSize: 15,
                            color: open ? T.teal : T.faint)),
                  ]),
                  const SizedBox(height: 4),
                  KoText(a.note, style: T.bodyS),
                  if (open) ...[
                    const SizedBox(height: 10),
                    KoText('이런 곳에 숨어 있어요', style: T.label),
                    const SizedBox(height: 6),
                    Wrap(children: a.alsoIn.map((x) => NTag(x)).toList()),
                    const SizedBox(height: 10),
                    KoText('대신 찾아볼 단백질', style: T.label.copyWith(color: T.teal)),
                    const SizedBox(height: 5),
                    Wrap(
                      children: FoodData.substituteFor(a.name)
                          .map((sub) => InkWell(
                                onTap: Features.later
                                    ? () => _shopSheet('$sub 사료')
                                    : null,
                                child: Container(
                                  margin: const EdgeInsets.only(
                                      right: 5, bottom: 5),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 5),
                                  decoration: BoxDecoration(
                                      color: T.wash,
                                      borderRadius: BorderRadius.circular(14)),
                                  child: KoText(sub,
                                      style: const TextStyle(
                                          fontFamily: T.body,
                                          fontSize: 15,
                                          color: T.deep)),
                                ),
                              ))
                          .toList(),
                    ),
                    const SizedBox(height: 10),
                    NButton('이 재료를 의심 목록에 담기',
                        secondary: true, onTap: () {
                      store.addAllergy(AllergyRecord(
                        id: store.uid(),
                        trigger: a.name,
                        kind: '식이',
                        noticedAt: DateTime.now(),
                        note: '보호자가 의심 항목으로 등록',
                      ));
                      ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: KoText('${a.name}을 의심 목록에 담았어요')));
                    }),
                  ],
                ]),
          ),
        );
      }),

      // 대체 방향
      const SizedBox(height: 20),
      KoText('바꾼다면 어떤 방향으로', style: T.label),
      const SizedBox(height: 4),
      KoText('사료 변경은 수의사와 상의한 뒤에 하세요. 임의로 바꾸면 원인 파악이 어려워집니다.',
          style: T.sub),
      const SizedBox(height: 10),
      ...AllergyData.switches.map((s) => Padding(
            padding: const EdgeInsets.only(bottom: T.cardGap),
            child: NCard(
              onTap: Features.later ? () => _shopSheet(s.searchQuery) : null,
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Expanded(
                        child: KoText(s.label,
                            style: const TextStyle(
                                fontFamily: T.body,
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: T.ink)),
                      ),
                      if (Features.later)
                        const Icon(Icons.arrow_forward,
                            size: 20, color: T.ink),
                    ]),
                    const SizedBox(height: 5),
                    KoText(s.why, style: T.bodyS),
                  ]),
            ),
          )),

      const SizedBox(height: 14),
      NoticeBox(
        child: KoText(
            '사료를 바꿀 때는 기존 사료와 섞어 열흘 이상 천천히 바꾸는 것이 권장돼요. '
            '다만 알레르기 원인을 찾는 중이라면 수의사가 정한 방식을 그대로 따라야 합니다.',
            style: const TextStyle(
                fontFamily: T.body,
                fontWeight: FontWeight.w400,
                fontSize: 15,
                height: 1.65,
                color: T.stampInk)),
      ),
    ];
  }

  // ══════════ 탭 3 · 금지 음식 ══════════
  List<Widget> _toxic(Pet p) {
    final list = AllergyData.toxicFor(p.species);
    return [
      NoticeBox(
        child: KoText(
            '아래는 알레르기와 별개로, ${p.species == Species.cat ? '고양이' : '강아지'}에게 '
            '주면 안 되는 것들이에요. 소량으로도 위험할 수 있어 사람 음식은 기본적으로 주지 않는 편이 안전합니다.',
            style: const TextStyle(
                fontFamily: T.body,
                fontWeight: FontWeight.w400,
                fontSize: 15,
                height: 1.65,
                color: T.stampInk)),
      ),
      const SizedBox(height: 14),
      ...list.map((t) => Padding(
            padding: const EdgeInsets.only(bottom: T.cardGap),
            child: NCard(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    KoText(t.name,
                        style: const TextStyle(
                            fontFamily: T.body,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: T.stamp)),
                    const SizedBox(height: 5),
                    KoText(t.reason, style: T.bodyS),
                    const SizedBox(height: 6),
                    Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      KoText('신호  ', style: T.label),
                      Expanded(child: KoText(t.sign, style: T.sub)),
                    ]),
                  ]),
            ),
          )),
      const SizedBox(height: 14),
      NCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          KoText('먹었다면', style: T.label),
          const SizedBox(height: 7),
          KoText(
              '증상이 없어도 바로 병원에 연락하세요. 무엇을, 언제, 얼마나 먹었는지 '
              '가능하면 포장지를 챙겨 가면 판단이 빨라집니다. '
              '토하게 만드는 처치는 위험할 수 있어 임의로 하지 말고 수의사 지시를 따르세요.',
              style: T.bodyS),
        ]),
      ),
    ];
  }

  // ── 시트 ──
  void _addSheet() {
    final trigger = TextEditingController();
    final symptom = TextEditingController();
    String kind = '식이';
    showModalBottomSheet(
      context: context,
      backgroundColor: T.appBg,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.fromLTRB(
              18, 20, 18, MediaQuery.of(ctx).viewInsets.bottom + 20),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const KoText('알레르기 추가', style: T.h2),
            const SizedBox(height: 6),
            KoText('확실하지 않아도 괜찮아요. 의심 상태로 남겨두면 나중에 확인할 수 있어요.',
                style: T.sub, textAlign: TextAlign.center),
            const SizedBox(height: 14),
            Wrap(
              alignment: WrapAlignment.center,
              children: ['식이', '환경', '약물', '접종', '기타']
                  .map((k) => NPill(k,
                      on: kind == k, onTap: () => setSheet(() => kind = k)))
                  .toList(),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: trigger,
              autofocus: true,
              style: T.bodyM,
              decoration: InputDecoration(
                hintText: '의심되는 것 (예: 소고기, 특정 백신)',
                hintStyle: T.sub,
                filled: true,
                fillColor: T.appBg,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(T.radiusBtn),
                    borderSide: const BorderSide(color: T.rule2)),
              ),
            ),
            const SizedBox(height: 9),
            TextField(
              controller: symptom,
              style: T.bodyM,
              decoration: InputDecoration(
                hintText: '어떤 증상이었나요',
                hintStyle: T.sub,
                filled: true,
                fillColor: T.appBg,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(T.radiusBtn),
                    borderSide: const BorderSide(color: T.rule2)),
              ),
            ),
            const SizedBox(height: 12),
            NButton('저장', onTap: () {
              if (trigger.text.trim().isEmpty) return;
              store.addAllergy(AllergyRecord(
                id: store.uid(),
                trigger: trigger.text.trim(),
                kind: kind,
                noticedAt: DateTime.now(),
                symptom: symptom.text.trim().isEmpty
                    ? null
                    : symptom.text.trim(),
              ));
              Navigator.pop(ctx);
            }),
          ]),
        ),
      ),
    );
  }

  void _shopSheet(String query) {
    showModalBottomSheet(
      context: context,
      backgroundColor: T.appBg,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(18),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          KoText(query, style: T.h2),
          const SizedBox(height: 8),
          KoText('판매처에서 성분표를 꼭 확인하세요. 같은 이름이라도 재료가 다를 수 있어요.',
              style: T.sub, textAlign: TextAlign.center),
          const SizedBox(height: 14),
          ...LinkService.partners.keys.map((s) => Padding(
                padding: const EdgeInsets.only(bottom: T.cardGap),
                child: NCard(
                  onTap: () async {
                    Navigator.pop(ctx);
                    await LinkService.search(s, query);
                  },
                  child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        KoText(s,
                            style: const TextStyle(
                                fontFamily: T.body, fontSize: 16, color: T.ink)),
                        KoText('제휴', style: T.label),
                      ]),
                ),
              )),
        ]),
      ),
    );
  }
}
