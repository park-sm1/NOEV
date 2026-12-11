import 'package:flutter/material.dart';
import '../main.dart';
import '../models.dart';
import '../theme.dart';
import '../logic/cards.dart';
import '../data/food.dart';
import '../data/breed_allergy.dart';
import '../services/link_service.dart';

/// 사료와 용품.
///
/// 품종 · 생애 단계 · 등록된 알레르기 세 가지를 반영해 후보를 좁힌다.
/// 특정 브랜드를 "가장 좋다" 고 추천하지 않는다. 제품 품질을 검증할 수 없기 때문이다.
/// 대신 성분표에서 무엇을 확인해야 하는지 알려주고 그 조건의 검색으로 연결한다.
class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});
  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  String cat = '전체';
  bool showQuality = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final p = store.pet!;
        final breed = PetLogic.breedOf(p.species, p.breedName);
        final age = PetLogic.ageYears(p);
        final stage = FoodData.stageOf(p.species, age, breed?.group);
        final info = FoodData.infoOf(p.species, stage);

        // 우리 아이의 주의 질환 키워드
        final risks = PetLogic.risksOf(p).map((r) => r.name).join(' ');
        final bp = breedAllergyOf(p.species, p.breedName);
        final breedCond =
            bp == null ? '' : bp.conditions.join(' ');
        final condText = '$risks $breedCond';

        // 등록된 식이 알레르겐
        final allergens = store.activeAllergies
            .where((a) => a.kind == '식이' || a.kind == '기타')
            .map((a) => a.trigger)
            .toList();

        // ── 후보 분류 ──
        final all = FoodData.itemsFor(p.species);
        final matched = <FoodItem>[];   // 품종·질환에 맞는 것
        final stageFit = <FoodItem>[];  // 생애 단계에 맞는 것
        final general = <FoodItem>[];   // 그 밖에
        final blocked = <FoodItem>[];   // 알레르겐이 들어갈 수 있는 것

        for (final it in all) {
          // 알레르겐 대조
          final hit = it.contains
              .any((c) => allergens.any((a) => c.contains(a) || a.contains(c)));
          if (hit) {
            blocked.add(it);
            continue;
          }
          // 생애 단계 조건
          if (it.stages.isNotEmpty && !it.stages.contains(stage.name)) continue;

          if (it.forCond.isNotEmpty &&
              it.forCond.any((k) => condText.contains(k))) {
            matched.add(it);
          } else if (it.stages.isNotEmpty) {
            stageFit.add(it);
          } else if (it.forCond.isEmpty) {
            general.add(it);
          }
        }

        List<FoodItem> byCat(List<FoodItem> l) =>
            cat == '전체' ? l : l.where((x) => x.category == cat).toList();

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
            title: const Text('사료와 용품',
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
              // ── 우리 아이 요약 ──
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                    color: T.deep,
                    borderRadius: BorderRadius.circular(T.radiusCard)),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${p.name}에게 맞춘 추천',
                          style:
                              T.label.copyWith(color: const Color(0x99DDE8E2))),
                      const SizedBox(height: 7),
                      Text(
                          '${PetLogic.breedLabel(p)} · ${PetLogic.ageLabel(p)} · ${info.label}',
                          style: const TextStyle(
                              fontFamily: T.disp,
                              fontSize: 17,
                              color: Color(0xFFFCFDFA))),
                      const SizedBox(height: 8),
                      Text(info.focus,
                          style: const TextStyle(
                              fontFamily: T.body,
                              fontWeight: FontWeight.w300,
                              fontSize: 12.5,
                              height: 1.65,
                              color: Color(0xC7DDE8E2))),
                    ]),
              ),

              // ── 이 시기에 챙길 것 ──
              const SizedBox(height: 18),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('${info.label} · ${info.range}', style: T.label),
                Text(
                    age == null ? '나이 미상 기준' : '',
                    style: T.label.copyWith(color: T.stamp)),
              ]),
              const SizedBox(height: 8),
              NCard(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: info.needs
                        .map((n) => Padding(
                              padding: const EdgeInsets.only(bottom: 5),
                              child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Padding(
                                      padding:
                                          EdgeInsets.only(top: 7, right: 8),
                                      child: SizedBox(
                                        width: 3,
                                        height: 3,
                                        child: DecoratedBox(
                                            decoration: BoxDecoration(
                                                color: T.teal,
                                                shape: BoxShape.circle)),
                                      ),
                                    ),
                                    Expanded(
                                        child: Text(n, style: T.bodyS)),
                                  ]),
                            ))
                        .toList()),
              ),
              if (age == null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: NCard(
                    dashed: true,
                    child: Text(
                        '나이를 모르면 성년기 기준으로 보여드려요. 나이를 알려주시면 생애 단계에 맞춰 다시 골라드릴게요.',
                        style: T.sub),
                  ),
                ),

              // ── 알레르기 경고와 대체 ──
              if (allergens.isNotEmpty) ...[
                const SizedBox(height: 18),
                Text('등록된 알레르기 반영', style: T.label),
                const SizedBox(height: 8),
                NoticeBox(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${allergens.join(', ')}',
                            style: const TextStyle(
                                fontFamily: T.body,
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: T.stampInk)),
                        const SizedBox(height: 6),
                        Text(
                            blocked.isEmpty
                                ? '이 재료가 들어갈 수 있는 항목은 추천에서 제외했어요.'
                                : '이 재료가 흔히 들어가는 ${blocked.length}개 항목을 추천에서 제외했어요.',
                            style: const TextStyle(
                                fontFamily: T.body,
                                fontWeight: FontWeight.w300,
                                fontSize: 12.5,
                                height: 1.6,
                                color: T.stampInk)),
                        const SizedBox(height: 10),
                        ...allergens.map((a) => Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text('$a 대신 찾아볼 것',
                                        style: T.label
                                            .copyWith(color: T.stamp)),
                                    const SizedBox(height: 4),
                                    Wrap(
                                      children: FoodData.substituteFor(a)
                                          .map((s) => InkWell(
                                                onTap: () => _sheet(
                                                    '$s 사료',
                                                    ['성분표에 $a가 없는지 확인',
                                                     '단백질원이 하나로 명시되어 있는지']),
                                                child: Container(
                                                  margin:
                                                      const EdgeInsets.only(
                                                          right: 5,
                                                          bottom: 5),
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                      horizontal: 10,
                                                      vertical: 5),
                                                  decoration: BoxDecoration(
                                                      color: Colors.white,
                                                      borderRadius:
                                                          BorderRadius
                                                              .circular(14),
                                                      border: Border.all(
                                                          color: T.stamp)),
                                                  child: Text(s,
                                                      style: const TextStyle(
                                                          fontFamily: T.body,
                                                          fontSize: 12,
                                                          color:
                                                              T.stampInk)),
                                                ),
                                              ))
                                          .toList(),
                                    ),
                                  ]),
                            )),
                        const SizedBox(height: 2),
                        const Text(
                            '신규 단백질은 지금까지 먹어본 적 없는 것이어야 의미가 있어요. 사료 변경은 수의사와 상의한 뒤에 하세요.',
                            style: TextStyle(
                                fontFamily: T.body,
                                fontWeight: FontWeight.w300,
                                fontSize: 11.5,
                                height: 1.6,
                                color: T.stampInk)),
                      ]),
                ),
              ],

              // ── 카테고리 필터 ──
              const SizedBox(height: 20),
              Wrap(
                children: ['전체', '사료', '간식', '장난감', '용품']
                    .map((c) => NPill(c,
                        on: cat == c, onTap: () => setState(() => cat = c)))
                    .toList(),
              ),

              // ── 추천 목록 ──
              if (byCat(matched).isNotEmpty) ...[
                const SizedBox(height: 14),
                Text('우리 아이 주의 항목에 맞는 것', style: T.label),
                const SizedBox(height: 4),
                Text(
                    bp != null && bp.documented
                        ? '${PetLogic.breedLabel(p)}의 소인과 기록을 반영했어요'
                        : '기록된 주의 항목을 반영했어요',
                    style: T.sub),
                const SizedBox(height: 8),
                ...byCat(matched).map((it) => _card(it, highlight: true)),
              ],
              if (byCat(stageFit).isNotEmpty) ...[
                const SizedBox(height: 18),
                Text('${info.label}에 맞는 것', style: T.label),
                const SizedBox(height: 8),
                ...byCat(stageFit).map((it) => _card(it)),
              ],
              if (byCat(general).isNotEmpty) ...[
                const SizedBox(height: 18),
                Text('그 밖에', style: T.label),
                const SizedBox(height: 8),
                ...byCat(general).map((it) => _card(it)),
              ],
              if (byCat(blocked).isNotEmpty) ...[
                const SizedBox(height: 18),
                Text('알레르기로 제외한 것', style: T.label.copyWith(color: T.stamp)),
                const SizedBox(height: 8),
                ...byCat(blocked).map((it) => _card(it, blockedNote: true)),
              ],

              // ── 성분표 확인 항목 ──
              const SizedBox(height: 22),
              NCard(
                onTap: () => setState(() => showQuality = !showQuality),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Expanded(
                          child: Text('좋은 상품을 고르는 기준',
                              style: const TextStyle(
                                  fontFamily: T.body,
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w500,
                                  color: T.ink)),
                        ),
                        Text(showQuality ? '−' : '＋',
                            style: TextStyle(
                                fontFamily: T.mono,
                                fontSize: 13,
                                color: showQuality ? T.teal : T.faint)),
                      ]),
                      const SizedBox(height: 4),
                      Text('브랜드가 아니라 성분표에서 확인할 것들이에요', style: T.sub),
                      if (showQuality) ...[
                        const SizedBox(height: 12),
                        ...FoodData.quality.map((q) => Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text('· ${q.item}',
                                        style: const TextStyle(
                                            fontFamily: T.body,
                                            fontSize: 13,
                                            fontWeight: FontWeight.w500,
                                            color: T.ink)),
                                    Padding(
                                      padding:
                                          const EdgeInsets.only(left: 11, top: 2),
                                      child: Text(q.why, style: T.sub),
                                    ),
                                  ]),
                            )),
                      ],
                    ]),
              ),

              const SizedBox(height: 14),
              const Text(
                  'NOEV는 특정 브랜드를 추천하거나 순위를 매기지 않습니다. 상품을 직접 판매하거나 배송하지도 않고 판매처 검색으로 연결만 합니다. '
                  '가격과 재고는 각 판매처 기준이며, 대가를 받는 링크에는 제휴 표시가 붙습니다. '
                  '처방식과 질환 관리 사료는 반드시 수의사와 상의한 뒤 급여하세요.',
                  style: T.fine),
            ],
          ),
        );
      },
    );
  }

  Widget _card(FoodItem it, {bool highlight = false, bool blockedNote = false}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: T.cardGap),
        child: NCard(
          selected: highlight,
          bg: blockedNote ? T.stampWash : null,
          border: blockedNote ? T.stamp : null,
          onTap: blockedNote ? null : () => _sheet(it.query, it.check),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Text(it.category, style: T.label),
              const SizedBox(width: 8),
              Expanded(
                child: Text(it.label,
                    style: TextStyle(
                        fontFamily: T.body,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: blockedNote ? T.stampInk : T.ink)),
              ),
              if (!blockedNote)
                const Icon(Icons.arrow_forward, size: 15, color: T.teal),
            ]),
            const SizedBox(height: 4),
            Text(it.why,
                style: blockedNote
                    ? T.sub.copyWith(color: T.stampInk)
                    : T.bodyS),
            if (blockedNote) ...[
              const SizedBox(height: 6),
              Text('등록된 알레르겐(${it.contains.join(', ')})이 흔히 들어가는 항목이라 제외했어요',
                  style: T.sub.copyWith(color: T.stampInk)),
            ] else if (it.check.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(children: it.check.map((c) => NTag(c)).toList()),
            ],
          ]),
        ),
      );

  void _sheet(String query, List<String> check) {
    showModalBottomSheet(
      context: context,
      backgroundColor: T.appBg,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(18),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(query, style: T.h2),
          const SizedBox(height: 10),
          if (check.isNotEmpty) ...[
            NCard(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('고를 때 확인할 것', style: T.label.copyWith(color: T.teal)),
                    const SizedBox(height: 6),
                    ...check.map((c) => Padding(
                          padding: const EdgeInsets.only(bottom: 3),
                          child: Text('· $c', style: T.bodyS),
                        )),
                  ]),
            ),
            const SizedBox(height: 12),
          ],
          Text('판매처를 골라주세요. 검색 결과로 이동합니다.', style: T.sub),
          const SizedBox(height: 10),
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
                        Text(s,
                            style: const TextStyle(
                                fontFamily: T.body, fontSize: 14, color: T.ink)),
                        Text('제휴', style: T.label),
                      ]),
                ),
              )),
        ]),
      ),
    );
  }
}
