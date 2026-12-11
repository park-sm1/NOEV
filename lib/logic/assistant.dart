import '../models.dart';
import '../data/breeds.dart';
import '../data/conditions.dart';
import '../data/breed_allergy.dart';
import '../data/allergy.dart';
import '../data/food.dart';
import '../data/fees.dart';
import 'cards.dart';

/// NOEV 도우미.
///
/// 이 도우미는 앱 안에 있는 자료에서만 답을 찾습니다.
/// 외부 AI를 부르지 않기 때문에 없는 말을 지어낼 수 없고,
/// 인터넷이 없어도 동작하며, 비용이 들지 않습니다.
///
/// 가장 중요한 규칙: 진단하지 않습니다.
/// "우리 애 이거 무슨 병이야" 같은 질문에는 답을 만들지 않고,
/// 대신 무엇을 기록하고 병원에서 무엇을 물어볼지 안내합니다.
///
/// 나중에 실제 AI 모델을 붙이려면 [answer] 안에서 규칙이 매칭되지 않았을 때
/// 외부 API를 호출하도록 바꾸면 됩니다. 그때도 진단 차단 규칙은 유지해야 합니다.

class AssistantReply {
  final String text;
  final List<String> bullets;
  final String? source;      // 어디서 가져온 답인지
  final List<String> follow; // 이어서 물어볼 만한 것
  final String? route;       // 관련 화면
  final String? warn;        // 주의 문구
  const AssistantReply({
    required this.text,
    this.bullets = const [],
    this.source,
    this.follow = const [],
    this.route,
    this.warn,
  });
}

class Assistant {
  /// 진단을 요구하는 질문인지 확인한다. 이 경우 답을 만들지 않는다.
  static final _diagnose = RegExp(
      r'무슨\s*병|병명|진단|왜\s*아프|어디가\s*아픈|암인가|암일까|죽는|괜찮은\s*건가|괜찮을까|심각한');
  static final _emergency = RegExp(
      r'응급|쓰러|경련|피\s*토|호흡\s*곤란|숨을\s*못|의식|먹었어|삼켰|초콜릿|자일리톨|포도|양파');

  static List<String> starters(Pet? p) {
    if (p == null) return ['이 앱은 뭘 해주나요'];
    final n = p.name;
    return [
      '$n는 뭘 조심해야 해?',
      '접종은 언제 맞아야 해?',
      '무슨 사료가 좋아?',
      '주면 안 되는 음식',
      '진찰료가 얼마야?',
      '가려워하는데 어떻게 해?',
      '병원 갈 때 뭘 챙겨?',
    ];
  }

