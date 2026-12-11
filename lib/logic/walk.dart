// 산책 모임 판단 로직.
//
// 화면에서 쓰는 판단은 전부 여기에 모은다.
//   sizeOf     — 우리 아이 크기 (직접 고른 값 > 품종 > 최근 체중)
//   readiness  — 모임에 나가기 전 점검 (등록 · 접종 · 사회성 · 맹견 · 나이 · 체형)
//   fit        — 모임 하나가 우리 아이와 맞는지, 이유와 함께
//   sortByFit  — 맞는 모임을 위로
//
// 원칙
//   판단은 "참고"까지만 한다. 맞지 않는 모임도 숨기지 않고 이유만 보여준다.
//   법으로 정해진 것(목줄 2m, 인식표, 배설물, 맹견 의무)은 그대로 적고,
//   행동 지침은 "권해요"로 쓴다. 의학적 판단(접종 시기 등)은 병원에 확인하게 한다.

import '../models.dart';
import 'cards.dart';

enum FitLevel { good, warn, info }

class FitNote {
  final FitLevel level;
  final String text;
  const FitNote(this.level, this.text);
}

class WalkFit {
  final List<FitNote> notes;
  const WalkFit(this.notes);
  int get goods => notes.where((n) => n.level == FitLevel.good).length;
  int get warns => notes.where((n) => n.level == FitLevel.warn).length;

  /// 정렬용 점수. 맞는 이유는 더하고, 주의할 이유는 더 크게 뺀다.
  int get score => goods * 2 - warns * 3;
}

class ReadyItem {
  final FitLevel level;
  final String title;
  final String detail;
  final String? action; // 화면에서 연결할 곳: info, vaccine, register
  const ReadyItem(this.level, this.title, this.detail, {this.action});
}

class WalkLogic {
  // 동물보호법 시행규칙 제2조의 맹견 5종 (그 잡종 포함)
  static const _restricted = [
    '도사',
    '핏불',
    '아메리칸 스태퍼드셔',
    '스태퍼드셔 불',
    '로트와일러',
  ];

  static String sizeLabel(DogSize s) => switch (s) {
        DogSize.small => '소형',
        DogSize.medium => '중형',
        DogSize.large => '대형',
      };

  static String socialLabel(Social s) => switch (s) {
        Social.friendly => '다른 개와 잘 어울려요',
        Social.shy => '낯을 가려요',
        Social.careful => '다른 개에게 예민해요',
        Social.unknown => '아직 모르겠어요',
      };

  static String paceLabel(WalkPace p) => switch (p) {
        WalkPace.easy => '천천히',
        WalkPace.normal => '보통',
        WalkPace.active => '활발하게',
      };

  static String sizesLabel(List<DogSize> s) => s.isEmpty || s.length == 3
      ? '크기 무관'
      : s.map(sizeLabel).join('·');

  static const _wd = ['월', '화', '수', '목', '금', '토', '일'];

  /// 11월 28일 (금) 오전 7:30
  static String timeLabel(DateTime t) {
    final h = t.hour;
    final ampm = h < 12 ? '오전' : '오후';
    final hh = h % 12 == 0 ? 12 : h % 12;
    final mm = t.minute.toString().padLeft(2, '0');
    return '${t.month}월 ${t.day}일 (${_wd[t.weekday - 1]}) $ampm $hh:$mm';
  }

  /// 매주 금요일 오전 7:30
  static String repeatLabel(WalkMeetup m) {
    if (m.repeat == WalkRepeat.once) return timeLabel(m.nextTime());
    final t = m.nextTime();
    final h = t.hour;
    final ampm = h < 12 ? '오전' : '오후';
    final hh = h % 12 == 0 ? 12 : h % 12;
    final mm = t.minute.toString().padLeft(2, '0');
    return '매주 ${_wd[t.weekday - 1]}요일 $ampm $hh:$mm';
  }

  /// 우리 아이 크기와 그렇게 본 근거
  static ({DogSize? size, String basis}) sizeOf(Pet p) {
    if (p.sizeOverride != null) {
      return (size: p.sizeOverride, basis: '직접 고른 크기');
    }
    final b = PetLogic.breedOf(p.species, p.breedName);
    if (b != null && !b.isMix) {
      final s = switch (b.group) {
        '소형견' => DogSize.small,
        '중형견' => DogSize.medium,
        '대형견' => DogSize.large,
        _ => null,
      };
      if (s != null) return (size: s, basis: '품종 기준');
    }
    final w = PetLogic.lastWeight(p)?.num;
    if (w != null) {
      final s = w < 10
          ? DogSize.small
          : (w < 25 ? DogSize.medium : DogSize.large);
      return (size: s, basis: '최근 체중 ${w.toStringAsFixed(1)}kg 기준');
    }
    return (size: null, basis: '품종이나 체중을 알면 자동으로 정해져요');
  }

