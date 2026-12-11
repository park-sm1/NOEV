import 'package:flutter/material.dart';
import '../main.dart';
import '../models.dart';
import '../theme.dart';
import '../logic/cards.dart';
import '../services/link_service.dart';

/// 반려동물 보험 정보.
///
/// 중요: NOEV 는 보험을 비교·추천하거나 중개하지 않는다.
/// 보험상품 비교·추천 서비스는 보험대리점 등록이 필요한 영역이므로
/// 이 화면은 "어떤 조건을 확인해야 하는지" 를 같은 기준으로 정리해 주는
/// 정보 제공까지만 담당하고, 가입은 각 보험사로 넘긴다.
class InsuranceScreen extends StatefulWidget {
  const InsuranceScreen({super.key});
  @override
  State<InsuranceScreen> createState() => _InsuranceScreenState();
}

class _InsuranceScreenState extends State<InsuranceScreen> {
  int open = -1;

  /// 확인해야 할 항목. 상품이 아니라 "질문" 을 정리한 것이다.
  static const checks = [
    [
      '가입 가능 나이',
      '대부분 생후 2개월부터 만 8세 전후까지 가입을 받습니다. 나이가 많을수록 선택지가 빠르게 줄어들기 때문에, 가입을 고려한다면 미루지 않는 편이 유리합니다.',
      '우리 아이 나이로 지금 가입할 수 있는 상품이 있나요?'
    ],
    [
      '보장 범위',
      '통원과 입원, 수술을 각각 어디까지 보장하는지 확인합니다. 상품에 따라 통원은 제외하고 수술만 보장하는 경우도 있습니다. 슬개골이나 피부처럼 흔한 질환이 별도 특약인지도 봐야 합니다.',
      '슬개골과 피부 질환이 기본 보장에 포함되나요, 아니면 특약인가요?'
    ],
    [
      '자기부담금',
      '진료비 중 보호자가 직접 내는 비율입니다. 보통 20~30% 선이고, 건당 최소 자기부담금이 따로 정해진 경우도 있습니다. 소액 진료가 잦다면 이 조건이 실제 체감에 크게 영향을 줍니다.',
      '자기부담금 비율과 건당 최소 금액이 얼마인가요?'
    ],
    [
      '보장 제외 항목',
      '가입 전부터 있던 질환(기왕증)은 대부분 보장되지 않습니다. 예방접종, 중성화, 미용 목적 처치, 임신과 출산도 일반적으로 제외됩니다. 유전 질환의 처리 방식은 상품마다 다릅니다.',
      '우리 아이 품종에서 흔한 유전 질환이 보장되나요?'
    ],
    [
      '갱신 조건',
      '대부분 1년 단위로 갱신되며 나이가 들수록 보험료가 오릅니다. 청구 이력이 갱신에 영향을 주는지, 특정 나이 이후 갱신이 거절될 수 있는지 확인이 필요합니다.',
      '몇 살까지 갱신할 수 있고 보험료는 어떻게 오르나요?'
    ],
    [
      '대기 기간',
      '가입 직후 바로 보장되지 않고 일정 기간이 지나야 효력이 생깁니다. 질병은 보통 30일 전후, 특정 질환은 더 길게 잡히기도 합니다.',
      '가입 후 언제부터 보장이 시작되나요?'
    ],
  ];