  static AssistantReply answer(String q, Pet? p) {
    final t = q.trim();
    if (t.isEmpty) {
      return const AssistantReply(text: '무엇이 궁금하신가요?');
    }

    // ── 0. 응급 상황은 무엇보다 먼저 ──
    if (_emergency.hasMatch(t)) {
      return const AssistantReply(
        text: '지금 급한 상황이라면 앱을 보지 마시고 바로 병원에 연락하세요.',
        bullets: [
          '무엇을, 언제, 얼마나 먹었는지 메모하거나 포장지를 챙기세요',
          '토하게 만드는 처치는 위험할 수 있어 임의로 하지 마세요',
          '야간이면 24시간 진료 병원을 먼저 찾으세요',
        ],
        route: 'clinic',
        warn: '증상이 없어 보여도 시간이 지나 나타나는 경우가 있습니다.',
        follow: ['근처 병원 찾기', '주면 안 되는 음식'],
      );
    }

    // ── 1. 진단 요구는 답하지 않는다 ──
    if (_diagnose.hasMatch(t)) {
      return AssistantReply(
        text: '무슨 병인지는 저도, 앱도 판단할 수 없어요. 그건 아이를 직접 본 수의사만 알 수 있습니다.',
        bullets: [
          '대신 이렇게 하면 진료가 훨씬 정확해져요',
          '언제부터 그런지 날짜를 적어두세요',
          '어느 부위인지, 하루 몇 번인지 기록하세요',
          '사진을 함께 남기면 변화를 비교할 수 있어요',
        ],
        source: 'NOEV는 진단하지 않습니다',
        route: 'log',
        follow: ['병원 갈 때 뭘 챙겨?', '가려워하는데 어떻게 해?'],
      );
    }

    if (p == null) {
      return const AssistantReply(
          text: '아이를 먼저 등록해 주시면 그 아이에 맞춰 답해드릴 수 있어요.');
    }

    final breed = PetLogic.breedOf(p.species, p.breedName);
    final name = p.name;
    final isCat = p.species == Species.cat;

    // ── 2. 품종이 조심할 것 ──
    if (RegExp(r'조심|주의|잘\s*걸리|취약|약한|소인|유전|품종').hasMatch(t)) {
      final risks = PetLogic.risksOf(p);
      final bp = breedAllergyOf(p.species, p.breedName);
      if (risks.isEmpty && bp == null) {
        return AssistantReply(
          text: '$name의 품종을 알려주시면 그 품종이 잘 겪는 문제를 알려드릴 수 있어요.',
          route: 'editPet',
          follow: ['접종은 언제 맞아야 해?', '무슨 사료가 좋아?'],
        );
      }
      return AssistantReply(
        text: '${PetLogic.breedLabel(p)}에서 자주 보고되는 건 이런 것들이에요.',
        bullets: [
          ...risks.take(4).map((r) => '${r.name} — ${r.why}'),
          if (bp != null && bp.documented) '피부 쪽으로는 ${bp.conditions.join(', ')} 보고가 있어요',
        ],
        source: '품종 가이드',
        route: 'guide',
        warn: '해당된다고 반드시 생기는 건 아니에요. 미리 알아두면 빨리 알아챌 수 있다는 뜻입니다.',
        follow: ['가려워하는데 어떻게 해?', '무슨 사료가 좋아?', '병원 갈 때 뭘 챙겨?'],
      );
    }

    // ── 3. 접종 ──
    if (RegExp(r'접종|백신|예방주사|주사').hasMatch(t)) {
      final vax = isCat
          ? ['종합백신과 광견병이 꼭 맞아야 하는 백신이에요',
             '종합백신은 생후 16주 미만이면 8~12주에 시작해 3주 간격으로 3회',
             '광견병은 생후 12주 이후에 맞고, 법에 따라 매년 한 번 맞아야 해요',
             '백혈병 백신은 밖에 나가거나 다른 고양이와 지내면 권장돼요']
          : ['종합백신과 광견병이 꼭 맞아야 하는 백신이에요',
             '종합백신은 생후 6~8주에 시작해 2~4주 간격으로 반복해요',
             '광견병은 생후 12주 이후에 맞고, 법에 따라 매년 한 번 맞아야 해요',
             '켄넬코프는 다른 개와 접촉이 많으면 권장돼요'];
      return AssistantReply(
        text: p.vaxHistory == VaxHistory.unknown
            ? '$name의 접종 이력이 아직 등록되어 있지 않아요. 이력을 모르면 다시 맞아야 하는지는 수의사만 판단할 수 있어서, 앱이 시기를 계산하지 않고 있어요.'
            : '${isCat ? '고양이' : '강아지'} 접종은 이렇게 진행돼요.',
        bullets: vax,
        source: '예방접종 안내',
        route: 'guide',
        warn: '접종 후에는 병원에서 30분, 집에서 2시간 정도 지켜봐 주세요. 매년 맞던 백신에서도 갑자기 반응이 나타날 수 있어요.',
        follow: ['접종 후에 뭘 봐야 해?', '진찰료가 얼마야?'],
      );
    }

    // ── 4. 접종 후 반응 ──
    if (RegExp(r'접종\s*후|맞고\s*나서|주사\s*맞고|부작용|이상\s*반응').hasMatch(t)) {
      return AssistantReply(
        text: '접종 후에는 이 순서로 지켜보시면 돼요.',
        bullets: AllergyData.vaccineWatch.map((w) => '${w[0]} — ${w[1]}').toList(),
        source: '접종 후 관찰',
        route: 'medical',
        warn: '얼굴이 붓거나, 반복해서 토하거나, 숨쉬기 힘들어하면 지켜보지 말고 바로 병원에 연락하세요.',
        follow: ['근처 병원 찾기', '가려워하는데 어떻게 해?'],
      );
    }

    // ── 5. 사료·간식 ──
    if (RegExp(r'사료|먹이|간식|밥|급여|무슨\s*거\s*먹|뭘\s*먹').hasMatch(t)) {
      final age = PetLogic.ageYears(p);
      final stage = FoodData.stageOf(p.species, age, breed?.group);
      final info = FoodData.infoOf(p.species, stage);
      final allergens = p.allergies
          .where((a) => a.status != AllergyStatus.ruled_out && a.kind == '식이')
          .map((a) => a.trigger)
          .toList();
      return AssistantReply(
        text: '$name는 지금 ${info.label}이에요. ${info.focus}',
        bullets: [
          ...info.needs,
          if (allergens.isNotEmpty)
            '${allergens.join(', ')} 알레르기가 등록되어 있어서, 성분표에 이 재료가 없는지 꼭 확인하세요',
        ],
        source: '사료와 용품',
        route: 'shop',
        warn: '브랜드보다 성분표를 보세요. 맨 앞에 적힌 재료가 무엇인지가 가장 중요해요.',
        follow: ['주면 안 되는 음식', '가려워하는데 어떻게 해?'],
      );
    }

    // ── 6. 금지 음식 ──
    if (RegExp(r'주면\s*안|먹으면\s*안|위험한\s*음식|금지|독').hasMatch(t)) {
      final tox = AllergyData.toxicFor(p.species);
      return AssistantReply(
        text: '${isCat ? '고양이' : '강아지'}에게 주면 안 되는 것들이에요.',
        bullets: tox.take(6).map((x) => '${x.name} — ${x.reason}').toList(),
        source: '알레르기와 음식',
        route: 'allergy',
        warn: '이미 먹었다면 증상이 없어도 바로 병원에 연락하세요. 포장지를 챙겨 가면 판단이 빨라집니다.',
        follow: ['근처 병원 찾기', '무슨 사료가 좋아?'],
      );
    }

    // ── 7. 가려움·알레르기 ──
    if (RegExp(r'가려|긁|핥|알러지|알레르기|피부|털\s*빠|발진|두드러기').hasMatch(t)) {
      return AssistantReply(
        text: '가려움이 반복될 때는 이 순서로 하시면 진료가 훨씬 정확해져요.',
        bullets: [
          '지금 먹는 것을 전부 적어두세요 — 사료 이름이 아니라 성분표의 고기 종류를요',
          '간식, 영양제, 치약에 들어간 맛까지 포함해서요',
          '어느 부위를 언제부터 긁는지 사진과 함께 기록하세요',
          '병원에 가기 전에 사료를 임의로 바꾸지 마세요 — 원인을 알 수 없게 됩니다',
        ],
        source: '알레르기와 음식',
        route: 'allergy',
        warn: '알레르기를 일으키는 건 대부분 고기 속 단백질이에요. 몇 년째 잘 먹던 사료라도 어느 날 갑자기 원인이 될 수 있습니다.',
        follow: ['병원에서 뭘 물어봐?', '무슨 사료가 좋아?'],
      );
    }

    // ── 8. 진료비 ──
    if (RegExp(r'비용|얼마|가격|진료비|돈|수술비').hasMatch(t)) {
      final items = FeeData.items.take(5).toList();
      return AssistantReply(
        text: '공개된 조사 자료 기준으로 전국 평균은 이래요.',
        bullets: items
            .map((i) => '${i.name} — ${i.average.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]},')}원')
            .toList(),
        source: '농림축산식품부 2025년 조사',
        route: 'fees',
        warn: '평균은 참고용이에요. 초진료는 병원에 따라 최저 1,000원부터 최고 61,000원까지 차이가 났습니다. 수술비는 공개 항목이 아니라 값이 없어요.',
        follow: ['근처 병원 찾기', '보험은 어때?'],
      );
    }