  static bool isRestricted(Pet p) {
    final n = '${p.breedName ?? ''} ${p.breedFreeText ?? ''}';
    return _restricted.any(n.contains);
  }

  static bool _shortNose(Pet p) =>
      (PetLogic.breedOf(p.species, p.breedName)?.traits ?? '').contains('단두');

  static ({bool overdue, bool any}) vaccineState(Pet p) {
    final now = DateTime.now();
    final overdue = p.tasks.any((t) =>
        t.type == CareType.vaccine &&
        !t.done &&
        t.due != null &&
        t.due!.isBefore(now));
    final any = p.vaccines.isNotEmpty ||
        p.tasks.any((t) => t.type == CareType.vaccine && t.done);
    return (overdue: overdue, any: any);
  }

  /// 생후 4개월 미만이면 아직 기본 접종 중일 가능성이 높다.
  /// 정확한 시기는 병원마다 다르므로 "확인하세요"로만 안내한다.
  static bool _young(Pet p) {
    final a = PetLogic.ageYears(p);
    return a != null && a < 4 / 12;
  }

  static bool _senior(Pet p) {
    final a = PetLogic.ageYears(p);
    return a != null && a >= 10;
  }

  /// 모임에 나가기 전 점검표
  static List<ReadyItem> readiness(Pet p) {
    final out = <ReadyItem>[];

    out.add((p.regNo ?? '').isNotEmpty
        ? const ReadyItem(FitLevel.good, '동물등록', '등록번호가 저장돼 있어요. 인식표에도 같은 번호가 적혀 있는지 확인하세요.')
        : const ReadyItem(FitLevel.warn, '동물등록',
            '등록번호가 비어 있어요. 2개월령 이상 반려견은 등록이 의무예요. 이미 했다면 번호를 적어 두세요.',
            action: 'info'));

    final v = vaccineState(p);
    if (_young(p)) {
      out.add(const ReadyItem(FitLevel.warn, '어린 강아지',
          '기본 접종이 끝나기 전에는 다른 개와 직접 만나는 모임은 쉬어 가세요. 언제부터 괜찮은지는 다니는 병원에 확인하세요.',
          action: 'vaccine'));
    } else if (v.overdue) {
      out.add(const ReadyItem(FitLevel.warn, '예방접종',
          '예정일이 지난 접종이 있어요. 여러 마리가 모이는 자리이니 먼저 챙겨 주세요.',
          action: 'vaccine'));
    } else if (!v.any) {
      out.add(const ReadyItem(FitLevel.info, '예방접종',
          '접종 기록이 없어요. 기록해 두면 모임 전에 확인하기 쉬워요.',
          action: 'vaccine'));
    } else {
      out.add(const ReadyItem(
          FitLevel.good, '예방접종', '지난 일정이 없어요.'));
    }

    switch (p.social) {
      case Social.unknown:
        out.add(const ReadyItem(FitLevel.info, '사회성',
            '다른 개를 만났을 때 모습을 골라 주세요. 맞는 모임을 고르는 데 써요.',
            action: 'info'));
      case Social.careful:
        out.add(const ReadyItem(FitLevel.warn, '사회성',
            '예민한 아이는 2~3마리 작은 모임, 천천히 걷는 모임부터 권해요. 나란히 걷기만 해도 충분히 연습이 돼요.'));
      case Social.shy:
        out.add(const ReadyItem(FitLevel.good, '사회성',
            '낯을 가리는 아이는 작은 모임에서 거리를 두고 나란히 걷는 것부터 시작해 보세요.'));
      case Social.friendly:
        out.add(const ReadyItem(FitLevel.good, '사회성',
            '잘 어울리는 아이도 상대가 예민할 수 있어요. 인사 전에 상대 보호자에게 먼저 물어보세요.'));
    }

    if (isRestricted(p)) {
      out.add(const ReadyItem(FitLevel.warn, '맹견 관리 의무',
          '외출할 때 목줄과 입마개를 함께 해야 하고(가슴줄 불가), 어린이공원·어린이놀이시설에는 들어갈 수 없어요. '
          '사육허가와 책임보험도 필요해요.'));
    }
    if (_senior(p)) {
      out.add(const ReadyItem(FitLevel.info, '나이',
          '나이가 있는 아이는 짧고 천천히 걷는 모임이 좋아요.'));
    }
    if (_shortNose(p)) {
      out.add(const ReadyItem(FitLevel.info, '체형',
          '숨이 짧은 체형이에요. 더운 날 한낮 모임과 빠른 모임은 피하세요.'));
    }
    return out;
  }

