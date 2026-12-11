// 자동 생성 파일. 수정하지 마세요.
// 원본: noev-app.html 의 DATA 블록
import '../models.dart';

const List<Breed> kBreeds = [
  Breed(species: Species.cat, name: '코리안 숏헤어', group: '단모종', traits: '단모', lifespan: '13~17년', isMix: false, ask: '소변 자세나 횟수가 달라졌을 때 바로 검사가 필요한 신호인지 물어보세요.', risks: [
    Risk('비만과 당뇨', '실내 자유 급식이 겹치면 체중이 서서히 늘고 당뇨 위험으로 이어집니다.'),
    Risk('하부 요로기 질환', '물을 적게 마시는 습성 탓에 배뇨 문제가 반복되기 쉽습니다.'),
    Risk('치주 질환', '세 살 무렵부터 흔하지만 겉으로 잘 드러나지 않습니다.'),
  ]),
  Breed(species: Species.cat, name: '아메리칸 숏헤어', group: '단모종', traits: '단모', lifespan: '15~20년', isMix: false, ask: '심장 초음파를 언제부터 정기적으로 받는 게 좋은지 물어보세요.', risks: [
    Risk('심근증', '초기에는 증상이 거의 없어 정기적인 심장 확인이 권장됩니다.'),
    Risk('비만', '식욕이 좋고 활동량이 줄기 쉬워 체중 관리가 핵심입니다.'),
    Risk('치주 질환', '치석이 빨리 생기는 편입니다.'),
  ]),
  Breed(species: Species.cat, name: '브리티시 숏헤어', group: '단모종', traits: '단모', lifespan: '14~20년', isMix: false, ask: '심장과 신장 초기 검사를 몇 살에 받는 게 좋은지 물어보세요.', risks: [
    Risk('심근증', '이 품종에서 보고가 많고 조용히 진행됩니다.'),
    Risk('다낭성 신장 질환', '유전적으로 신장에 물혹이 생길 수 있습니다.'),
    Risk('비만', '체구가 크고 움직임이 적어 살이 잘 붙습니다.'),
  ]),
  Breed(species: Species.cat, name: '러시안 블루', group: '단모종', traits: '단모', lifespan: '15~20년', isMix: false, ask: '결석 예방을 위해 사료와 물그릇을 어떻게 바꿔야 하는지 물어보세요.', risks: [
    Risk('하부 요로기 질환', '배뇨 문제와 결석이 보고됩니다.'),
    Risk('비만', '식욕 조절이 잘 안 되는 개체가 있습니다.'),
    Risk('치주 질환', '정기적인 구강 확인이 필요합니다.'),
  ]),
  Breed(species: Species.cat, name: '아비시니안', group: '단모종', traits: '단모', lifespan: '12~16년', isMix: false, ask: '눈 검사와 신장 수치 확인을 어떤 주기로 하는 게 좋은지 물어보세요.', risks: [
    Risk('진행성 망막 위축', '시야가 서서히 좁아져 초기에 알아채기 어렵습니다.'),
    Risk('신장 아밀로이드증', '이 품종에서 보고되는 유전 질환입니다.'),
    Risk('치주 질환', '어린 나이부터 치석이 생기는 경우가 많습니다.'),
  ]),
  Breed(species: Species.cat, name: '샴', group: '단모종', traits: '단모', lifespan: '12~20년', isMix: false, ask: '기침이 어느 정도일 때 천식 검사를 받아야 하는지 물어보세요.', risks: [
    Risk('천식과 기관지 질환', '기침과 호흡 곤란이 반복될 수 있습니다.'),
    Risk('사시와 눈 문제', '유전적으로 눈의 정렬 이상이 나타납니다.'),
    Risk('간 아밀로이드증', '이 계열에서 보고되는 유전 질환입니다.'),
  ]),
  Breed(species: Species.cat, name: '오리엔탈 숏헤어', group: '단모종', traits: '단모', lifespan: '12~18년', isMix: false, ask: '심장과 간 수치를 함께 보는 정기 검진 주기를 물어보세요.', risks: [
    Risk('심근증', '샴 계열에서 함께 보고됩니다.'),
    Risk('간 아밀로이드증', '유전적 소인이 알려져 있습니다.'),
    Risk('치주 질환', '좁은 턱 구조로 치석이 잘 생깁니다.'),
  ]),
  Breed(species: Species.cat, name: '벵갈', group: '단모종', traits: '단모', lifespan: '12~16년', isMix: false, ask: '활동량이 많은 품종에서 관절 검사가 언제 필요한지 물어보세요.', risks: [
    Risk('심근증', '활동량이 많아도 심장 문제는 조용히 진행됩니다.'),
    Risk('진행성 망막 위축', '어두운 곳에서 부딪히는 변화가 신호일 수 있습니다.'),
    Risk('슬개골 탈구', '뒷다리를 순간적으로 드는 모습이 나타납니다.'),
  ]),
  Breed(species: Species.cat, name: '봄베이', group: '단모종', traits: '단모', lifespan: '12~16년', isMix: false, ask: '여름철 실내 온도를 어느 정도로 유지해야 하는지 물어보세요.', risks: [
    Risk('심근증', '이 품종에서 보고 빈도가 있습니다.'),
    Risk('코와 얼굴 구조로 인한 호흡 문제', '코가 짧아 더위에 약합니다.'),
    Risk('눈물 과다', '눈 주변 자극이 잦습니다.'),
  ]),
  Breed(species: Species.cat, name: '버미즈', group: '단모종', traits: '단모', lifespan: '14~18년', isMix: false, ask: '물을 많이 마시거나 소변량이 늘었다면 당뇨 검사를 물어보세요.', risks: [
    Risk('당뇨', '이 품종에서 발생 보고가 높은 편입니다.'),
    Risk('두개안면 기형', '자견 시기에 확인이 필요한 유전 항목입니다.'),
    Risk('치주 질환', '구강 관리가 특히 중요합니다.'),
  ]),
  Breed(species: Species.cat, name: '톤키니즈', group: '단모종', traits: '단모', lifespan: '14~18년', isMix: false, ask: '스케일링을 몇 살부터 어떤 주기로 하는 게 좋은지 물어보세요.', risks: [
    Risk('치주 질환', '이 품종에서 특히 빠르게 진행됩니다.'),
    Risk('천식', '기침이 만성화될 수 있습니다.'),
    Risk('심근증', '정기 확인이 권장됩니다.'),
  ]),
  Breed(species: Species.cat, name: '이집션 마우', group: '단모종', traits: '단모', lifespan: '12~15년', isMix: false, ask: '심장 초음파 시작 시기를 물어보세요.', risks: [
    Risk('심근증', '이 품종에서 보고되는 대표 질환입니다.'),
    Risk('천식', '호흡기가 예민한 편입니다.'),
  ]),
  Breed(species: Species.cat, name: '코랫', group: '단모종', traits: '단모', lifespan: '15~20년', isMix: false, ask: '번식 이력과 유전 검사 결과를 확인했는지 물어보세요.', risks: [
    Risk('신경절지질증', '유전 검사로 확인이 가능한 질환입니다.'),
    Risk('심근증', '정기 확인이 권장됩니다.'),
  ]),
  Breed(species: Species.cat, name: '싱가푸라', group: '단모종', traits: '단모', lifespan: '12~15년', isMix: false, ask: '신장 초음파를 몇 살에 받는 게 좋은지 물어보세요.', risks: [
    Risk('다낭성 신장 질환', '신장에 물혹이 생길 수 있습니다.'),
    Risk('출산 시 진통 약화', '번식을 고려한다면 상담이 필요합니다.'),
  ]),
  Breed(species: Species.cat, name: '재패니즈 밥테일', group: '단모종', traits: '단모', lifespan: '12~18년', isMix: false, ask: '꼬리와 척추 구조에 문제가 없는지 확인을 물어보세요.', risks: [
    Risk('척추와 꼬리 구조 이상', '짧은 꼬리와 관련한 확인이 필요합니다.'),
    Risk('비만', '활동적이지만 체중 관리가 필요합니다.'),
  ]),
  Breed(species: Species.cat, name: '맹크스', group: '단모종', traits: '단모', lifespan: '9~14년', isMix: false, ask: '배변 습관에 이상이 있다면 척추 신경 검사를 물어보세요.', risks: [
    Risk('맹크스 증후군', '꼬리를 없게 만드는 유전자가 척추와 신경에도 영향을 줍니다.'),
    Risk('배변과 배뇨 장애', '척추 신경 문제로 변비나 실수가 나타날 수 있습니다.'),
    Risk('관절 문제', '뒷다리 구조 부담이 있습니다.'),
  ]),
  Breed(species: Species.cat, name: '스코티시 폴드', group: '단모종', traits: '단모', lifespan: '11~15년', isMix: false, ask: '점프를 덜 하거나 걷는 모습이 달라졌다면 관절 촬영이 필요한지 물어보세요.', risks: [
    Risk('골연골 이형성증', '접힌 귀를 만드는 유전자가 관절과 뼈에도 함께 영향을 줍니다.'),
    Risk('관절 통증과 운동 기피', '높은 곳에 안 올라가는 변화가 첫 신호일 수 있습니다.'),
    Risk('다낭성 신장 질환', '페르시안 계열 교배 이력으로 함께 보고됩니다.'),
  ]),
  Breed(species: Species.cat, name: '먼치킨', group: '단모종', traits: '단모', lifespan: '12~15년', isMix: false, ask: '높은 곳에서 뛰어내리는 습관을 어디까지 제한해야 하는지 물어보세요.', risks: [
    Risk('척추와 관절 부담', '짧은 다리 구조로 허리에 하중이 몰립니다.'),
    Risk('체중 관리', '조금만 살이 붙어도 관절 부담이 크게 늘어납니다.'),
    Risk('흉곽 기형', '성장기에 확인이 필요합니다.'),
  ]),
  Breed(species: Species.cat, name: '아메리칸 컬', group: '단모종', traits: '단모', lifespan: '13~18년', isMix: false, ask: '귀 청소를 어떤 주기로 어떻게 해야 하는지 물어보세요.', risks: [
    Risk('외이염', '귀 모양 때문에 통풍이 나쁘고 염증이 반복됩니다.'),
    Risk('치주 질환', '정기 구강 확인이 필요합니다.'),
  ]),
  Breed(species: Species.cat, name: '엑조틱 숏헤어', group: '단모종', traits: '단모', lifespan: '12~15년', isMix: false, ask: '신장 초음파와 유전자 검사 시기를 물어보세요.', risks: [
    Risk('다낭성 신장 질환', '페르시안 계열의 대표 유전 질환입니다.'),
    Risk('단두종 호흡 문제', '코가 짧아 호흡과 체온 조절이 불리합니다.'),
    Risk('눈물 과다와 각막 손상', '눈이 돌출되어 자극이 잦습니다.'),
  ]),
  Breed(species: Species.cat, name: '차트룩스', group: '단모종', traits: '단모', lifespan: '12~15년', isMix: false, ask: '관절과 배뇨 상태를 함께 보는 검진이 필요한지 물어보세요.', risks: [
    Risk('슬개골 탈구', '뒷다리 관절 문제가 보고됩니다.'),
    Risk('고관절 이형성', '체구가 단단해 관절 부담이 있습니다.'),
    Risk('하부 요로기 질환', '배뇨 관찰이 권장됩니다.'),
  ]),
  Breed(species: Species.cat, name: '스노슈', group: '단모종', traits: '단모', lifespan: '14~19년', isMix: false, ask: '눈 정렬 이상이 시력에 영향을 주는지 물어보세요.', risks: [
    Risk('사시와 눈 문제', '샴 계열 특성으로 나타납니다.'),
    Risk('치주 질환', '구강 관리가 필요합니다.'),
  ]),
  Breed(species: Species.cat, name: '사바나', group: '단모종', traits: '단모·대형', lifespan: '12~20년', isMix: false, ask: '마취가 필요한 처치 전에 주의할 점이 있는지 물어보세요.', risks: [
    Risk('심근증', '대형 품종에서 보고가 있습니다.'),
    Risk('마취 민감성', '시술 전 반드시 알려야 하는 항목입니다.'),
  ]),
  Breed(species: Species.cat, name: '페르시안', group: '장모종', traits: '장모', lifespan: '12~16년', isMix: false, ask: '신장 초음파나 유전자 검사를 몇 살에 받는 게 좋은지 물어보세요.', risks: [
    Risk('다낭성 신장 질환', '유전적으로 보고 빈도가 높아 조기 확인이 권장됩니다.'),
    Risk('단두종 호흡 문제', '납작한 얼굴 구조 탓에 호흡과 체온 조절이 불리합니다.'),
    Risk('눈물 과다와 각막 손상', '눈이 돌출되어 자극과 염증이 잦습니다.'),
  ]),
  Breed(species: Species.cat, name: '히말라얀', group: '장모종', traits: '장모', lifespan: '12~15년', isMix: false, ask: '신장 검사 시기와 눈 관리 방법을 물어보세요.', risks: [
    Risk('다낭성 신장 질환', '페르시안 계열의 유전 질환입니다.'),
    Risk('단두종 호흡 문제', '더위에 특히 약합니다.'),
    Risk('눈물 과다', '눈 주변 관리가 매일 필요합니다.'),
  ]),
  Breed(species: Species.cat, name: '메인쿤', group: '장모종', traits: '장모·대형', lifespan: '10~13년', isMix: false, ask: '심장 초음파를 언제부터 정기적으로 받는 게 좋은지 물어보세요.', risks: [
    Risk('심근증', '대형 품종에서 보고가 많고 초기에는 증상이 거의 없습니다.'),
    Risk('고관절 이형성', '체구가 크고 무거워 관절 부담이 큽니다.'),
    Risk('척수성 근위축', '유전 검사로 확인이 가능한 항목입니다.'),
  ]),
  Breed(species: Species.cat, name: '노르웨이 숲', group: '장모종', traits: '장모·대형', lifespan: '14~16년', isMix: false, ask: '유전 검사와 심장 검진을 함께 해야 하는지 물어보세요.', risks: [
    Risk('당원병', '유전 검사로 확인이 가능한 질환입니다.'),
    Risk('심근증', '정기 심장 확인이 권장됩니다.'),
    Risk('고관절 이형성', '체중이 늘면 부담이 커집니다.'),
  ]),
  Breed(species: Species.cat, name: '랙돌', group: '장모종', traits: '장모·대형', lifespan: '12~17년', isMix: false, ask: '심근증 유전 검사 결과를 확인했는지 물어보세요.', risks: [
    Risk('심근증', '이 품종의 대표 유전 질환입니다.'),
    Risk('요로 결석', '배뇨 관찰이 중요합니다.'),
    Risk('비만', '순한 성격으로 활동량이 적습니다.'),
  ]),
  Breed(species: Species.cat, name: '라가머핀', group: '장모종', traits: '장모·대형', lifespan: '12~16년', isMix: false, ask: '심장과 신장을 함께 보는 검진 주기를 물어보세요.', risks: [
    Risk('심근증', '랙돌 계열에서 함께 보고됩니다.'),
    Risk('다낭성 신장 질환', '신장 확인이 권장됩니다.'),
    Risk('비만', '체중 관리가 필요합니다.'),
  ]),
  Breed(species: Species.cat, name: '시베리안', group: '장모종', traits: '장모', lifespan: '12~15년', isMix: false, ask: '털이 많아 체중 변화를 확인하는 방법을 물어보세요.', risks: [
    Risk('심근증', '정기 확인이 권장됩니다.'),
    Risk('비만', '털에 가려 체중 변화를 놓치기 쉽습니다.'),
  ]),
  Breed(species: Species.cat, name: '터키시 앙고라', group: '장모종', traits: '장모', lifespan: '12~18년', isMix: false, ask: '소리에 반응이 약하다면 청력 검사가 필요한지 물어보세요.', risks: [
    Risk('선천성 청각 장애', '흰 털과 파란 눈 조합에서 보고됩니다.'),
    Risk('심근증', '정기 확인이 권장됩니다.'),
    Risk('소뇌 이상', '드물게 균형 문제가 나타납니다.'),
  ]),
  Breed(species: Species.cat, name: '터키시 반', group: '장모종', traits: '장모', lifespan: '12~17년', isMix: false, ask: '청력과 심장을 함께 확인해야 하는지 물어보세요.', risks: [
    Risk('선천성 청각 장애', '흰 털 개체에서 보고됩니다.'),
    Risk('심근증', '정기 확인이 권장됩니다.'),
  ]),
  Breed(species: Species.cat, name: '발리니즈', group: '장모종', traits: '장모', lifespan: '12~20년', isMix: false, ask: '눈 검사를 어떤 주기로 받아야 하는지 물어보세요.', risks: [
    Risk('진행성 망막 위축', '시야가 서서히 좁아집니다.'),
    Risk('간 아밀로이드증', '샴 계열의 유전 질환입니다.'),
    Risk('사시', '눈 정렬 이상이 나타납니다.'),
  ]),
  Breed(species: Species.cat, name: '셀커크 렉스', group: '장모종', traits: '곱슬', lifespan: '14~18년', isMix: false, ask: '신장 초음파 시기와 피부 관리법을 물어보세요.', risks: [
    Risk('다낭성 신장 질환', '페르시안 계열 교배 이력으로 보고됩니다.'),
    Risk('심근증', '정기 확인이 권장됩니다.'),
    Risk('피부와 귀 유분', '곱슬 털 특성으로 관리가 필요합니다.'),
  ]),
  Breed(species: Species.cat, name: '소말리', group: '장모종', traits: '장모', lifespan: '12~16년', isMix: false, ask: '눈과 신장 검사를 함께 받아야 하는지 물어보세요.', risks: [
    Risk('진행성 망막 위축', '아비시니안 계열의 유전 질환입니다.'),
    Risk('신장 아밀로이드증', '신장 수치 확인이 권장됩니다.'),
    Risk('치주 질환', '어린 나이부터 관리가 필요합니다.'),
  ]),
  Breed(species: Species.cat, name: '버만', group: '장모종', traits: '장모', lifespan: '13~16년', isMix: false, ask: '심장 검진 시작 시기를 물어보세요.', risks: [
    Risk('심근증', '정기 확인이 권장됩니다.'),
    Risk('선천성 떨림', '자묘 시기에 나타날 수 있습니다.'),
    Risk('비만', '순한 성격으로 활동량이 적습니다.'),
  ]),
  Breed(species: Species.cat, name: '스핑크스', group: '무모·특수', traits: '무모', lifespan: '9~15년', isMix: false, ask: '목욕 주기와 심장 검진 시기를 함께 물어보세요.', risks: [
    Risk('심근증', '이 품종에서 보고 빈도가 높습니다.'),
    Risk('피부 유분과 피부염', '털이 없어 피부에 기름이 쌓입니다.'),
    Risk('체온 조절 어려움', '추위와 햇빛에 모두 약합니다.'),
  ]),
  Breed(species: Species.cat, name: '데본 렉스', group: '무모·특수', traits: '곱슬', lifespan: '9~15년', isMix: false, ask: '목을 들기 힘들어하거나 잘 지치면 근육 검사를 물어보세요.', risks: [
    Risk('데본 렉스 근병증', '근육에 힘이 빠지는 유전 질환입니다.'),
    Risk('슬개골 탈구', '뒷다리 관절 문제가 보고됩니다.'),
    Risk('피부와 귀 유분', '곱슬 털 특성으로 귀지가 많습니다.'),
  ]),
  Breed(species: Species.cat, name: '코니시 렉스', group: '무모·특수', traits: '곱슬', lifespan: '11~15년', isMix: false, ask: '실내 온도와 피부 관리 기준을 물어보세요.', risks: [
    Risk('유전성 탈모', '털이 얇아지거나 빠질 수 있습니다.'),
    Risk('슬개골 탈구', '관절 확인이 권장됩니다.'),
    Risk('체온 조절 어려움', '털이 얇아 추위에 약합니다.'),
  ]),
  Breed(species: Species.cat, name: '라팜', group: '무모·특수', traits: '곱슬', lifespan: '12~15년', isMix: false, ask: '신장 검사와 피부 관리법을 물어보세요.', risks: [
    Risk('다낭성 신장 질환', '신장 확인이 권장됩니다.'),
    Risk('피부 건조', '곱슬 털 특성으로 관리가 필요합니다.'),
  ]),
  Breed(species: Species.cat, name: '피터볼드', group: '무모·특수', traits: '무모', lifespan: '12~15년', isMix: false, ask: '피부 보습과 실내 온도 기준을 물어보세요.', risks: [
    Risk('피부 손상과 자극', '털이 없어 상처와 햇빛에 약합니다.'),
    Risk('체온 조절 어려움', '실내 온도 관리가 필요합니다.'),
  ]),
  Breed(species: Species.cat, name: '믹스묘', group: '믹스', traits: '믹스', lifespan: '개체차 큼', isMix: true, ask: '외모가 닮은 품종이 있다면 그 품종의 검진 항목을 참고해도 되는지 물어보세요.', risks: [
    Risk('체중과 치아 관리', '품종 소인이 뚜렷하지 않아 기본 관리가 가장 중요합니다.'),
    Risk('하부 요로기 질환', '고양이 전반에서 흔한 문제입니다.'),
    Risk('치주 질환', '세 살 이후 정기 확인이 권장됩니다.'),
  ]),
  Breed(species: Species.dog, name: '말티즈', group: '소형견', traits: '소형·장모', lifespan: '12~15년', isMix: false, ask: '뒷다리를 순간적으로 들고 걷는 모습이 있었다면 슬개골 검사를 물어보세요.', risks: [
    Risk('슬개골 탈구', '소형견에서 매우 흔하고 어릴 때부터 관찰이 필요합니다.'),
    Risk('기관 협착', '흥분하거나 목줄을 당길 때 거위 소리 같은 기침이 납니다.'),
    Risk('문맥전신 단락', '자견 시기 성장 부진과 함께 나타날 수 있습니다.'),
  ]),
  Breed(species: Species.dog, name: '푸들 (토이·미니)', group: '소형견', traits: '소형·곱슬', lifespan: '12~15년', isMix: false, ask: '스케일링을 몇 살부터 어떤 주기로 하는 게 좋은지 물어보세요.', risks: [
    Risk('슬개골 탈구', '활동량이 많은 소형견에서 특히 자주 보고됩니다.'),
    Risk('진행성 망막 위축', '어두운 곳에서 부딪히는 변화가 초기 신호일 수 있습니다.'),
    Risk('치주 질환', '작은 턱에 치아가 밀집해 치석이 빨리 생깁니다.'),
  ]),
  Breed(species: Species.dog, name: '포메라니안', group: '소형견', traits: '소형·장모', lifespan: '12~16년', isMix: false, ask: '목줄 대신 하네스를 써야 하는지, 기침이 언제 검사 대상인지 물어보세요.', risks: [
    Risk('기관 협착', '목 부위 구조가 약해 기침이 만성화되기 쉽습니다.'),
    Risk('슬개골 탈구', '체중이 가벼워도 발생 빈도가 높습니다.'),
    Risk('탈모 증후군', '털이 회복되지 않는 형태로 나타날 수 있습니다.'),
  ]),
  Breed(species: Species.dog, name: '치와와', group: '소형견', traits: '초소형', lifespan: '12~18년', isMix: false, ask: '정수리가 닫혔는지, 머리 충격을 얼마나 조심해야 하는지 물어보세요.', risks: [
    Risk('수두증과 천문 미폐쇄', '머리 정수리 뼈가 닫히지 않는 경우가 있습니다.'),
    Risk('슬개골 탈구', '뒷다리 관절 문제가 흔합니다.'),
    Risk('치주 질환', '치아가 밀집해 치석이 빨리 생깁니다.'),
  ]),
  Breed(species: Species.dog, name: '시츄', group: '소형견', traits: '소형·단두', lifespan: '10~16년', isMix: false, ask: '여름철 산책 시간과 온도 기준을 물어보세요.', risks: [
    Risk('단두종 호흡 문제', '코가 짧아 더위와 흥분에 약합니다.'),
    Risk('각막 손상', '눈이 돌출되어 상처가 잘 생깁니다.'),
    Risk('디스크 질환', '허리 부담이 있는 체형입니다.'),
  ]),
  Breed(species: Species.dog, name: '요크셔 테리어', group: '소형견', traits: '초소형·장모', lifespan: '12~16년', isMix: false, ask: '성장이 더디거나 밥 먹고 멍해지면 간 기능 검사를 물어보세요.', risks: [
    Risk('기관 협착', '기침이 반복되기 쉽습니다.'),
    Risk('문맥전신 단락', '이 품종에서 보고가 많은 유전 질환입니다.'),
    Risk('슬개골 탈구', '관절 확인이 권장됩니다.'),
  ]),
  Breed(species: Species.dog, name: '비숑 프리제', group: '소형견', traits: '소형·곱슬', lifespan: '12~15년', isMix: false, ask: '소변에 힘을 주거나 자주 본다면 결석 검사를 물어보세요.', risks: [
    Risk('요로 결석', '옥살산 결석이 자주 보고됩니다.'),
    Risk('아토피 피부염', '가려움이 반복될 수 있습니다.'),
    Risk('슬개골 탈구', '관절 확인이 권장됩니다.'),
  ]),
  Breed(species: Species.dog, name: '닥스훈트', group: '소형견', traits: '소형·장몸통', lifespan: '12~16년', isMix: false, ask: '계단과 소파 이용을 어디까지 막아야 하는지 물어보세요.', risks: [
    Risk('디스크 질환', '긴 허리 구조로 척추 부담이 크고 마비로 이어질 수 있습니다.'),
    Risk('비만', '체중이 늘면 디스크 위험이 직접 올라갑니다.'),
    Risk('치주 질환', '좁고 긴 턱 구조로 치석이 잘 생깁니다.'),
  ]),
  Breed(species: Species.dog, name: '미니어처 핀셔', group: '소형견', traits: '소형', lifespan: '12~16년', isMix: false, ask: '어릴 때 다리를 절었다면 고관절 촬영이 필요한지 물어보세요.', risks: [
    Risk('슬개골 탈구', '활동량이 많아 관절 부담이 큽니다.'),
    Risk('레그 페르테스 병', '자견 시기 다리를 절 수 있습니다.'),
    Risk('백내장', '눈 확인이 권장됩니다.'),
  ]),
  Breed(species: Species.dog, name: '파피용', group: '소형견', traits: '초소형', lifespan: '13~16년', isMix: false, ask: '눈 검사와 스케일링 주기를 함께 물어보세요.', risks: [
    Risk('슬개골 탈구', '관절 확인이 권장됩니다.'),
    Risk('진행성 망막 위축', '시야가 서서히 좁아집니다.'),
    Risk('치주 질환', '치아 관리가 특히 중요합니다.'),
  ]),
  Breed(species: Species.dog, name: '페키니즈', group: '소형견', traits: '소형·단두', lifespan: '12~15년', isMix: false, ask: '코골이와 헐떡임이 수술 대상인지 물어보세요.', risks: [
    Risk('단두종 호흡기 증후군', '코가 매우 짧아 호흡이 힘듭니다.'),
    Risk('각막 궤양', '눈이 돌출되어 상처가 잘 생깁니다.'),
    Risk('디스크 질환', '허리 부담이 큽니다.'),
  ]),
  Breed(species: Species.dog, name: '재패니즈 스피츠', group: '소형견', traits: '소형·장모', lifespan: '12~16년', isMix: false, ask: '눈물 자국이 심할 때 눈물길 검사를 물어보세요.', risks: [
    Risk('슬개골 탈구', '관절 확인이 권장됩니다.'),
    Risk('눈물 과다', '눈 주변 관리가 필요합니다.'),
    Risk('치주 질환', '구강 확인이 필요합니다.'),
  ]),
  Breed(species: Species.dog, name: '퍼그', group: '소형견', traits: '소형·단두', lifespan: '12~15년', isMix: false, ask: '산책 강도와 여름철 외출 기준을 물어보세요.', risks: [
    Risk('단두종 호흡기 증후군', '더위와 흥분에 특히 취약합니다.'),
    Risk('퍼그 뇌염', '이 품종에서 보고되는 신경 질환입니다.'),
    Risk('각막 손상과 비만', '눈 상처와 체중 문제가 함께 옵니다.'),
  ]),
  Breed(species: Species.dog, name: '프렌치 불독', group: '소형견', traits: '소형·단두', lifespan: '10~12년', isMix: false, ask: '여름철 산책 시간과 온도 기준을 어떻게 잡아야 하는지 물어보세요.', risks: [
    Risk('단두종 호흡기 증후군', '더위와 흥분이 응급 상황으로 이어질 수 있습니다.'),
    Risk('척추 기형과 디스크', '짧은 등뼈 구조에서 함께 보고됩니다.'),
    Risk('피부 접힘 염증', '주름 사이가 습해져 염증이 반복됩니다.'),
  ]),
  Breed(species: Species.dog, name: '보스턴 테리어', group: '소형견', traits: '소형·단두', lifespan: '11~15년', isMix: false, ask: '눈 상처를 예방하는 생활 관리법을 물어보세요.', risks: [
    Risk('단두종 호흡 문제', '코가 짧아 더위에 약합니다.'),
    Risk('각막 손상과 백내장', '눈이 돌출되어 자극이 잦습니다.'),
    Risk('슬개골 탈구', '관절 확인이 권장됩니다.'),
  ]),
  Breed(species: Species.dog, name: '미니어처 슈나우저', group: '소형견', traits: '소형', lifespan: '12~15년', isMix: false, ask: '지방 함량이 낮은 사료로 바꿔야 하는지 물어보세요.', risks: [
    Risk('췌장염', '혈중 지질이 높아 기름진 음식에 민감합니다.'),
    Risk('요로 결석', '결석 재발이 잦습니다.'),
    Risk('백내장', '눈 확인이 권장됩니다.'),
  ]),
  Breed(species: Species.dog, name: '웰시 코기', group: '소형견', traits: '소형·장몸통', lifespan: '12~15년', isMix: false, ask: '체중 목표와 계단 사용 기준을 물어보세요.', risks: [
    Risk('디스크 질환', '긴 허리와 짧은 다리 구조로 척추 부담이 큽니다.'),
    Risk('퇴행성 척수병증', '노령에 뒷다리 힘이 빠질 수 있습니다.'),
    Risk('고관절 이형성', '관절 확인이 권장됩니다.'),
  ]),
  Breed(species: Species.dog, name: '잭 러셀 테리어', group: '소형견', traits: '소형', lifespan: '13~16년', isMix: false, ask: '눈이 붉거나 통증이 있으면 응급인지 물어보세요.', risks: [
    Risk('슬개골 탈구', '활동량이 매우 많아 부담이 큽니다.'),
    Risk('수정체 전위', '눈 통증과 시력 문제로 이어질 수 있습니다.'),
    Risk('선천성 청각 장애', '흰 털 개체에서 보고됩니다.'),
  ]),
  Breed(species: Species.dog, name: '시바 이누', group: '소형견', traits: '중소형', lifespan: '12~16년', isMix: false, ask: '가려움이 계절성인지 음식 관련인지 검사로 구분할 수 있는지 물어보세요.', risks: [
    Risk('아토피 피부염', '가려움과 발 핥기가 반복됩니다.'),
    Risk('슬개골 탈구', '관절 확인이 권장됩니다.'),
    Risk('녹내장', '눈 통증과 시력 저하로 이어질 수 있습니다.'),
  ]),
  Breed(species: Species.dog, name: '이탈리안 그레이하운드', group: '소형견', traits: '소형', lifespan: '13~15년', isMix: false, ask: '소파나 침대에서 뛰어내리는 걸 어떻게 막아야 하는지 물어보세요.', risks: [
    Risk('골절', '다리뼈가 가늘어 낙상에 약합니다.'),
    Risk('치주 질환', '치석이 매우 빨리 생깁니다.'),
    Risk('마취 민감성', '시술 전 반드시 알려야 합니다.'),
  ]),
  Breed(species: Species.dog, name: '라사 압소', group: '소형견', traits: '소형·장모', lifespan: '12~15년', isMix: false, ask: '물 마시는 양이 늘었다면 신장 검사를 물어보세요.', risks: [
    Risk('신장 형성 이상', '유전적 신장 문제가 보고됩니다.'),
    Risk('각막 손상', '눈 주변 털 자극이 있습니다.'),
    Risk('슬개골 탈구', '관절 확인이 권장됩니다.'),
  ]),
  Breed(species: Species.dog, name: '카발리에 킹 찰스 스패니얼', group: '소형견', traits: '소형', lifespan: '9~14년', isMix: false, ask: '심장 소리 확인을 어떤 주기로 받아야 하는지 물어보세요.', risks: [
    Risk('승모판 질환', '이 품종의 대표 심장 질환입니다.'),
    Risk('키아리 유사 기형', '목이나 어깨를 긁는 행동으로 나타날 수 있습니다.'),
    Risk('슬개골 탈구', '관절 확인이 권장됩니다.'),
  ]),
  Breed(species: Species.dog, name: '웨스트 하일랜드 화이트 테리어', group: '소형견', traits: '소형', lifespan: '12~16년', isMix: false, ask: '피부 가려움의 원인을 검사로 좁힐 수 있는지 물어보세요.', risks: [
    Risk('아토피 피부염', '이 품종에서 매우 흔합니다.'),
    Risk('폐 섬유화', '노령에 기침과 호흡 곤란이 나타납니다.'),
    Risk('레그 페르테스 병', '자견 시기 절음이 나타날 수 있습니다.'),
  ]),
  Breed(species: Species.dog, name: '비글', group: '중형견', traits: '중형', lifespan: '12~15년', isMix: false, ask: '하루 급여량 기준과 귀 청소 주기를 물어보세요.', risks: [
    Risk('비만', '식욕이 매우 강해 체중 관리가 가장 어렵습니다.'),
    Risk('간질성 발작', '이 품종에서 보고가 있습니다.'),
    Risk('외이염', '귀가 덮여 통풍이 나쁩니다.'),
  ]),
  Breed(species: Species.dog, name: '코커 스패니얼', group: '중형견', traits: '중형·장모', lifespan: '12~15년', isMix: false, ask: '귀 관리 방법과 눈 검진 주기를 물어보세요.', risks: [
    Risk('외이염', '귀가 길고 덮여 염증이 반복됩니다.'),
    Risk('백내장과 녹내장', '눈 확인이 권장됩니다.'),
    Risk('자가면역 질환', '면역 매개 빈혈이 보고됩니다.'),
  ]),
  Breed(species: Species.dog, name: '보더 콜리', group: '중형견', traits: '중형', lifespan: '12~15년', isMix: false, ask: '활동량이 많은 품종의 관절 관리 기준을 물어보세요.', risks: [
    Risk('콜리 눈 이상', '유전 검사로 확인이 가능합니다.'),
    Risk('고관절 이형성', '활동량이 많아 관절 부담이 큽니다.'),
    Risk('간질성 발작', '이 품종에서 보고가 있습니다.'),
  ]),
  Breed(species: Species.dog, name: '샤페이', group: '중형견', traits: '중형', lifespan: '8~12년', isMix: false, ask: '반복되는 발열이 유전 질환인지 검사로 확인할 수 있는지 물어보세요.', risks: [
    Risk('샤페이 열병', '원인 없는 발열과 관절 부종이 반복됩니다.'),
    Risk('피부 접힘 염증', '주름 사이 염증이 반복됩니다.'),
    Risk('안검 내전', '눈꺼풀이 안으로 말려 각막을 자극합니다.'),
  ]),
  Breed(species: Species.dog, name: '바셋 하운드', group: '중형견', traits: '중형·장몸통', lifespan: '10~12년', isMix: false, ask: '체중 목표와 계단 제한 기준을 물어보세요.', risks: [
    Risk('디스크 질환', '긴 허리와 짧은 다리 구조 부담이 큽니다.'),
    Risk('외이염', '귀가 매우 길어 통풍이 나쁩니다.'),
    Risk('관절 문제', '체중 부담이 관절로 갑니다.'),
  ]),
  Breed(species: Species.dog, name: '스탠다드 푸들', group: '중형견', traits: '중대형·곱슬', lifespan: '12~15년', isMix: false, ask: '식사 후 바로 뛰지 않게 해야 하는지, 위염전 신호가 무엇인지 물어보세요.', risks: [
    Risk('고관절 이형성', '관절 확인이 권장됩니다.'),
    Risk('애디슨병', '기운 없음과 구토가 반복될 수 있습니다.'),
    Risk('위염전', '깊은 흉곽 구조에서 응급으로 나타납니다.'),
  ]),
  Breed(species: Species.dog, name: '진돗개', group: '중형견', traits: '중형', lifespan: '12~15년', isMix: false, ask: '털이 빠지고 살이 찐다면 갑상샘 검사를 물어보세요.', risks: [
    Risk('고관절 이형성', '관절 확인이 권장됩니다.'),
    Risk('아토피 피부염', '가려움이 반복될 수 있습니다.'),
    Risk('갑상샘 기능 저하', '털 빠짐과 체중 증가로 나타납니다.'),
  ]),
  Breed(species: Species.dog, name: '삽살개', group: '중형견', traits: '중형·장모', lifespan: '12~15년', isMix: false, ask: '털 관리와 피부 확인 주기를 물어보세요.', risks: [
    Risk('고관절 이형성', '관절 확인이 권장됩니다.'),
    Risk('피부 질환', '긴 털로 통풍이 나빠 염증이 생깁니다.'),
  ]),
  Breed(species: Species.dog, name: '오스트레일리안 셰퍼드', group: '중형견', traits: '중형', lifespan: '12~15년', isMix: false, ask: '약물 유전자 검사를 하고 나서 투약해야 하는지 물어보세요.', risks: [
    Risk('약물 과민성', '특정 약물에 유전적으로 민감할 수 있습니다.'),
    Risk('콜리 눈 이상', '유전 검사가 권장됩니다.'),
    Risk('고관절 이형성', '관절 확인이 권장됩니다.'),
  ]),
  Breed(species: Species.dog, name: '불테리어', group: '중형견', traits: '중형', lifespan: '11~14년', isMix: false, ask: '신장 수치 확인을 정기 검진에 넣어야 하는지 물어보세요.', risks: [
    Risk('신장 질환', '유전적 신장 문제가 보고됩니다.'),
    Risk('선천성 청각 장애', '흰 털 개체에서 보고됩니다.'),
    Risk('피부 알레르기', '가려움이 반복됩니다.'),
  ]),
  Breed(species: Species.dog, name: '차우차우', group: '중형견', traits: '중형·장모', lifespan: '9~15년', isMix: false, ask: '여름철 관리 기준과 눈 수술 필요 여부를 물어보세요.', risks: [
    Risk('안검 내전', '눈꺼풀 구조로 각막이 자극됩니다.'),
    Risk('고관절 이형성', '관절 확인이 권장됩니다.'),
    Risk('열 스트레스', '털이 두꺼워 더위에 매우 약합니다.'),
  ]),
  Breed(species: Species.dog, name: '골든 리트리버', group: '대형견', traits: '대형·장모', lifespan: '10~12년', isMix: false, ask: '몇 살부터 종양 선별 검사를 받는 게 좋은지 물어보세요.', risks: [
    Risk('고관절과 주관절 이형성', '대형견 관절 질환의 대표입니다.'),
    Risk('종양', '림프종과 혈관육종 보고가 많습니다.'),
    Risk('아토피 피부염과 외이염', '가려움과 귀 염증이 반복됩니다.'),
  ]),
  Breed(species: Species.dog, name: '래브라도 리트리버', group: '대형견', traits: '대형', lifespan: '10~13년', isMix: false, ask: '체중 목표와 운동 강도 기준을 물어보세요.', risks: [
    Risk('고관절과 주관절 이형성', '관절 확인이 권장됩니다.'),
    Risk('비만', '식욕이 강해 체중 관리가 핵심입니다.'),
    Risk('운동 유발 허탈', '격한 운동 후 뒷다리에 힘이 빠질 수 있습니다.'),
  ]),
  Breed(species: Species.dog, name: '저먼 셰퍼드', group: '대형견', traits: '대형', lifespan: '9~13년', isMix: false, ask: '잘 먹는데 마른다면 췌장 기능 검사를 물어보세요.', risks: [
    Risk('고관절 이형성', '이 품종의 대표 관절 질환입니다.'),
    Risk('퇴행성 척수병증', '노령에 뒷다리 힘이 빠집니다.'),
    Risk('췌장 외분비 기능 부족', '잘 먹는데 마르고 변이 묽어집니다.'),
  ]),
  Breed(species: Species.dog, name: '시베리안 허스키', group: '대형견', traits: '대형', lifespan: '12~15년', isMix: false, ask: '눈 검진을 몇 살부터 받아야 하는지 물어보세요.', risks: [
    Risk('유전성 눈 질환', '백내장과 각막 질환이 보고됩니다.'),
    Risk('아연 반응성 피부병', '코와 눈 주변 피부가 벗겨질 수 있습니다.'),
    Risk('고관절 이형성', '관절 확인이 권장됩니다.'),
  ]),
  Breed(species: Species.dog, name: '사모예드', group: '대형견', traits: '대형·장모', lifespan: '12~14년', isMix: false, ask: '신장과 혈당을 정기 검진에 넣어야 하는지 물어보세요.', risks: [
    Risk('유전성 신염', '신장 기능 확인이 권장됩니다.'),
    Risk('고관절 이형성', '관절 확인이 권장됩니다.'),
    Risk('당뇨', '이 품종에서 보고가 있습니다.'),
  ]),
  Breed(species: Species.dog, name: '도베르만', group: '대형견', traits: '대형', lifespan: '10~13년', isMix: false, ask: '수술 전에 혈액 응고 검사를 해야 하는지 물어보세요.', risks: [
    Risk('확장성 심근증', '이 품종의 대표 심장 질환입니다.'),
    Risk('폰 빌레브란트병', '수술 전 확인이 필요한 혈액 응고 질환입니다.'),
    Risk('워블러 증후군', '목 척추 문제로 걸음이 불안해집니다.'),
  ]),
  Breed(species: Species.dog, name: '그레이트 데인', group: '대형견', traits: '초대형', lifespan: '8~10년', isMix: false, ask: '위염전을 예방하는 급여 방법과 응급 신호를 물어보세요.', risks: [
    Risk('위염전', '응급 수술이 필요한 상황으로 이어집니다.'),
    Risk('확장성 심근증', '심장 확인이 권장됩니다.'),
    Risk('골종양', '다리 통증과 절음으로 나타납니다.'),
  ]),
  Breed(species: Species.dog, name: '로트와일러', group: '대형견', traits: '대형', lifespan: '9~12년', isMix: false, ask: '성장기 운동량을 어떻게 조절해야 하는지 물어보세요.', risks: [
    Risk('고관절과 주관절 이형성', '관절 확인이 권장됩니다.'),
    Risk('골종양', '이 품종에서 보고가 많습니다.'),
    Risk('십자인대 파열', '갑작스러운 절음으로 나타납니다.'),
  ]),
  Breed(species: Species.dog, name: '버니즈 마운틴 독', group: '대형견', traits: '초대형·장모', lifespan: '7~10년', isMix: false, ask: '종양 선별 검사를 몇 살부터 받는 게 좋은지 물어보세요.', risks: [
    Risk('조직구성 육종', '이 품종에서 보고가 많은 종양입니다.'),
    Risk('고관절 이형성', '관절 확인이 권장됩니다.'),
    Risk('십자인대 파열', '체중 부담이 큽니다.'),
  ]),
  Breed(species: Species.dog, name: '세인트 버나드', group: '대형견', traits: '초대형', lifespan: '8~10년', isMix: false, ask: '성장기 체중 관리와 여름철 관리 기준을 물어보세요.', risks: [
    Risk('고관절 이형성', '체중 부담이 매우 큽니다.'),
    Risk('골종양', '다리 통증으로 나타납니다.'),
    Risk('열 스트레스', '더위에 매우 약합니다.'),
  ]),
  Breed(species: Species.dog, name: '알래스칸 맬러뮤트', group: '대형견', traits: '대형·장모', lifespan: '10~14년', isMix: false, ask: '피부 문제에 아연 검사가 필요한지 물어보세요.', risks: [
    Risk('고관절 이형성', '관절 확인이 권장됩니다.'),
    Risk('다발성 신경병증', '걸음이 불안해질 수 있습니다.'),
    Risk('아연 반응성 피부병', '피부가 벗겨지는 형태로 나타납니다.'),
  ]),
  Breed(species: Species.dog, name: '그레이하운드', group: '대형견', traits: '대형', lifespan: '10~14년', isMix: false, ask: '마취가 필요한 처치 전에 준비할 것이 있는지 물어보세요.', risks: [
    Risk('마취 민감성', '체지방이 적어 마취 조절이 다릅니다.'),
    Risk('골종양', '다리 통증으로 나타납니다.'),
    Risk('치주 질환', '치석이 매우 빨리 생깁니다.'),
  ]),
  Breed(species: Species.dog, name: '달마시안', group: '대형견', traits: '대형', lifespan: '11~13년', isMix: false, ask: '결석 예방을 위한 사료와 물 급여 방법을 물어보세요.', risks: [
    Risk('선천성 청각 장애', '이 품종에서 보고 빈도가 높습니다.'),
    Risk('요산 결석', '특수한 대사 구조로 결석이 잘 생깁니다.'),
    Risk('아토피 피부염', '가려움이 반복됩니다.'),
  ]),
  Breed(species: Species.dog, name: '아키타', group: '대형견', traits: '대형', lifespan: '10~13년', isMix: false, ask: '갑상샘 수치를 정기 검진에 넣어야 하는지 물어보세요.', risks: [
    Risk('고관절 이형성', '관절 확인이 권장됩니다.'),
    Risk('갑상샘 기능 저하', '털 빠짐과 체중 증가로 나타납니다.'),
    Risk('자가면역 눈 질환', '눈 확인이 권장됩니다.'),
  ]),
  Breed(species: Species.dog, name: '그레이트 피레니즈', group: '대형견', traits: '초대형·장모', lifespan: '10~12년', isMix: false, ask: '성장기 관절 보호를 위한 운동 기준을 물어보세요.', risks: [
    Risk('고관절 이형성', '체중 부담이 큽니다.'),
    Risk('슬개골 문제', '관절 확인이 권장됩니다.'),
    Risk('열 스트레스', '두꺼운 털로 더위에 약합니다.'),
  ]),
  Breed(species: Species.dog, name: '복서', group: '대형견', traits: '대형·단두', lifespan: '10~12년', isMix: false, ask: '심장 검진과 종양 선별을 몇 살부터 받아야 하는지 물어보세요.', risks: [
    Risk('심장 질환', '박서 심근병증이 보고됩니다.'),
    Risk('종양', '피부와 림프 종양 보고가 많습니다.'),
    Risk('단두종 호흡 문제', '더위에 약합니다.'),
  ]),
  Breed(species: Species.dog, name: '믹스견', group: '믹스', traits: '믹스', lifespan: '개체차 큼', isMix: true, ask: '체격과 귀 모양에 맞춰 어떤 검진을 우선해야 하는지 물어보세요.', risks: [
    Risk('체중과 관절 관리', '품종 소인이 뚜렷하지 않아 기본 관리가 가장 중요합니다.'),
    Risk('치주 질환', '견종 전반에서 흔한 문제입니다.'),
    Risk('피부와 귀 관리', '귀 모양과 털 길이에 따라 다릅니다.'),
  ]),
];
