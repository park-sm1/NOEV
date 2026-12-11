// 사료·간식·용품 추천 자료
//
// 원칙
//  1. 특정 브랜드를 "가장 좋다" 고 추천하지 않는다.
//     제품 품질을 직접 검증할 수 없으므로, 대신 성분표에서 무엇을 확인해야
//     좋은 상품인지 알려주고 그 조건에 맞는 검색으로 연결한다.
//  2. 생애 단계는 종과 체격에 따라 다르다. 대형견은 6~7세부터,
//     소형견은 8세 전후, 고양이는 11세 전후를 노령으로 본다.
//  3. 등록된 알레르겐이 들어갈 수 있는 항목은 추천에서 빼고,
//     대체 방향을 함께 보여준다.
//  4. 처방식은 수의사 지도가 필요하다는 점을 항상 함께 표시한다.

import '../models.dart';

enum LifeStage { baby, young, adult, mature, senior }

class StageInfo {
  final String label;
  final String range;
  final String focus;
  final List<String> needs;
  const StageInfo(this.label, this.range, this.focus, this.needs);
}

/// 성분표에서 확인할 것. 브랜드가 아니라 표기를 본다.
class QualityCheck {
  final String item;
  final String why;
  const QualityCheck(this.item, this.why);
}

class FoodItem {
  final String category;      // 사료 · 간식 · 장난감 · 용품
  final String label;
  final String why;           // 왜 이 아이에게 맞는지
  final String query;         // 판매처 검색어
  final List<String> check;   // 고를 때 확인할 것
  final List<String> stages;  // 해당 생애 단계 (비어 있으면 전체)
  final List<String> forCond; // 관련 질환 키워드 (비어 있으면 전체)
  final List<String> contains;// 이 상품에 흔히 들어가는 단백질 (알레르겐 대조용)
  const FoodItem({
    required this.category,
    required this.label,
    required this.why,
    required this.query,
    this.check = const [],
    this.stages = const [],
    this.forCond = const [],
    this.contains = const [],
  });
}

class FoodData {
  // ── 생애 단계 판정 ──
  // 대형견일수록 노령기가 빨리 오고, 고양이는 늦게 온다.
  static LifeStage stageOf(Species sp, double? ageYears, String? group) {
    if (ageYears == null) return LifeStage.adult;
    if (sp == Species.cat) {
      if (ageYears < 1) return LifeStage.baby;
      if (ageYears < 3) return LifeStage.young;
      if (ageYears < 7) return LifeStage.adult;
      if (ageYears < 11) return LifeStage.mature;
      return LifeStage.senior;
    }
    final big = group != null && group.contains('대형');
    final mid = group != null && group.contains('중형');
    final growEnd = big ? 1.8 : (mid ? 1.2 : 1.0);
    final seniorAt = big ? 6.0 : (mid ? 7.0 : 8.0);
    if (ageYears < growEnd) return LifeStage.baby;
    if (ageYears < growEnd + 1.5) return LifeStage.young;
    if (ageYears < seniorAt) return LifeStage.adult;
    if (ageYears < seniorAt + 3) return LifeStage.mature;
    return LifeStage.senior;
  }

