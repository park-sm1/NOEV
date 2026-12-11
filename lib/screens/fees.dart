import 'package:flutter/material.dart';
import '../main.dart';
import '../theme.dart';
import '../data/fees.dart';
import '../services/link_service.dart';
import 'medical_history.dart';

/// 진료비 화면 (다른 화면에서 따로 열 때)
class FeesScreen extends StatelessWidget {
  const FeesScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      const SubPage(title: '진료비', child: FeesBody());
}

/// 진료비 본문. 병원 탭 안에서도, 단독 화면에서도 같은 내용을 쓴다.
///
/// 한 화면에 모두 늘어놓으면 읽기 어려워서 네 칸으로 나눈다.
///   항목별      — 분류(진찰·입원·접종·혈액·영상·예방약)를 골라 그 분류만 본다
///   가늠해 보기 — 고른 항목의 평균 합계와 조사된 범위
///   미리 알아둘 것 — 공개 안 되는 항목, 사전 고지 제도, 병원에 물어볼 질문
///   내 진료비   — 진료 내역에 적은 금액의 올해 합계, 우리 동네 금액 확인
///
/// 공개된 조사값만 보여준다. 수술비처럼 조사값이 없는 항목은
/// 추정치를 만들지 않고 "없다"고 적는다.
class FeesBody extends StatefulWidget {
  const FeesBody({super.key});
  @override
  State<FeesBody> createState() => _FeesBodyState();
}

class _FeesBodyState extends State<FeesBody> {
  FeeFor filter = FeeFor.both;
  final Set<String> picked = {};
  int tab = 0;
  late String cat = FeeData.categories.first;

  static const tabs = ['항목별', '가늠해 보기', '미리 알아둘 것', '내 진료비'];

  @override
  void initState() {
    super.initState();
    // 등록한 아이의 종에 맞춰 처음 보여줄 항목을 고른다.
    final p = store.pet;
    if (p != null) {
      filter = p.species.name == 'dog' ? FeeFor.dog : FeeFor.cat;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) => ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
        children: [
          // 출처 한 줄
          Row(children: [
            const Icon(Icons.verified_outlined, size: 15, color: T.teal),
            const SizedBox(width: 6),
            Expanded(
              child: Text(FeeData.surveyLabel,
                  style: T.label.copyWith(color: T.deep)),
            ),
          ]),
          const SizedBox(height: 2),
          const Text('${FeeData.surveyDetail} · NOEV가 계산하거나 추정한 값은 없어요',
              style: T.fine),
          const SizedBox(height: 12),

          // 네 칸
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(children: [
              for (var i = 0; i < tabs.length; i++)
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: _tabBtn(i),
                ),
            ]),
          ),
          const SizedBox(height: 14),