  @override
  Widget build(BuildContext context) {
    final p = store.pet!;
    final age = PetLogic.ageYears(p);
    final risks = PetLogic.risksOf(p).take(3).map((r) => r.name).toList();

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
        title: const Text('반려동물 보험',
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
          // ── 우리 아이 상황 ──
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
                color: T.deep, borderRadius: BorderRadius.circular(T.radiusCard)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${p.name}의 조건',
                  style: T.label.copyWith(color: const Color(0x99DDE8E2))),
              const SizedBox(height: 7),
              Text(
                '${PetLogic.breedLabel(p)} · ${PetLogic.ageLabel(p)}',
                style: const TextStyle(
                    fontFamily: T.disp, fontSize: 17, color: Color(0xFFFCFDFA)),
              ),
              const SizedBox(height: 8),
              Text(
                age == null
                    ? '나이를 알려주시면 가입 가능 시기를 함께 안내해 드릴 수 있어요.'
                    : age >= 8
                        ? '만 8세를 넘으면 신규 가입을 받지 않는 상품이 많아요. 가입을 고려한다면 조건을 먼저 확인해 보세요.'
                        : age >= 5
                            ? '나이가 들수록 가입 조건이 까다로워져요. 지금이 선택지가 넓은 시기예요.'
                            : '지금은 대부분의 상품에 가입할 수 있는 나이예요.',
                style: const TextStyle(
                    fontFamily: T.body,
                    fontWeight: FontWeight.w300,
                    fontSize: 12.5,
                    height: 1.65,
                    color: Color(0xC7DDE8E2)),
              ),
            ]),
          ),

          // ── 품종 관련 유의점 ──
          if (risks.isNotEmpty) ...[
            const SizedBox(height: T.cardGap),
            NCard(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('이 품종에서 특히 확인할 것', style: T.label),
                    const SizedBox(height: 7),
                    Text(
                        '${risks.join(', ')} 같은 항목이 보장에 포함되는지 확인해 보세요. '
                        '품종에서 자주 보고되는 질환일수록 특약으로 빠져 있거나 제외되는 경우가 있습니다.',
                        style: T.bodyS),
                  ]),
            ),
          ],

          // ── 확인 항목 ──
          const SizedBox(height: 20),
          Text('가입 전 확인할 여섯 가지', style: T.label),
          const SizedBox(height: 4),
          Text('상품마다 조건이 달라서, 같은 기준으로 비교해야 실제 차이가 보여요.',
              style: T.sub),
          const SizedBox(height: 10),
          ...checks.asMap().entries.map((e) => _checkCard(e.key, e.value)),

          // ── 문의 목록으로 담기 ──
          const SizedBox(height: 14),
          NButton('확인할 질문을 메모에 담기', secondary: true, onTap: () {
            for (final c in checks) {
              store.addQuestion('[보험] ${c[2]}');
            }
            ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('질문 6개를 담았어요')));
          }),
          const SizedBox(height: 6),
          Text('담아둔 질문은 진료 준비 카드에서 함께 볼 수 있어요.', style: T.fine),

          // ── 어디서 알아보나 ──
          const SizedBox(height: 22),
          Text('어디서 알아보나요', style: T.label),
          const SizedBox(height: 8),
          NCard(
            onTap: () => LinkService.search('네이버쇼핑', '반려동물보험 비교'),
            child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('보험사와 공식 비교 채널에서 확인하기',
                              style: TextStyle(
                                  fontFamily: T.body,
                                  fontSize: 14,
                                  color: T.ink)),
                          const SizedBox(height: 3),
                          Text('가입은 각 보험사 또는 등록된 판매 채널에서 진행돼요',
                              style: T.sub),
                        ]),
                  ),
                  const Icon(Icons.arrow_outward, size: 16, color: T.teal),
                ]),
          ),

          // ── 면책 ──
          const SizedBox(height: 18),
          NCard(
            dashed: true,
            child: Text(
                'NOEV는 보험 상품을 비교하거나 추천하지 않고, 판매·중개·대리도 하지 않습니다. '
                '위 내용은 어떤 조건을 확인해야 하는지 정리한 일반 정보이며 '
                '실제 보장 여부는 각 상품의 약관에 따릅니다. '
                '가입 전에 반드시 약관과 상품설명서를 직접 확인하세요.',
                style: T.fine),
          ),
        ],
      ),
    );
  }

  Widget _checkCard(int i, List<String> c) {
    final isOpen = open == i;
    return Padding(
      padding: const EdgeInsets.only(bottom: T.cardGap),
      child: NCard(
        onTap: () => setState(() => open = isOpen ? -1 : i),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              width: 19,
              height: 19,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                  shape: BoxShape.circle, border: Border.all(color: T.teal)),
              child: Text('${i + 1}',
                  style: const TextStyle(
                      fontFamily: T.mono, fontSize: 10, color: T.teal)),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Text(c[0],
                  style: const TextStyle(
                      fontFamily: T.body,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w500,
                      color: T.ink)),
            ),
            Text(isOpen ? '−' : '＋',
                style: TextStyle(
                    fontFamily: T.mono,
                    fontSize: 13,
                    color: isOpen ? T.teal : T.faint)),
          ]),
          if (isOpen) ...[
            const SizedBox(height: 10),
            Text(c[1], style: T.bodyS),
            const SizedBox(height: 10),
            InfoBox(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('물어볼 것', style: T.label.copyWith(color: T.teal)),
                    const SizedBox(height: 4),
                    Text(c[2],
                        style: const TextStyle(
                            fontFamily: T.body,
                            fontWeight: FontWeight.w300,
                            fontSize: 12.5,
                            height: 1.65,
                            color: T.deep)),
                  ]),
            ),
          ],
        ]),
      ),
    );
  }
}