  static StageInfo infoOf(Species sp, LifeStage st) {
    final cat = sp == Species.cat;
    switch (st) {
      case LifeStage.baby:
        return StageInfo('아기 때', cat ? '~12개월' : '~1세 전후',
            '뼈와 근육이 한창 자라는 때예요. 그래서 어른 사료보다 열량과 단백질이 더 많이 필요합니다.',
            ['아기용(퍼피·키튼) 사료를 고르세요',
             '포장에 "이것만 먹여도 된다"는 표시가 있는지 보세요',
             '한 번에 많이 주지 말고 하루 여러 번 나눠 주세요']);
      case LifeStage.young:
        return StageInfo('한창 때', cat ? '1~3세' : '1~3세 전후',
            '가장 활발한 때예요. 지금 들인 식습관이 평생 갑니다.',
            ['다 자란 아이용 또는 전연령용 사료',
             '간식은 하루 먹는 양의 10분의 1을 넘기지 마세요',
             '이때부터 체중을 재두면 나중에 비교할 기준이 생깁니다']);
      case LifeStage.adult:
        return StageInfo('어른', cat ? '3~7세' : '3세~노령 전',
            '살이 찌지 않게 지키는 게 가장 중요한 때예요. 지금 찐 살이 나중에 관절에 부담이 됩니다.',
            ['다 자란 아이용 사료',
             '눈대중 말고 계량컵으로 정확히 재서 주세요',
             '이가 상하기 시작하는 때라 양치를 시작하면 좋습니다']);
      case LifeStage.mature:
        return StageInfo('중년', cat ? '7~11세' : '노령 들어가기 전후',
            '겉으로는 멀쩡해 보여도 콩팥이나 관절이 조금씩 변하기 시작하는 때예요.',
            ['덜 움직이는 만큼 열량이 낮은 사료로',
             '아직 건강할 때 피검사를 해두면 나중에 비교할 기준이 됩니다',
             '관절에 좋은 성분이 들어 있는지 보세요']);
      case LifeStage.senior:
        return StageInfo('노년', cat ? '11세~' : '큰 개 6세~ · 작은 개 8세~',
            '소화와 콩팥 부담은 줄이되, 근육은 빠지지 않게 지켜야 하는 때예요.',
            ['노령용 사료를 고르세요',
             '단백질을 무조건 줄이면 오히려 근육이 빠집니다',
             '물을 얼마나 마시는지 봐주세요',
             '알갱이가 작고 씹기 쉬운 것이 좋습니다']);
    }
  }

  // ── 성분표 확인 항목 ──
  static const quality = [
    QualityCheck('"이것만 먹여도 된다"는 표시가 있나요',
        '포장에 완전사료 또는 균형 영양이라고 적혀 있어야 이것만 줘도 영양이 채워집니다. 보조사료라고 적힌 것만 계속 주면 영양이 부족해집니다.'),
    QualityCheck('나이대가 맞나요',
        '아기용, 다 자란 아이용, 노령용, 전연령용으로 나뉩니다. 나이 든 아이에게 아기용을 주면 열량이 너무 많습니다.'),
    QualityCheck('맨 앞에 적힌 재료가 무엇인가요',
        '재료는 많이 든 순서대로 적혀 있습니다. 맨 앞이 "닭고기"처럼 구체적이면 좋고, "육류"나 "육분"처럼 두루뭉술하면 무엇이 들었는지 알 수 없습니다.'),
    QualityCheck('고기 종류가 몇 가지인가요',
        '알레르기 원인을 찾는 중이라면 고기가 한 종류만 든 것이어야 합니다. 여러 가지가 섞여 있으면 무엇 때문인지 가릴 수 없습니다.'),
    QualityCheck('성분 비율이 적혀 있나요',
        '단백질, 지방, 섬유질, 수분이 몇 퍼센트인지 적혀 있어야 다른 사료와 비교할 수 있습니다.'),
    QualityCheck('얼마나 줘야 하는지 나와 있나요',
        '체중별 하루 급여량이 적혀 있어야 너무 많이 주는 걸 막을 수 있습니다.'),
    QualityCheck('만든 날짜와 유통기한을 보세요',
        '큰 포장은 싸지만 다 먹기 전에 맛이 변할 수 있습니다. 우리 아이가 한 달에 먹는 양에 맞는 크기를 고르세요.'),
    QualityCheck('처방 사료는 꼭 상담 후에',
        '콩팥이나 요로 처방 사료는 아픈 아이를 위한 것입니다. 건강한 아이에게 오래 주면 오히려 문제가 될 수 있습니다.'),
  ];