          ..._body(context),
        ],
      ),
    );
  }

  List<Widget> _body(BuildContext context) {
    switch (tab) {
      case 0:
        return _byCategory();
      case 1:
        return _estimateTab();
      case 2:
        return _beforeTab(context);
      default:
        return _mineTab(context);
    }
  }

  Widget _tabBtn(int i) {
    final on = tab == i;
    final label = i == 1 && picked.isNotEmpty
        ? '${tabs[i]} ${picked.length}'
        : tabs[i];
    return InkWell(
      onTap: () => setState(() => tab = i),
      borderRadius: BorderRadius.circular(T.radiusBtn),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: on ? T.teal : Colors.transparent,
          borderRadius: BorderRadius.circular(T.radiusBtn),
          border: Border.all(color: on ? T.teal : T.rule2),
        ),
        child: Text(label,
            style: TextStyle(
                fontFamily: T.body,
                fontSize: 13,
                fontWeight: on ? FontWeight.w500 : FontWeight.w400,
                color: on ? Colors.white : T.soft)),
      ),
    );
  }

  // ───────── 항목별 ─────────
  List<Widget> _byCategory() {
    final items = FeeData.of(filter);
    final cats = FeeData.categories
        .where((c) => items.any((i) => i.category == c))
        .toList();
    if (!cats.contains(cat)) cat = cats.first;
    final list = items.where((i) => i.category == cat).toList();
    final widest = [...list]..sort((a, b) => b.ratio.compareTo(a.ratio));

    return [
      // 분류 고르기: 두 줄 격자로 한눈에
      GridView.count(
        crossAxisCount: 3,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 6,
        crossAxisSpacing: 6,
        childAspectRatio: 2.5,
        children: cats.map((c) {
          final on = c == cat;
          final n = items.where((i) => i.category == c).length;
          return InkWell(
            onTap: () => setState(() => cat = c),
            borderRadius: BorderRadius.circular(T.radiusBtn),
            child: Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: on ? T.wash : T.card,
                borderRadius: BorderRadius.circular(T.radiusBtn),
                border: Border.all(color: on ? T.teal : T.rule, width: on ? 1.4 : 1),
              ),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Text(c,
                    style: TextStyle(
                        fontFamily: T.body,
                        fontSize: 13.5,
                        fontWeight: on ? FontWeight.w500 : FontWeight.w400,
                        color: on ? T.deep : T.ink)),
                Text('$n개', style: T.fine),
              ]),
            ),
          );
        }).toList(),
      ),
      const SizedBox(height: 10),
      Row(children: [
        NPill('전체',
            on: filter == FeeFor.both,
            onTap: () => setState(() => filter = FeeFor.both)),
        NPill('개',
            on: filter == FeeFor.dog,
            onTap: () => setState(() => filter = FeeFor.dog)),
        NPill('고양이',
            on: filter == FeeFor.cat,
            onTap: () => setState(() => filter = FeeFor.cat)),
      ]),

      SectionLabel('$cat · 전국 평균', top: 10),
      ...list.map(_item),
      if (widest.isNotEmpty && widest.first.ratio >= 10)
        NoticeBox(
          child: Text(
              '$cat 중 ${widest.first.name}은(는) 병원에 따라 '
              '${won(widest.first.min)}부터 ${won(widest.first.max)}까지 '
              '${widest.first.ratioLabel} 차이가 났어요. 실제 금액은 가려는 병원에 확인해 주세요.',
              style: const TextStyle(
                  fontFamily: T.body,
                  fontSize: 13,
                  height: 1.6,
                  color: T.stampInk)),
        ),
      const SizedBox(height: 8),
      Text(
          picked.isEmpty
              ? '항목을 누르면 "가늠해 보기"에 담겨요.'
              : '${picked.length}개 담았어요. "가늠해 보기"에서 합계를 볼 수 있어요.',
          style: T.fine),
    ];
  }

  // ───────── 가늠해 보기 ─────────
  List<Widget> _estimateTab() {
    final chosen = FeeData.items.where((i) => picked.contains(i.name)).toList();
    return [
      _estimate(chosen),
      if (chosen.isEmpty) ...[
        const SizedBox(height: 10),
        NButton('항목 고르러 가기', onTap: () => setState(() => tab = 0)),
      ],
    ];
  }

  // ───────── 미리 알아둘 것 ─────────
  List<Widget> _beforeTab(BuildContext context) => [
        const InfoBox(
          child: Text(
              '수술처럼 큰 진료는 미리 알려주게 되어 있어요\n'
              '전신마취가 필요한 수술 등 중대한 진료를 하기 전에는, '
              '병원이 예상 진료비를 보호자에게 먼저 알려야 합니다 (수의사법 제19조). '
              '설명을 듣지 못했다면 "예상 비용을 미리 알려주실 수 있나요?"라고 물어보세요.',
              style: TextStyle(
                  fontFamily: T.body, fontSize: 13, height: 1.7, color: T.deep)),
        ),
        const SectionLabel('공개된 조사값이 없는 항목'),
        NCard(
          dashed: true,
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                    '게시 의무 대상이 아니어서 조사값이 없어요. NOEV는 근거 없는 금액을 만들어 보여드리지 않습니다.',
                    style: T.bodyS),
                const SizedBox(height: 8),
                ...FeeData.notDisclosed.map((s) => Padding(
                      padding: const EdgeInsets.only(bottom: 2),
                      child: Text('· $s', style: T.sub),
                    )),
              ]),
        ),
        const SectionLabel('병원에 이렇게 물어보세요'),
        ...FeeData.askBefore.map((q) => Padding(
              padding: const EdgeInsets.only(bottom: T.cardGap),
              child: NCard(
                onTap: () {
                  if (store.pet == null) return;
                  store.addQuestion(q);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text('질문 목록에 담았어요. 진료 준비 카드에 나와요.'),
                      duration: Duration(seconds: 2)));
                },
                child: Row(children: [
                  Expanded(child: Text(q, style: T.bodyS)),
                  const SizedBox(width: 8),
                  Text('담기', style: T.label.copyWith(color: T.teal)),
                ]),
              ),
            )),
      ];

  // ───────── 내 진료비 ─────────
  List<Widget> _mineTab(BuildContext context) => [
        _mySpend(context),
        const SectionLabel('우리 동네 금액'),
        NCard(
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                    '${FeeData.officialName}에서 시·군·구별 최저·최고·평균·중간값을 볼 수 있어요.',
                    style: T.bodyS),
                const SizedBox(height: 10),
                NButton('우리 동네 금액 확인하기',
                    onTap: () => LinkService.openUrl(FeeData.officialSite)),
              ]),
        ),
        const SizedBox(height: 8),
        const Text('조사 시점 기준 값이라 이후에 달라졌을 수 있습니다.', style: T.fine),
      ];

  Widget _item(FeeItem i) {
    final on = picked.contains(i.name);
    return Padding(
      padding: const EdgeInsets.only(bottom: T.cardGap),
      child: NCard(
        selected: on,
        onTap: () => setState(() {
          on ? picked.remove(i.name) : picked.add(i.name);
        }),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              child: Text(i.name,
                  style: const TextStyle(
                      fontFamily: T.body, fontSize: 14.5, color: T.ink)),
            ),
            Text(won(i.average),
                style: const TextStyle(
                    fontFamily: T.mono, fontSize: 14.5, color: T.ink)),
          ]),
          const SizedBox(height: 5),
          Row(children: [
            Expanded(
              child: Text('최저 ${won(i.min)} · 최고 ${won(i.max)}',
                  style: T.sub),
            ),
            Text(i.ratioLabel,
                style: T.label
                    .copyWith(color: i.ratio >= 30 ? T.stamp : T.faint)),
          ]),
          if (i.note != null) ...[
            const SizedBox(height: 2),
            Text(i.note!, style: T.fine),
          ],
        ]),
      ),
    );
  }

  Widget _estimate(List<FeeItem> chosen) {
    if (chosen.isEmpty) {
      return const NCard(
        dashed: true,
        child: Text(
            '"항목별" 칸에서 받을 것 같은 항목을 눌러 담아 보세요. '
            '예를 들어 초진 진찰료 · 혈액화학 검사 · 방사선 촬영을 고르면 세 가지를 합친 금액 범위를 보여드려요.',
            style: T.sub),
      );
    }
    final avg = chosen.fold<int>(0, (a, b) => a + b.average);
    final lo = chosen.fold<int>(0, (a, b) => a + b.min);
    final hi = chosen.fold<int>(0, (a, b) => a + b.max);
    return NCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Wrap(children: chosen.map((c) => NTag(c.name)).toList()),
        const SizedBox(height: 8),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Text('전국 평균으로 합치면', style: T.bodyS),
          Text(won(avg),
              style: const TextStyle(
                  fontFamily: T.mono, fontSize: 17, color: T.ink)),
        ]),
        const SizedBox(height: 4),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Text('조사된 범위', style: T.sub),
          Text('${won(lo)} ~ ${won(hi)}', style: T.sub),
        ]),
        const SizedBox(height: 8),
        const Text(
            '고른 항목의 조사값을 더한 것일 뿐, 견적이 아니에요. '
            '약값·처치비처럼 여기 없는 비용이 더해질 수 있습니다.',
            style: T.fine),
        const SizedBox(height: 8),
        NButton('고른 항목 비우기',
            secondary: true, onTap: () => setState(picked.clear)),
      ]),
    );
  }

  Widget _mySpend(BuildContext context) {
    if (store.pet == null) {
      return const NCard(
          dashed: true, child: Text('아이를 등록하면 진료비 기록을 모아 볼 수 있어요.', style: T.sub));
    }
    final s = store.spendThisYear;
    final year = DateTime.now().year;
    return NCard(
      onTap: () => openPage(context, const MedicalHistoryScreen()),
      child: Row(children: [
        Expanded(
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('$year년 ${store.pet!.name}', style: T.label),
                const SizedBox(height: 4),
                Text(s.withCost == 0 ? '아직 적은 금액이 없어요' : won(s.total),
                    style: s.withCost == 0
                        ? T.bodyS
                        : const TextStyle(
                            fontFamily: T.mono, fontSize: 19, color: T.ink)),
                const SizedBox(height: 2),
                Text(
                    s.count == 0
                        ? '진료 내역을 남길 때 금액을 함께 적으면 여기에 모여요'
                        : '진료 ${s.count}건 중 ${s.withCost}건에 금액이 적혀 있어요',
                    style: T.sub),
              ]),
        ),
        const Icon(Icons.chevron_right, size: 18, color: T.faint),
      ]),
    );
  }
}