    // ── 9. 보험 ──
    if (RegExp(r'보험').hasMatch(t)) {
      final age = PetLogic.ageYears(p);
      return AssistantReply(
        text: age == null
            ? '나이를 알려주시면 가입 가능한 시기인지 함께 알려드릴 수 있어요.'
            : age >= 8
                ? '만 8세를 넘으면 새로 가입을 받지 않는 상품이 많아요. 조건을 먼저 확인해 보세요.'
                : '지금은 대부분의 상품에 가입할 수 있는 나이예요.',
        bullets: [
          '가입 가능 나이 — 보통 생후 2개월부터 만 8세 전후까지',
          '보장 범위 — 통원·입원·수술 중 어디까지인지',
          '자기부담금 — 보통 20~30%, 건당 최소 금액도 확인',
          '보장 제외 — 가입 전부터 있던 병은 대개 보장되지 않아요',
          '대기 기간 — 가입하고 바로 보장되지 않습니다',
        ],
        source: '반려동물 보험',
        route: 'insurance',
        warn: 'NOEV는 보험을 비교하거나 추천하지 않아요. 어떤 조건을 확인해야 하는지만 정리해 드립니다.',
        follow: ['진찰료가 얼마야?'],
      );
    }

    // ── 10. 병원 준비 ──
    if (RegExp(r'병원|진료|가기\s*전|챙겨|준비|물어').hasMatch(t)) {
      final wc = PetLogic.weightChange(p);
      return AssistantReply(
        text: '진료 준비 카드를 만들면 지금까지 기록이 한 장으로 정리돼요.',
        bullets: [
          if (wc != null)
            '체중이 ${wc.days}일 동안 ${wc.from.toStringAsFixed(1)}kg에서 ${wc.to.toStringAsFixed(1)}kg으로 변했어요',
          '최근 증상과 복용약이 함께 담깁니다',
          '접종 이력과 진료 내역도 들어가요 — 처음 가는 병원에서도 보여드릴 수 있어요',
          '물어볼 질문을 미리 담아두면 진료실에서 빠뜨리지 않아요',
        ],
        source: '진료 준비 카드',
        route: 'report',
        follow: ['근처 병원 찾기', '진찰료가 얼마야?'],
      );
    }