  // ── 추천 항목 ──
  static const dog = <FoodItem>[
    FoodItem(category:'사료', label:'아기 강아지용 사료',
      why:'뼈와 근육이 만들어지는 시기에 맞춘 열량과 칼슘·인 비율이 필요합니다.',
      query:'퍼피 사료', stages:['baby'],
      check:['아기용이라고 적혀 있는지','큰 개는 큰 개 전용 아기 사료','칼슘 비율 표기'],
      contains:['닭고기']),
    FoodItem(category:'사료', label:'다 자란 강아지용 사료',
      why:'활동량에 맞는 열량으로 체중을 유지하는 것이 이 시기의 핵심입니다.',
      query:'성견 사료', stages:['young','adult'],
      check:['다 자란 아이용 또는 전연령 표기','성분 비율 표기','하루 급여량 안내'],
      contains:['닭고기','소고기']),
    FoodItem(category:'사료', label:'나이 든 강아지용 사료',
      why:'소화 부담을 낮추면서 근육량은 지켜야 하는 시기입니다.',
      query:'노령견 사료', stages:['mature','senior'],
      check:['노령용이라고 적혀 있는지','단백질이 너무 적지 않은지','알갱이가 씹기 쉬운 크기인지'],
      contains:['닭고기']),
    FoodItem(category:'사료', label:'관절 케어 사료',
      why:'관절 부담이 큰 체형이라 체중과 관절 성분을 함께 봐야 합니다.',
      query:'강아지 관절 사료', forCond:['슬개골','관절','디스크','고관절','십자인대','척추'],
      check:['관절 성분(글루코사민)이 들었는지','열량이 너무 높지 않은지'], contains:['닭고기']),
    FoodItem(category:'사료', label:'체중 조절 사료',
      why:'체중이 늘면 관절과 디스크, 호흡 부담이 함께 커집니다.',
      query:'강아지 다이어트 사료', forCond:['비만','체중','디스크','슬개골','단두'],
      check:['열량 표기','섬유질 비율','하루 급여량 안내'], contains:['닭고기']),
    FoodItem(category:'사료', label:'저지방 사료',
      why:'췌장에 부담이 적은 조성이 필요합니다. 기름진 간식도 함께 피해야 합니다.',
      query:'강아지 저지방 사료', forCond:['췌장'],
      check:['지방 비율이 낮은지','수의사와 상의했는지'], contains:[]),
    FoodItem(category:'사료', label:'콩팥 처방 사료',
      why:'신장 수치가 확인된 경우에만 수의사 지도 아래 급여합니다.',
      query:'강아지 신장 처방사료', forCond:['신장','신염','아밀로이드'],
      check:['반드시 수의사 처방을 받고','인 함량 표기'], contains:[]),
    FoodItem(category:'사료', label:'오줌길 관리 사료',
      why:'결석 종류에 따라 맞는 사료가 달라 확인이 필요합니다.',
      query:'강아지 요로 결석 사료', forCond:['요로','결석'],
      check:['어떤 돌인지 병원에서 확인하고','물을 많이 마시게 함께'], contains:[]),
    FoodItem(category:'간식', label:'덴탈 껌',
      why:'치석은 세 살 무렵부터 흔해집니다. 씹는 간식이 관리를 돕습니다.',
      query:'강아지 덴탈껌', forCond:['치주'],
      check:['체중에 맞는 크기','너무 딱딱하지 않은지','열량 표기'], contains:[]),
    FoodItem(category:'간식', label:'고기 한 가지만 든 간식',
      why:'재료가 하나뿐이라 알레르기 원인을 가리기 쉽습니다.',
      query:'강아지 단일단백질 간식',
      check:['고기가 한 종류만 들었는지','불필요한 첨가물이 없는지'], contains:[]),
    FoodItem(category:'장난감', label:'노즈워크 매트',
      why:'산책이 어려운 날 활동량과 두뇌 자극을 보충합니다.',
      query:'노즈워크 매트', check:['세탁 가능한지','삼킬 수 있는 부품이 없는지']),
    FoodItem(category:'장난감', label:'저충격 장난감',
      why:'무리한 점프와 급회전을 유도하지 않는 놀이가 안전합니다.',
      query:'강아지 인형 장난감', forCond:['슬개골','관절','디스크'],
      check:['던지기보다 씹는 형태','내구성']),
    FoodItem(category:'용품', label:'하네스',
      why:'기관이 약한 아이는 목줄이 기관을 눌러 기침을 유발할 수 있습니다.',
      query:'강아지 하네스', forCond:['기관','단두','워블러'],
      check:['목이 아닌 가슴에 힘이 걸리는 구조','조임 정도 조절 가능']),
    FoodItem(category:'용품', label:'미끄럼 방지 매트',
      why:'실내 바닥에서 미끄러지면 관절과 척추에 반복적인 충격이 갑니다.',
      query:'강아지 미끄럼방지 매트', forCond:['슬개골','관절','디스크','골절'],
      check:['세탁 가능한지','두께와 밀림 정도']),
    FoodItem(category:'사료', label:'피부 건강 사료',
      why:'피부가 예민한 아이는 사료에 들어가는 지방 성분이 상태에 영향을 줍니다.',
      query:'강아지 피부 사료', forCond:['아토피','피부','외이염','지루','말라세지아','탈모','농피증'],
      check:['오메가3 표기가 있는지','단백질원이 몇 가지인지','향이나 색소가 적은지'], contains:[]),
    FoodItem(category:'간식', label:'오메가3 영양제',
      why:'피부 겉면을 튼튼하게 하는 데 도움이 되는 성분입니다.',
      query:'강아지 오메가3', forCond:['아토피','피부','탈모','관절','말라세지아'],
      check:['체중에 맞는 용량 표기','개봉 후 보관 방법'], contains:['생선']),
    FoodItem(category:'위생', label:'약용 샴푸',
      why:'피부 문제가 반복되면 목욕 방법 자체가 관리의 일부가 됩니다.',
      query:'강아지 약용샴푸', forCond:['아토피','피부','말라세지아','지루','농피증'],
      check:['어떤 증상용인지 표기','수의사가 권한 제품인지','헹굼이 쉬운지']),
    FoodItem(category:'위생', label:'귀 세정제',
      why:'귀가 덮여 있는 구조라 목욕 후 물기가 남으면 염증이 반복됩니다.',
      query:'강아지 귀세정제', forCond:['외이염','귀','말라세지아'],
      check:['자극이 적은지','넣고 닦아내는 방식인지']),
    FoodItem(category:'용품', label:'천천히 먹는 밥그릇',
      why:'급하게 먹으면 공기를 많이 삼켜 배가 부풀 수 있습니다. 가슴이 깊은 체형은 특히 조심해야 합니다.',
      query:'강아지 슬로우보울', forCond:['위염전','비만','체중','대형'],
      check:['씻기 쉬운 구조','미끄럼 방지 바닥']),
    FoodItem(category:'사료', label:'심장 건강 사료',
      why:'심장 관련 보고가 있는 아이는 나트륨이 적은 조성이 도움이 됩니다.',
      query:'강아지 심장 사료', forCond:['심근증','승모판','심장','워블러'],
      check:['나트륨 함량 표기','타우린 표기','수의사 상담 여부'], contains:[]),
    FoodItem(category:'위생', label:'눈물 자국 관리 용품',
      why:'눈물이 많은 구조라 젖은 채로 두면 피부가 상하고 색이 짙어집니다.',
      query:'강아지 눈물자국', forCond:['눈물','각막','안검','눈'],
      check:['눈 주변에 써도 되는지','자극이 없는지']),
    FoodItem(category:'의류', label:'하네스형 산책 조끼',
      why:'목줄보다 가슴에 힘이 분산돼 숨이 짧은 체형에 편합니다.',
      query:'강아지 산책조끼', forCond:['기관','단두','호흡'],
      check:['가슴둘레 조절 가능한지','앞다리가 쓸리지 않는지']),
    FoodItem(category:'의류', label:'겨울 방한복',
      why:'털이 얇거나 체구가 작으면 체온을 지키기 어렵습니다.',
      query:'강아지 방한복', forCond:['체온','피부 열상','일광','탈모','모낭'],
      check:['배까지 덮이는지','입고 벗기기 쉬운지','세탁 가능']),
    FoodItem(category:'의류', label:'레인코트',
      why:'비 맞은 뒤 잘 마르지 않으면 피부가 빠르게 나빠집니다.',
      query:'강아지 레인코트', forCond:['아토피','피부','말라세지아','지루'],
      check:['통풍이 되는지','다리까지 덮는지']),
    FoodItem(category:'의류', label:'환부 보호복',
      why:'수술 후나 피부 치료 중에 핥지 못하게 막아줍니다.',
      query:'강아지 넥카라 옷', forCond:['피부','아토피','수술','상처'],
      check:['배변에 지장이 없는지','넥카라보다 편한지']),
    FoodItem(category:'의류', label:'미끄럼 방지 양말·신발',
      why:'실내에서 미끄러지면 관절에 반복 충격이 갑니다.',
      query:'강아지 신발', forCond:['슬개골','관절','디스크','골절'],
      check:['벗겨지지 않는지','바닥 접지력']),
    FoodItem(category:'용품', label:'반려동물 체중계',
      why:'작은 체중 변화가 가장 먼저 나타나는 신호입니다.',
      query:'반려동물 체중계', check:['최소 눈금이 0.1kg 이하','체격에 맞는 크기']),
  ];