  /// 모임 하나가 우리 아이와 맞는지
  static WalkFit fit(Pet p, WalkMeetup m) {
    final n = <FitNote>[];
    final mine = sizeOf(p).size;

    if (m.sizes.isNotEmpty && m.sizes.length < 3) {
      if (mine == null) {
        n.add(FitNote(FitLevel.info,
            '${sizesLabel(m.sizes)} 모임이에요. 우리 아이 크기를 정하면 맞는지 알려드려요.'));
      } else if (m.sizes.contains(mine)) {
        n.add(FitNote(FitLevel.good, '${sizeLabel(mine)}견 모임이라 크기가 맞아요'));
      } else {
        n.add(FitNote(FitLevel.warn, '${sizesLabel(m.sizes)} 모임이에요. 크기가 달라요'));
      }
    }

    final area = (p.walkArea ?? '').trim();
    if (area.isNotEmpty &&
        (m.area.contains(area) || area.contains(m.area))) {
      n.add(const FitNote(FitLevel.good, '같은 동네예요'));
    }

    switch (p.social) {
      case Social.careful:
        if (m.capacity > 3) {
          n.add(const FitNote(FitLevel.warn, '인원이 많은 모임이에요. 예민한 아이에게는 부담일 수 있어요'));
        }
        if (m.pace == WalkPace.active) {
          n.add(const FitNote(FitLevel.warn, '활발한 모임이에요'));
        }
      case Social.shy:
        if (m.capacity <= 3) {
          n.add(const FitNote(FitLevel.good, '작은 모임이라 낯가리는 아이에게 좋아요'));
        }
      case Social.friendly:
      case Social.unknown:
        break;
    }

    if ((_senior(p) || _shortNose(p)) && m.pace == WalkPace.active) {
      n.add(const FitNote(FitLevel.warn, '빠르게 걷는 모임이에요. 체력에 맞는지 생각해 보세요'));
    } else if (_senior(p) && m.pace == WalkPace.easy) {
      n.add(const FitNote(FitLevel.good, '천천히 걷는 모임이에요'));
    }

    final t = m.nextTime();
    if (t.month >= 6 && t.month <= 8 && t.hour >= 11 && t.hour <= 16) {
      n.add(FitNote(_shortNose(p) ? FitLevel.warn : FitLevel.info,
          '한여름 한낮이에요. 바닥이 뜨거우니 손등으로 먼저 확인하세요'));
    }
    if (t.hour >= 20 || t.hour < 6) {
      n.add(const FitNote(FitLevel.info, '어두운 시간이에요. 밝은 색 옷이나 반사 띠를 챙기세요'));
    }

    if (_young(p)) {
      n.add(const FitNote(FitLevel.warn, '어린 강아지예요. 기본 접종이 끝났는지 먼저 확인하세요'));
    } else if (vaccineState(p).overdue) {
      n.add(const FitNote(FitLevel.warn, '예정일이 지난 접종이 있어요'));
    }
    if (isRestricted(p)) {
      n.add(const FitNote(FitLevel.warn, '입마개를 함께 해야 해요'));
    }
    if (m.full && !m.joinedPetIds.contains(p.id) && m.hostPetId != p.id) {
      n.add(const FitNote(FitLevel.warn, '자리가 다 찼어요'));
    }
    return WalkFit(n);
  }

  /// 지금 볼 수 있는 모임 (취소·종료 제외)을 잘 맞는 순서로
  static List<WalkMeetup> sortByFit(Pet p, List<WalkMeetup> list) {
    final open = list.where((m) => !m.cancelled && !m.past).toList();
    open.sort((a, b) {
      final d = fit(p, b).score.compareTo(fit(p, a).score);
      if (d != 0) return d;
      return a.nextTime().compareTo(b.nextTime());
    });
    return open;
  }

  /// 공개 장소가 아니라 집 주소처럼 보이는지.
  /// 완벽한 판별은 아니고, 실수로 집 주소를 적는 것을 막는 정도다.
  static bool looksLikeHome(String s) => RegExp(
          r'\d+\s*동\s*\d+\s*호|\d+\s*호\b|아파트|빌라|오피스텔|맨션|우리\s*집|저희\s*집|자택')
      .hasMatch(s);