    // ── 11. 미용 ──
    if (RegExp(r'미용|목욕|털\s*깎|그루밍|빗').hasMatch(t)) {
      return AssistantReply(
        text: '미용실을 찾으실 때 확인하면 좋은 것들이에요.',
        bullets: [
          '우리 아이 털 종류를 다뤄본 곳인지 물어보세요',
          '노령이거나 심장·호흡기 문제가 있으면 미리 알리세요 — 미용 중 스트레스가 큽니다',
          '피부가 예민하면 쓰는 샴푸를 물어보세요',
          '미용 후 피부가 붉어지거나 긁으면 기록해 두세요',
        ],
        source: '미용실 찾기',
        route: 'grooming',
        follow: ['가려워하는데 어떻게 해?'],
      );
    }

    // ── 11-2. 산책 모임 ── (펫시터의 '산책 대행'보다 먼저 본다)
    if (RegExp(r'산책\s*(친구|모임|메이트|같이)|같이\s*산책|놀이터|목줄|입마개|사회성|다른\s*개').hasMatch(t) &&
        !RegExp(r'산책\s*대행').hasMatch(t)) {
      return const AssistantReply(
        text: '동네에서 같이 산책할 친구를 찾고, 작은 모임으로 천천히 친해지는 기능이에요.',
        bullets: [
          '외출할 때는 목줄이나 가슴줄을 2m 이내로, 인식표와 배변봉투는 꼭 챙겨요 (동물보호법)',
          '처음 만나면 상대 보호자에게 먼저 묻고, 나란히 걷다가 짧게 인사시켜요',
          '예민한 아이는 2~3마리 작은 모임, 천천히 걷는 모임부터 권해요',
          '기본 접종이 끝나기 전이거나 아픈 날은 쉬어 가요',
        ],
        source: '산책 친구',
        route: 'walk',
        warn: '지금은 이 기기에서 만든 모임만 보이고, NOEV가 참여자 신원을 확인하지 않아요. 공개된 장소에서 만나 주세요.',
        follow: ['접종은 뭘 맞아야 해?'],
      );
    }