  static const cat = <FoodItem>[
    FoodItem(category:'사료', label:'아기 고양이용 사료',
      why:'생후 1년까지는 열량과 단백질 요구량이 성묘보다 훨씬 높습니다.',
      query:'키튼 사료', stages:['baby'],
      check:['아기용이라고 적혀 있는지','타우린 표기','알갱이 크기'], contains:['닭고기']),
    FoodItem(category:'사료', label:'다 자란 강아지용 사료',
      why:'실내 생활이라 열량이 과하면 쉽게 살이 찝니다.',
      query:'고양이 사료', stages:['young','adult'],
      check:['다 자란 아이용 또는 전연령 표기','타우린 표기','성분 비율'], contains:['닭고기','생선']),
    FoodItem(category:'사료', label:'나이 든 고양이용 사료',
      why:'신장 부담을 낮추면서 근육량은 지켜야 하는 시기입니다.',
      query:'노령묘 사료', stages:['mature','senior'],
      check:['노령용이라고 적혀 있는지','인 함량 표기','씹기 쉬운 크기인지'], contains:['닭고기']),
    FoodItem(category:'사료', label:'콩팥 부담을 줄인 사료',
      why:'이 품종은 신장 관련 보고가 있어 인 함량을 확인하는 편이 좋습니다.',
      query:'고양이 저인 사료', forCond:['신장','다낭성','아밀로이드','신염'],
      check:['인 함량 표기','처방식이면 수의사 지도','수분 급여 병행'], contains:[]),
    FoodItem(category:'사료', label:'오줌길 관리 사료',
      why:'물을 적게 마시는 습성 때문에 배뇨 문제가 반복되기 쉽습니다.',
      query:'고양이 요로 사료', forCond:['요로','결석'],
      check:['어떤 돌인지 병원에서 확인','촉촉한 사료를 함께 줄지'], contains:[]),
    FoodItem(category:'사료', label:'체중 조절 사료',
      why:'실내 자유 급식이 겹치면 체중이 서서히 늘고 당뇨 위험으로 이어집니다.',
      query:'고양이 다이어트 사료', forCond:['비만','당뇨','체중'],
      check:['열량 표기','급여량 안내','섬유질 비율'], contains:[]),
    FoodItem(category:'사료', label:'기호성 습식 파우치',
      why:'식욕이 떨어졌을 때와 수분 섭취를 늘려야 할 때 함께 도움이 됩니다.',
      query:'고양이 습식 파우치',
      check:['주식용인지 간식용인지','무슨 고기인지 적혀 있는지'], contains:['생선','닭고기']),
    FoodItem(category:'간식', label:'덴탈 간식',
      why:'치주 질환은 세 살 무렵부터 흔하지만 겉으로 잘 드러나지 않습니다.',
      query:'고양이 덴탈 간식', forCond:['치주'],
      check:['알갱이 크기','열량 표기'], contains:[]),
    FoodItem(category:'간식', label:'고기 한 가지만 든 간식',
      why:'재료가 하나뿐이라 알레르기 원인을 가리기 쉽습니다.',
      query:'고양이 단일단백질 간식',
      check:['고기가 한 종류만 들었는지'], contains:[]),
    FoodItem(category:'장난감', label:'낚싯대 장난감',
      why:'실내 활동량을 늘리는 데 가장 효과적인 형태입니다.',
      query:'고양이 낚싯대 장난감',
      check:['줄이 튼튼한지','삼킬 수 있는 장식이 없는지']),
    FoodItem(category:'장난감', label:'낮은 단차 캣타워',
      why:'높은 곳에서 뛰어내리는 충격이 관절에 부담이 됩니다.',
      query:'낮은 캣타워', forCond:['슬개골','관절','골연골','척추','먼치킨'],
      check:['단 사이 높이','바닥 고정 여부']),
    FoodItem(category:'위생', label:'응고형 저분진 모래',
      why:'소변 덩어리 크기로 배뇨량 변화를 확인할 수 있습니다.',
      query:'응고형 고양이모래', forCond:['요로','결석','신장','당뇨'],
      check:['분진 정도','응고력','향 첨가 여부']),
    FoodItem(category:'용품', label:'자동 급수기',
      why:'흐르는 물을 선호하는 습성 때문에 수분 섭취를 늘리는 데 도움이 됩니다.',
      query:'고양이 자동급수기', forCond:['요로','신장','결석'],
      check:['세척이 쉬운 구조','소음 정도','필터 교체 주기']),
    FoodItem(category:'사료', label:'피부 건강 사료',
      why:'피부가 예민한 아이는 사료의 지방 성분이 상태에 영향을 줍니다.',
      query:'고양이 피부 사료', forCond:['피부','유분','아토피','알레르기','건조','탈모'],
      check:['오메가3 표기','단백질원 가짓수','향과 색소가 적은지'], contains:[]),
    FoodItem(category:'사료', label:'심장 건강 사료',
      why:'심장 관련 보고가 있는 품종은 타우린과 나트륨을 확인하는 편이 좋습니다.',
      query:'고양이 심장 사료', forCond:['심근증','심장'],
      check:['타우린 표기','나트륨 함량','수의사 상담 여부'], contains:[]),
    FoodItem(category:'간식', label:'오메가3 영양제',
      why:'피부와 털 상태를 돌보는 데 도움이 되는 성분입니다.',
      query:'고양이 오메가3', forCond:['피부','유분','탈모','관절','건조'],
      check:['체중에 맞는 용량','개봉 후 보관 방법'], contains:['생선']),
    FoodItem(category:'위생', label:'귀 세정제',
      why:'귀지가 빨리 차는 구조는 그냥 두면 염증으로 이어집니다.',
      query:'고양이 귀세정제', forCond:['귀지','외이염','유분','귀'],
      check:['자극이 적은지','고양이용인지']),
    FoodItem(category:'용품', label:'보온 용품',
      why:'털이 없거나 얇으면 체온을 스스로 지키기 어렵습니다.',
      query:'고양이 옷 방석', forCond:['체온','무모','피부 손상','일광'],
      check:['움직임을 방해하지 않는지','세탁 가능한지']),
    FoodItem(category:'위생', label:'빗과 그루밍 도구',
      why:'털이 뭉치면 그 아래 피부가 상합니다. 빗질이 곧 피부 관리입니다.',
      query:'고양이 빗 그루밍', forCond:['털','장모','뭉침','곰팡이','피부'],
      check:['털 길이에 맞는 종류','피부에 자극이 없는 끝처리']),
    FoodItem(category:'용품', label:'조용한 환경 용품',
      why:'소리에 반응이 약한 아이는 진동이나 시야로 알아채도록 도와주면 좋습니다.',
      query:'고양이 숨숨집', forCond:['청각','소뇌','균형','기형'],
      check:['드나들기 쉬운 높이','미끄럽지 않은 바닥']),
    FoodItem(category:'용품', label:'미끄럼 방지 매트',
      why:'균형을 잡기 어려운 아이는 바닥이 미끄러우면 다치기 쉽습니다.',
      query:'미끄럼방지 매트', forCond:['소뇌','균형','관절','골연골','척추','근위축'],
      check:['세탁 가능한지','두께']),
    FoodItem(category:'의류', label:'보온 옷',
      why:'털이 없거나 얇으면 실내에서도 체온을 잃기 쉽습니다.',
      query:'고양이 옷', forCond:['체온','무모','피부 손상','일광'],
      check:['움직임을 방해하지 않는지','정전기가 적은 소재']),
    FoodItem(category:'의류', label:'환부 보호복',
      why:'피부 치료 중에 핥지 못하게 막아줍니다.',
      query:'고양이 환묘복', forCond:['피부','유분','수술','상처'],
      check:['배변에 지장이 없는지','스트레스를 덜 받는 형태인지']),
    FoodItem(category:'용품', label:'반려동물 체중계',
      why:'고양이는 증상을 숨기기 때문에 체중이 가장 먼저 나타나는 신호입니다.',
      query:'반려동물 체중계', check:['최소 눈금이 0.1kg 이하','계량 판이 충분히 넓은지']),
  ];

