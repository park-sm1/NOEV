// 동물병원 진료비 참고 자료
//
// 출처: 농림축산식품부 「전국 동물병원 진료비 현황조사」 (2025년 12월 22일 발표)
//   조사 대상: 전국 동물병원 3,950개소
//   조사 수행: 대한수의사회 · 한국소비자연맹
//   공개 항목: 진료비 게시 의무 20종
//   공개 시스템: 동물병원 진료비 조사·공개 시스템 (animalclinicfee.or.kr)
//
// 아래 평균·최저·최고 값은 위 발표의 전국 값이다.
// 최저와 최고는 2026년 10월 국정감사에서 농식품부 제출 자료로 다시 확인된 값과 일치한다.
//
// 지켜야 할 원칙
//   1. 이 값은 전국 "평균"과 "범위"이며 특정 병원의 가격이 아니다.
//      실제 금액은 병원이 게시한 가격이나 공개 시스템에서 확인해야 한다.
//   2. 수술·마취·스케일링·중성화 등은 게시 의무 항목이 아니어서 조사값이 없다.
//      추정치를 만들어 넣지 않는다.
//   3. 새 조사가 발표되면 이 파일의 숫자와 surveyLabel 만 바꾸면 화면 전체가 따라온다.
//      발표 전에 숫자를 미리 고치지 않는다.

/// 어떤 동물에 해당하는 항목인지. both 는 구분 없이 조사된 항목이다.
enum FeeFor { both, dog, cat }

class FeeItem {
  final String category;
  final String name;
  final FeeFor target;
  final int average; // 전국 평균 (원)
  final int min;     // 조사된 최저가 (원)
  final int max;     // 조사된 최고가 (원)
  final String? note;
  const FeeItem(this.category, this.name, this.average, this.min, this.max,
      {this.target = FeeFor.both, this.note});

  /// 최고가가 최저가의 몇 배인지
  double get ratio => max / min;

  /// 61배, 9.4배처럼 읽기 좋게
  String get ratioLabel {
    final r = ratio;
    final rounded = (r * 10).round() / 10;
    return rounded == rounded.roundToDouble()
        ? '${rounded.round()}배'
        : '${rounded.toStringAsFixed(1)}배';
  }
}

class FeeData {
  static const surveyLabel = '농림축산식품부 2025년 조사 · 전국 평균';
  static const surveyDetail = '전국 동물병원 3,950개소 대상 · 2025년 12월 22일 발표';
  static const surveyBy = '조사 수행: 대한수의사회 · 한국소비자연맹';
  static const officialSite = 'https://www.animalclinicfee.or.kr';
  static const officialName = '동물병원 진료비 조사·공개 시스템';

  static const items = <FeeItem>[
    // ── 진찰·상담 ──
    FeeItem('진찰·상담', '초진 진찰료', 10520, 1000, 61000,
        note: '전년 대비 2.2% 상승'),
    FeeItem('진찰·상담', '재진 진찰료', 8457, 1000, 61000),
    FeeItem('진찰·상담', '상담료', 10283, 1000, 110000,
        note: '전년 대비 6.5% 상승 · 조사 항목 중 격차가 가장 큼'),

    // ── 입원 ──
    FeeItem('입원', '입원비 (개)', 65040, 10000, 330000,
        target: FeeFor.dog, note: '1일 기준'),
    FeeItem('입원', '입원비 (고양이)', 56417, 10000, 200000,
        target: FeeFor.cat, note: '1일 기준'),

    // ── 예방접종 ──
    FeeItem('예방접종', '종합백신 (개)', 26337, 7500, 60000,
        target: FeeFor.dog, note: '1회 접종'),
    FeeItem('예방접종', '종합백신 (고양이)', 39478, 8000, 75000,
        target: FeeFor.cat, note: '1회 접종 · 전년 대비 1.2% 하락'),
    FeeItem('예방접종', '광견병 백신', 24803, 5000, 70000),
    FeeItem('예방접종', '켄넬코프 백신', 22666, 5000, 55000,
        target: FeeFor.dog),
    FeeItem('예방접종', '코로나바이러스 백신 (개)', 22266, 5000, 45000,
        target: FeeFor.dog),
    FeeItem('예방접종', '인플루엔자 백신', 34931, 8000, 60000,
        target: FeeFor.dog),

    // ── 혈액검사 ──
    FeeItem('혈액검사', '전혈구 검사', 35973, 10000, 150000,
        note: '전년 대비 10.6% 하락'),
    FeeItem('혈액검사', '혈액화학 검사', 86502, 30000, 250000,
        note: '2025년부터 조사'),
    FeeItem('혈액검사', '전해질 검사', 33506, 10000, 120000,
        note: '2025년부터 조사'),

    // ── 영상검사 ──
    FeeItem('영상검사', '방사선(엑스레이) 촬영', 46917, 10000, 250000,
        note: '전년 대비 8.3% 상승'),
    FeeItem('영상검사', '초음파 촬영', 65610, 10000, 325000,
        note: '2025년부터 조사'),
    FeeItem('영상검사', 'CT 촬영', 601333, 257000, 1500000,
        note: '2025년부터 조사'),
    FeeItem('영상검사', 'MRI 촬영', 722789, 400000, 1600000,
        note: '2025년부터 조사'),

    // ── 예방약 ──
    FeeItem('예방약', '심장사상충 예방', 16542, 1000, 90000,
        note: '2025년부터 조사'),
    FeeItem('예방약', '외부기생충 예방', 18927, 5000, 50000,
        note: '2025년부터 조사'),
    FeeItem('예방약', '광범위 구충 예방', 3960, 400, 42000,
        note: '2025년부터 조사'),
  ];

  /// 게시 의무 항목이 아니어서 조사값이 없는 것들.
  /// 금액을 지어내지 않고 "없다"는 사실을 그대로 보여준다.
  static const notDisclosed = <String>[
    '수술비 (슬개골, 디스크, 종양 제거 등)',
    '마취비',
    '치과 스케일링 · 발치',
    '중성화 수술',
    '응급 처치',
    '수액 · 주사 처치',
    '처방약 값 전체',
  ];

  /// 병원에 가기 전에 물어보면 좋은 것. 질문 목록에 바로 담을 수 있다.
  static const askBefore = <String>[
    '오늘 진료에서 진찰료 말고 추가로 나올 수 있는 비용이 있나요?',
    '검사를 한다면 어떤 검사이고 각각 얼마인가요?',
    '수술이 필요하다면 수술비, 마취비, 입원비, 수술 전 검사비가 각각 얼마인가요?',
    '예상 금액보다 더 나올 수 있는 경우는 어떤 때인가요?',
    '진료비 내역서를 항목별로 받을 수 있나요?',
  ];

  static List<String> get categories {
    final out = <String>[];
    for (final i in items) {
      if (!out.contains(i.category)) out.add(i.category);
    }
    return out;
  }

  /// 개 · 고양이로 걸러서 보여줄 때 쓴다. both 항목은 항상 포함한다.
  static List<FeeItem> of(FeeFor? f) => f == null || f == FeeFor.both
      ? items
      : items
          .where((i) => i.target == FeeFor.both || i.target == f)
          .toList();

  /// 격차가 큰 순서
  static List<FeeItem> get widestGap =>
      [...items]..sort((a, b) => b.ratio.compareTo(a.ratio));

  /// 특정 질환의 비용 안내에서 참조할 항목을 찾는다.
  static List<FeeItem> forKeywords(List<String> keywords) => items
      .where((i) => keywords.any((k) => i.name.contains(k)))
      .toList();
}
