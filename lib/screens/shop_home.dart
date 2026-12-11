import 'package:flutter/material.dart';
import '../main.dart';
import '../theme.dart';
import '../logic/cards.dart';
import '../data/food.dart';
import 'shop.dart';
import 'shop_category.dart';

/// 스토어 홈.
/// 위에는 우리 아이 맞춤 추천, 아래는 카테고리 격자.
class ShopHomeScreen extends StatelessWidget {
  const ShopHomeScreen({super.key});

  static const icons = {
    '사료': Icons.set_meal_outlined,
    '간식': Icons.cookie_outlined,
    '의류': Icons.checkroom_outlined,
    '장난감': Icons.sports_baseball_outlined,
    '위생': Icons.cleaning_services_outlined,
    '용품': Icons.inventory_2_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final p = store.pet!;
    final breed = PetLogic.breedOf(p.species, p.breedName);
    final age = PetLogic.ageYears(p);
    final stage = FoodData.stageOf(p.species, age, breed?.group);
    final info = FoodData.infoOf(p.species, stage);
    final allergens = store.activeAllergies
        .where((a) => a.kind == '식이')
        .map((a) => a.trigger)
        .toList();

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
        title: const Text('스토어',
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
          // 맞춤 추천 진입
          InkWell(
            onTap: () => Navigator.push(
                context, MaterialPageRoute(builder: (_) => const ShopScreen())),
            borderRadius: BorderRadius.circular(T.radiusCard),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                  color: T.deep,
                  borderRadius: BorderRadius.circular(T.radiusCard)),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Expanded(
                        child: Text('${p.name}에게 맞춘 추천',
                            style: T.label
                                .copyWith(color: const Color(0x99DDE8E2))),
                      ),
                      const Icon(Icons.arrow_forward,
                          size: 16, color: Color(0xFFFCFDFA)),
                    ]),
                    const SizedBox(height: 7),
                    Text(
                        '${PetLogic.breedLabel(p)} · ${PetLogic.ageLabel(p)} · ${info.label}',
                        style: const TextStyle(
                            fontFamily: T.disp,
                            fontSize: 17,
                            color: Color(0xFFFCFDFA))),
                    const SizedBox(height: 6),
                    Text(
                        allergens.isEmpty
                            ? '품종과 나이에 맞는 것부터 보여드려요'
                            : '${allergens.join(', ')} 알레르기를 빼고 골라드려요',
                        style: const TextStyle(
                            fontFamily: T.body,
                            fontWeight: FontWeight.w300,
                            fontSize: 12.5,
                            height: 1.6,
                            color: Color(0xC7DDE8E2))),
                  ]),
            ),
          ),

          // 카테고리 격자
          const SizedBox(height: 22),
          Text('카테고리', style: T.label),
          const SizedBox(height: 10),
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 0.92,
            children: FoodData.categories.map((c) {
              final count = FoodData.byCategory(p.species, c[0]).length;
              return InkWell(
                onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => ShopCategoryScreen(category: c[0]))),
                borderRadius: BorderRadius.circular(T.radiusCard),
                child: Container(
                  decoration: BoxDecoration(
                    color: T.card,
                    borderRadius: BorderRadius.circular(T.radiusCard),
                    border: Border.all(color: T.rule),
                  ),
                  child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: const BoxDecoration(
                              color: T.wash, shape: BoxShape.circle),
                          child: Icon(icons[c[0]], size: 20, color: T.teal),
                        ),
                        const SizedBox(height: 9),
                        Text(c[0],
                            style: const TextStyle(
                                fontFamily: T.body,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w500,
                                color: T.ink)),
                        const SizedBox(height: 2),
                        Text('$count개', style: T.fine),
                      ]),
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 18),
          NCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('이 시기에 챙길 것', style: T.label),
              const SizedBox(height: 7),
              ...info.needs.take(3).map((n) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text('· $n', style: T.bodyS),
                  )),
            ]),
          ),

          const SizedBox(height: 12),
          const Text(
              'NOEV는 특정 브랜드를 추천하거나 순위를 매기지 않습니다. 상품을 판매하거나 배송하지 않고 판매처 검색으로 연결만 합니다.',
              style: T.fine),
        ],
      ),
    );
  }
}