    // ── 12. 펫시터 ──
    if (RegExp(r'펫시터|돌봄|맡기|산책\s*대행|봐줄').hasMatch(t)) {
      return const AssistantReply(
        text: '집을 비울 때 아이를 돌봐줄 사람을 찾는 기능이에요.',
        bullets: [
          '공고를 올리거나 다른 보호자의 공고를 볼 수 있어요',
          '맡기기 전에 자격과 경험을 꼭 확인하세요',
          '먹는 약, 알레르기, 급여 시간을 문서로 전달하세요',
          '진료 준비 카드를 그대로 보여주면 편합니다',
        ],
        source: '펫시터',
        route: 'sitter',
        warn: '현재는 게시판 형태이고 NOEV가 신원을 확인하거나 중개하지 않습니다.',
        follow: ['병원 갈 때 뭘 챙겨?'],
      );
    }

    // ── 12-2. 장례와 작별 ──
    if (RegExp(r'장례|화장|무지개|떠나|죽으면|사망|납골|유골|말소').hasMatch(t)) {
      return const AssistantReply(
        text: '많이 힘드시겠습니다. 서두르지 않으셔도 되지만, 알아두시면 좋은 것들이 있어요.',
        bullets: [
          '법으로 정해진 방법은 동물장묘업 등록 시설, 동물병원 위탁, 생활폐기물 봉투 세 가지예요',
          '마당이나 산에 묻는 것은 내 땅이라도 금지되어 있어요',
          '동물등록을 하셨다면 30일 안에 말소신고를 해야 해요',
          '업체가 등록된 곳인지 국가동물보호정보시스템에서 확인할 수 있어요',
        ],
        source: '작별 안내',
        route: 'farewell',
        warn: '기한 안에 말소신고를 하지 않으면 과태료가 부과될 수 있어요. 슬픔 속에서 놓치기 쉬운 부분이라 알려드립니다.',
      );
    }

    // ── 13. 기록 방법 ──
    if (RegExp(r'기록|어떻게\s*써|사용법|쓰는\s*법|체중').hasMatch(t)) {
      return AssistantReply(
        text: '기록은 하루 10초면 끝나요. 체중부터 시작하시면 돼요.',
        bullets: [
          '체중은 2주에 한 번이면 충분해요 — 변화를 보는 게 목적이라서요',
          '증상은 그날 바로 남기는 게 가장 정확해요',
          '사진을 붙이면 나중에 비교할 수 있어요',
          '쌓인 기록은 진료 준비 카드로 자동 정리됩니다',
        ],
        source: '기록',
        route: 'log',
        follow: ['병원 갈 때 뭘 챙겨?'],
      );
    }

    // ── 14. 이 앱 소개 ──
    if (RegExp(r'앱|노에브|NOEV|뭘\s*해|무슨\s*앱|기능').hasMatch(t)) {
      return const AssistantReply(
        text: 'NOEV는 진료실에서 말문이 막히지 않도록 돕는 앱이에요.',
        bullets: [
          '품종에 맞는 건강 정보를 미리 알려드려요',
          '매일의 기록을 한 줄로 남길 수 있어요',
          '병원 갈 때 그 기록이 한 장으로 정리됩니다',
          '근처 병원, 진료비, 사료, 보험 정보도 함께 봐요',
        ],
        warn: '진단이나 치료는 하지 않아요. 수의사에게 무엇을 물어볼지 준비하는 것이 이 앱의 역할입니다.',
        follow: ['뭘 조심해야 해?', '병원 갈 때 뭘 챙겨?'],
      );
    }

    // ── 15. 못 알아들었을 때 ──
    // 외부 AI를 붙인다면 이 자리에서 호출합니다.
    return AssistantReply(
      text: '그 질문은 아직 제가 답할 수 있는 범위 밖이에요. 앱 안에 있는 자료로만 답하고 있어서요.',
      bullets: const [
        '지금 답해드릴 수 있는 것들이에요',
      ],
      follow: starters(p),
    );
  }
}
