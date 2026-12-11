import 'package:flutter/material.dart';
import '../main.dart';
import '../theme.dart';
import '../logic/cards.dart';
import '../data/food.dart';
import '../services/link_service.dart';

/// 카테고리별 상품 목록.
/// 우리 아이 조건에 맞는 것을 위로 올리고, 알레르겐이 들어갈 수 있는 것은 표시한다.
class ShopCategoryScreen extends StatelessWidget {
  final String category;
  const ShopCategoryScreen({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    final p = store.pet!;
    final breed = PetLogic.breedOf(p.species, p.breedName);
    final age = PetLogic.ageYears(p);
    final stage = FoodData.stageOf(p.species, age, breed?.group);
    final cond = PetLogic.risksOf(p).map((r) => r.name).join(' ');
    final allergens = store.activeAllergies
        .where((a) => a.kind == '식이')
        .map((a) => a.trigger)
        .toList();

    final items = FoodData.byCategory(p.species, category);
    final fit = <FoodItem>[];
    final rest = <FoodItem>[];
    final blocked = <FoodItem>[];

    for (final it in items) {
      if (it.contains
          .any((c) => allergens.any((a) => c.contains(a) || a.contains(c)))) {
        blocked.add(it);
      } else if ((it.forCond.isNotEmpty &&
              it.forCond.any((k) => cond.contains(k))) ||
          (it.stages.isNotEmpty && it.stages.contains(stage.name))) {
        fit.add(it);
      } else if (it.stages.isEmpty) {
        rest.add(it);
      }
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
        title: Text(category,
            style: const TextStyle(
                fontFamily: T.body,
                fontSize: 14.5,
                fontWeight: FontWeight.w500,
                color: T.ink)),
        titleSpacing: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 4, 18, 28),
        children: [
          if (fit.isNotEmpty) ...[
            Text('${p.name}에게 맞는 것', style: T.label),
            const SizedBox(height: 8),
            ...fit.map((it) => _card(context, it, true)),
            const SizedBox(height: 16),
          ],
          if (rest.isNotEmpty) ...[
            Text(fit.isEmpty ? '$category 전체' : '그 밖에', style: T.label),
            const SizedBox(height: 8),
            ...rest.map((it) => _card(context, it, false)),
          ],
          if (blocked.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text('알레르기로 제외', style: T.label.copyWith(color: T.stamp)),
            const SizedBox(height: 8),
            ...blocked.map((it) => Padding(
                  padding: const EdgeInsets.only(bottom: T.cardGap),
                  child: NCard(
                    bg: T.stampWash,
                    border: T.stamp,
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(it.label,
                              style: const TextStyle(
                                  fontFamily: T.body,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: T.stampInk)),
                          const SizedBox(height: 4),
                          Text('${it.contains.join(', ')}이 흔히 들어가는 항목이에요',
                              style: T.sub.copyWith(color: T.stampInk)),
                        ]),
                  ),
                )),
          ],
          if (fit.isEmpty && rest.isEmpty && blocked.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 50),
              child: Center(
                  child: Text('이 카테고리에 준비된 항목이 없어요', style: T.sub)),
            ),
        ],
      ),
    );
  }

  Widget _card(BuildContext context, FoodItem it, bool fit) => Padding(
        padding: const EdgeInsets.only(bottom: T.cardGap),
        child: NCard(
          selected: fit,
          onTap: () => _sheet(context, it),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(
                child: Text(it.label,
                    style: const TextStyle(
                        fontFamily: T.body,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: T.ink)),
              ),
              const Icon(Icons.arrow_forward, size: 15, color: T.teal),
            ]),
            const SizedBox(height: 4),
            Text(it.why, style: T.bodyS),
            if (it.check.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(children: it.check.map((c) => NTag(c)).toList()),
            ],
          ]),
        ),
      );

  void _sheet(BuildContext context, FoodItem it) {
    showModalBottomSheet(
      context: context,
      backgroundColor: T.appBg,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(18),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(it.query, style: T.h2),
          const SizedBox(height: 10),
          if (it.check.isNotEmpty) ...[
            NCard(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('고를 때 확인할 것',
                        style: T.label.copyWith(color: T.teal)),
                    const SizedBox(height: 6),
                    ...it.check.map((c) => Padding(
                          padding: const EdgeInsets.only(bottom: 3),
                          child: Text('· $c', style: T.bodyS),
                        )),
                  ]),
            ),
            const SizedBox(height: 12),
          ],
          ...LinkService.partners.keys.map((s) => Padding(
                padding: const EdgeInsets.only(bottom: T.cardGap),
                child: NCard(
                  onTap: () async {
                    Navigator.pop(ctx);
                    await LinkService.search(s, it.query);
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