  static List<FoodItem> itemsFor(Species s) => s == Species.dog ? dog : cat;

  /// 카테고리 목록과 아이콘 이름 (배민 홈처럼 격자로 보여줄 때 사용)
  static const categories = [
    ['사료', '매일 먹는 주식'],
    ['간식', '보상과 영양 보충'],
    ['의류', '보온과 보호'],
    ['장난감', '놀이와 활동'],
    ['위생', '화장실과 청결'],
    ['용품', '생활에 필요한 것'],
  ];

  static List<FoodItem> byCategory(Species s, String category) =>
      itemsFor(s).where((x) => x.category == category).toList();

  // ── 알레르겐 대체 방향 ──
  static const substitutes = {
    '소고기': ['오리', '연어', '사슴', '토끼', '캥거루'],
    '닭고기': ['오리', '연어', '양고기', '칠면조', '토끼'],
    '유제품': ['우유 성분이 없는 간식', '고기 한 가지만 든 육포'],
    '생선': ['오리', '닭고기', '칠면조', '토끼'],
    '양고기': ['오리', '연어', '토끼', '사슴'],
    '밀': ['쌀', '고구마', '감자', '완두'],
    '옥수수': ['쌀', '고구마', '보리', '귀리'],
    '계란': ['계란이 안 든 제품', '고기 한 가지만 든 제품'],
    '콩(대두)': ['고기 위주로 만든 사료', '완두로 만든 사료'],
  };

  /// 등록된 알레르겐에 대한 대체 방향을 돌려준다.
  /// 목록에 없는 알레르겐은 신규 단백질이라는 일반 안내로 대체한다.
  static List<String> substituteFor(String allergen) {
    for (final e in substitutes.entries) {
      if (allergen.contains(e.key) || e.key.contains(allergen)) return e.value;
    }
    return ['처음 먹어보는 고기', '잘게 쪼갠 단백질 사료'];
  }
}