  /// 서버가 붙기 전 화면 구성을 보여주기 위한 예시. 저장하지 않고 참여할 수 없다.
  static List<WalkMeetup> examples() {
    final now = DateTime.now();
    DateTime at(int days, int h, int m) =>
        DateTime(now.year, now.month, now.day + days, h, m);
    return [
      WalkMeetup(
        id: 'ex_1',
        title: '출근 전 소형견 아침 산책',
        area: '예시 동네',
        place: '근린공원 정문',
        when: at(1, 7, 30),
        minutes: 30,
        repeat: WalkRepeat.weekly,
        capacity: 4,
        sizes: const [DogSize.small],
        pace: WalkPace.normal,
        note: '배변봉투 꼭 챙겨 주세요. 비 오면 쉬어요.',
        hostPetId: 'ex',
        hostPetName: '보리',
        hostBreed: '말티즈',
        joinedPetIds: ['a', 'b'],
        createdAt: now,
      ),
      WalkMeetup(
        id: 'ex_2',
        title: '낯가리는 아이들 천천히 걷기',
        area: '예시 동네',
        place: '천변 산책로 다리 아래',
        when: at(2, 18, 0),
        minutes: 40,
        capacity: 3,
        pace: WalkPace.easy,
        note: '서로 인사 안 해도 괜찮아요. 거리 두고 나란히 걷는 모임이에요.',
        hostPetId: 'ex',
        hostPetName: '콩이',
        hostBreed: '믹스견',
        joinedPetIds: ['a'],
        createdAt: now,
      ),
      WalkMeetup(
        id: 'ex_3',
        title: '주말 중대형견 공원 한 바퀴',
        area: '예시 동네',
        place: '시민공원 남문 광장',
        when: at(3, 9, 0),
        minutes: 60,
        repeat: WalkRepeat.weekly,
        capacity: 6,
        sizes: const [DogSize.medium, DogSize.large],
        pace: WalkPace.active,
        hostPetId: 'ex',
        hostPetName: '하루',
        hostBreed: '골든 리트리버',
        joinedPetIds: ['a', 'b', 'c'],
        createdAt: now,
      ),
    ];
  }

  /// 처음 만났을 때 인사 순서. 행동 지침이라 "권해요"로 쓴다.
  static const greeting = [
    ['먼저 보호자에게 물어보기', '"인사해도 될까요?" 상대 아이가 예민할 수 있어요.'],
    ['거리 두고 나란히 걷기', '정면으로 다가가기보다 몇 걸음 떨어져 같은 방향으로 걸으면 덜 긴장해요.'],
    ['짧게 냄새 맡기', '3초 정도 인사하고 이름을 불러 떼어 주세요. 줄은 팽팽하지 않게.'],
    ['긴장 신호가 보이면 떨어지기', '몸이 굳거나, 털이 서거나, 으르렁대거나, 꼬리를 뻣뻣하게 세우면 거리를 벌려 주세요.'],
  ];

  /// 이럴 땐 쉬어 가기
  static const skipWhen = [
    '설사, 기침, 콧물이 있거나 기운이 없을 때',
    '발정 중일 때 (중성화하지 않은 암컷)',
    '접종하고 얼마 안 됐을 때',
    '최근에 다른 개와 다툰 적이 있을 때',
  ];

  /// 모임 안전 수칙 (사람)
  static const safety = [
    '만나는 곳은 공원이나 산책로처럼 열린 장소로 정해요. 집 주소는 적지 않아요.',
    '처음 만나는 모임은 밝은 시간을 권해요.',
    '연락처 교환은 서로 원할 때만 해요. 돈을 요구하면 응하지 마세요.',
    '모임 중에는 간식과 장난감을 꺼내지 않는 게 좋아요. 다툼의 가장 흔한 계기예요.',
  ];

  /// 외출할 때 법으로 정해진 것 (동물보호법)
  static const rules = [
    ['목줄 또는 가슴줄', '길이 2m 이내. 긴 줄이라도 2m 이내로 짧게 잡으면 돼요.'],
    ['인식표', '이름, 보호자 연락처, 동물등록번호를 적어 달아요. 내장칩을 했어도 따로 달아야 해요.'],
    ['배설물', '배변봉투를 챙기고 바로 치워요. 엘리베이터·계단·벤치에 소변을 보면 닦아요.'],
    ['공용 공간', '엘리베이터와 계단에서는 안거나 목줄의 목덜미 쪽을 잡아요.'],
  ];
}
