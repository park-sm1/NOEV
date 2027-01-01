import '../models.dart';
import '../data/breeds.dart';

/// 홈 카드 후보
class HomeCard {
  final String type;
  final double score;
  final String title;
  final String body;
  final String actionLabel;
  final String route; // 화면에서 해석하는 라우트 키
  final String? payload;
  HomeCard({
    required this.type,
    required this.score,
    required this.title,
    required this.body,
    required this.actionLabel,
    required this.route,
    this.payload,
  });
}

/// 체중 변화 계산 결과
class WeightChange {
  final double from, to, pct;
  final int days;
  WeightChange(this.from, this.to, this.pct, this.days);
}

/// 접종 뒤에 이어진 비슷한 증상.
///
/// 앱은 "접종 뒤에 이 기록이 이어졌다"는 사실만 말한다.
/// 접종이 원인이라는 뜻이 아니며, 그 판단은 수의사에게 묻는 질문으로 남긴다.
class LinkedPattern {
  final VaccineRecord vaccine;
  final String kind; // 가려움 · 구토와 설사 · 기침 · 걸음 · 기력
  final List<LogEntry> logs; // 오래된 것부터
  final int firstDay; // 접종 며칠 뒤에 처음 기록됐는지
  LinkedPattern(this.vaccine, this.kind, this.logs, this.firstDay);

  /// "종합백신 (FVRCP)" → "종합백신"
  String get vaccineName => vaccine.name.split(' (').first;
  String get since => firstDay == 0 ? '접종한 날부터' : '접종 $firstDay일 뒤부터';
  String get question =>
      '${vaccine.at.month}월 ${vaccine.at.day}일 $vaccineName 접종 $firstDay일 뒤부터 '
      '$kind 기록이 ${logs.length}번 있어요. 접종과 관련이 있을까요?';
}

class PetLogic {
  // ---------- 이어진 기록 찾기 ----------
  // 묶는 말과 기간(30일, 2번 이상)은 임의로 정한 값이며 수의사 감수 항목이다.
  static final _kinds = <String, RegExp>{
    '가려움': RegExp(r'긁|가려|핥|발진|붉|두드러기|털 ?빠'),
    '구토와 설사': RegExp(r'구토|토함|토했|설사|묽은'),
    '기침': RegExp(r'기침|재채기|콧물'),
    '걸음 이상': RegExp(r'절뚝|절룩|다리를'),
    '기력 저하': RegExp(r'기력|처짐|늘어져|축 ?처'),
  };

  static DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

  static LinkedPattern? linkedPattern(Pet p, {DateTime? now}) {
    final t = now ?? DateTime.now();
    final vs = p.vaccines
        .where((v) => !v.at.isAfter(t) && t.difference(v.at).inDays <= 60)
        .toList()
      ..sort((a, b) => b.at.compareTo(a.at));
    for (final v in vs) {
      final end = _day(v.at).add(const Duration(days: 31));
      final after = logsOf(p, LogType.symptom)
          .where((l) => !l.at.isBefore(v.at) && l.at.isBefore(end))
          .toList()
        ..sort((a, b) => a.at.compareTo(b.at));
      LinkedPattern? best;
      for (final k in _kinds.entries) {
        final hit = after.where((l) => k.value.hasMatch(l.text ?? '')).toList();
        if (hit.length < 2 || hit.length <= (best?.logs.length ?? 0)) continue;
        best = LinkedPattern(
            v, k.key, hit, _day(hit.first.at).difference(_day(v.at)).inDays);
      }
      if (best != null) return best;
    }
    return null;
  }

  // ---------- 조회 도우미 ----------
  static Breed? breedOf(Species sp, String? name) {
    if (name == null) return null;
    for (final b in kBreeds) {
      if (b.species == sp && b.name == name) return b;
    }
    return null;
  }

  static List<Risk> risksOf(Pet p) {
    final out = <Risk>[];
    for (final n in [p.breedName, p.breedName2]) {
      final b = breedOf(p.species, n);
      if (b == null) continue;
      for (final r in b.risks) {
        if (!out.any((x) => x.name == r.name)) out.add(r);
      }
    }
    return out;
  }

  static List<LogEntry> logsOf(Pet p, [LogType? t]) =>
      t == null ? p.logs : p.logs.where((l) => l.type == t).toList();

  static LogEntry? lastWeight(Pet p) {
    final w = logsOf(p, LogType.weight);
    return w.isEmpty ? null : w.first;
  }

  /// 나이. 정확도가 estimate 또는 month 면 화면에 "약" 을 붙인다.
  static double? ageYears(Pet p) {
    if (p.birth == null) return null;
    return DateTime.now().difference(p.birth!).inDays / 365.25;
  }

  static bool ageIsApprox(Pet p) =>
      p.birthPrecision == BirthPrecision.estimate ||
      p.birthPrecision == BirthPrecision.month;

  static String ageLabel(Pet p) {
    final a = ageYears(p);
    if (a == null) return '나이 미상';
    final prefix = ageIsApprox(p) ? '약 ' : '';
    if (a < 1) {
      final m = (a * 12).round().clamp(1, 11);
      return '$prefix$m개월';
    }
    return '$prefix${a.floor()}세';
  }

  static String breedLabel(Pet p) {
    if (p.breedFreeText != null && p.breedFreeText!.isNotEmpty) {
      return p.breedFreeText!;
    }
    if (p.breedName == null) return '품종 미상';
    var s = p.breedName!;
    if (p.breedName2 != null) s += ' × ${p.breedName2}';
    if (p.breedConfidence == BreedConfidence.unsure) s += ' (추정)';
    return s;
  }

  /// 최근 체중과 21일 이전 체중을 비교한다.
  static WeightChange? weightChange(Pet p) {
    final w = logsOf(p, LogType.weight);
    if (w.length < 2) return null;
    final latest = w.first;
    final cutoff = DateTime.now().subtract(const Duration(days: 21));
    final old = w.firstWhere((x) => x.at.isBefore(cutoff), orElse: () => w.last);
    if (old.id == latest.id) return null;
    final pct = ((latest.num! - old.num!) / old.num!) * 100;
    return WeightChange(
        old.num!, latest.num!, pct, latest.at.difference(old.at).inDays);
  }

  // ==================================================================
  // 홈 카드 선정 — 10단계 점수 규칙
  // 개발계획서 6.4 의 표를 그대로 구현한 것이다.
  // 임계값(체중 5%, 구토 3회)은 수의사 감수 항목이며 임의로 정한 값이다.
  // ==================================================================
  static List<HomeCard> buildCards(Pet? p, Map<String, bool> dismissed) {
    // 추모 모드는 후보를 아예 만들지 않는다.
    if (p == null || p.status == PetStatus.memorial) return [];

    final out = <HomeCard>[];
    void push(HomeCard c) {
      // 넘긴 카드는 다시 띄우지 않는다. 단 1순위 이상 신호는 예외다.
      // 이미 질문에 담은 신호는 같은 말을 되풀이하지 않는다.
      if (c.route == 'addQuestion' &&
          p.questions.any((q) => q.open && q.text == c.payload)) {
        return;
      }
      if (c.score < 1000 && (dismissed['${p.id}:${c.type}'] ?? false)) return;
      out.add(c);
    }

    final now = DateTime.now();

    // 0순위 · 접종 후 관찰
    // 접종 직후 몇 시간이 가장 중요한 구간이므로 다른 무엇보다 앞에 둔다.
    for (final v in p.vaccines) {
      if (v.watchDone) continue;
      final h = now.difference(v.at).inHours;
      if (h < 0 || h > 72) continue;
      push(HomeCard(
        type: 'vaxwatch:${v.id}',
        score: 2000 - h.toDouble(),
        title: h < 3 ? '접종 후 지켜보는 중이에요' : '접종 후 상태는 어떤가요',
        body: h < 3
            ? '${v.name} 접종 후 ${h < 1 ? now.difference(v.at).inMinutes : h}'
                '${h < 1 ? '분' : '시간'} 지났어요. 얼굴 붓기나 구토, 호흡 변화가 보이면 바로 병원에 연락하세요.'
            : '${v.name} 접종 후 ${h}시간이 지났어요. 변화가 있었는지 남겨두면 나중에 원인을 되짚기 쉬워요.',
        actionLabel: '관찰 기록하기',
        route: 'vaccineWatch',
        payload: v.id,
      ));
    }

    // 1순위 · 기록 기반 이상 신호
    final lp = linkedPattern(p);
    if (lp != null) {
      push(HomeCard(
        type: 'linked:${lp.vaccine.id}',
        score: 1100,
        title: '접종 뒤로 ${lp.kind} 기록이 이어지고 있어요',
        body: '${lp.vaccine.at.month}월 ${lp.vaccine.at.day}일 ${lp.vaccineName} 접종 뒤 '
            '${lp.logs.length}번 기록됐어요. 관련이 있는지 수의사에게 물어볼까요?',
        actionLabel: '질문에 담기',
        route: 'addQuestion',
        payload: lp.question,
      ));
    }
    final wc = weightChange(p);
    if (wc != null && wc.pct <= -5) {
      push(HomeCard(
        type: 'signal',
        score: 1000 + wc.pct.abs(),
        title: '체중이 줄고 있어요',
        body: '${wc.days}일 동안 ${wc.from.toStringAsFixed(1)}kg에서 '
            '${wc.to.toStringAsFixed(1)}kg으로 ${wc.pct.abs().toStringAsFixed(1)}% 줄었어요. '
            '진료 때 물어볼 질문에 담아둘까요?',
        actionLabel: '질문에 담기',
        route: 'addQuestion',
        payload: '최근 체중이 ${wc.pct.abs().toStringAsFixed(1)}% 줄었는데 검사가 필요한가요?',
      ));
    }
    final vomit = logsOf(p, LogType.symptom)
        .where((l) =>
            l.at.isAfter(now.subtract(const Duration(days: 21))) &&
            (l.text ?? '').contains(RegExp(r'구토|토함|토했')))
        .length;
    if (vomit >= 3) {
      push(HomeCard(
        type: 'vomit',
        score: 1005,
        title: '구토가 반복되고 있어요',
        body: '최근 3주 동안 $vomit회 기록됐어요. 진료 때 물어볼 질문에 담아둘까요?',
        actionLabel: '질문에 담기',
        route: 'addQuestion',
        payload: '3주간 구토가 $vomit회 있었는데 어떤 검사가 필요한가요?',
      ));
    }

    // 2순위 · 병원 방문 예정 D-1
    final visits = p.tasks
        .where((t) => t.type == CareType.visit && !t.done && t.due != null)
        .toList()
      ..sort((a, b) => a.due!.compareTo(b.due!));
    if (visits.isNotEmpty) {
      final d = visits.first.due!.difference(now).inHours;
      if (d <= 24 && d >= -24) {
        push(HomeCard(
          type: 'visit',
          score: 900,
          title: d <= 0 || visits.first.due!.day == now.day
              ? '오늘 병원에 가요'
              : '내일 병원에 가요',
          body: '진료 준비 카드를 미리 만들어두면 진료실에서 그대로 보여줄 수 있어요.',
          actionLabel: '준비 카드 만들기',
          route: 'report',
        ));
      }
    }

    // 3~4순위 · 접종 기한
    for (final t in p.tasks
        .where((t) => t.type != CareType.visit && !t.done && t.due != null)) {
      final d = t.due!.difference(now).inDays;
      if (d < 0) {
        push(HomeCard(
          type: 'over:${t.id}',
          score: 800 + (-d).clamp(0, 90).toDouble(),
          title: '${t.name} 기한이 지났어요',
          body: '${d.abs()}일 지났어요. 접종 시기는 병원에서 확인하는 게 좋아요.',
          actionLabel: '케어 일정 보기',
          route: 'care',
        ));
      } else if (d <= 14) {
        push(HomeCard(
          type: 'due:${t.id}',
          score: 700 - d.toDouble(),
          title: t.name,
          body: d == 0 ? '예정일이 다가왔어요.' : '$d일 뒤가 예정일이에요.',
          actionLabel: '케어 일정 보기',
          route: 'care',
        ));
      }
    }

    // 5순위 · 품종 권장 검진
    final age = ageYears(p);
    final risks = risksOf(p);
    if (age != null && age >= 1 && risks.isNotEmpty) {
      push(HomeCard(
        type: 'breed',
        score: 500,
        title: '${risks.first.name} 확인 시기',
        body: '이 품종에서 자주 보고되는 항목이에요. 정기 검진 때 함께 확인해 보세요.',
        actionLabel: '품종 가이드 보기',
        route: 'guide',
      ));
    }

    // 6순위 · 체중 기록 공백
    final lw = lastWeight(p);
    final gap = lw == null ? 999 : now.difference(lw.at).inDays;
    if (gap >= 14) {
      push(HomeCard(
        type: 'weightgap',
        score: 400 + gap.clamp(0, 120).toDouble(),
        title: lw == null ? '첫 체중을 재볼까요' : '체중을 다시 재볼까요',
        body: lw == null
            ? '체중 변화는 아플 때 가장 먼저 눈에 띄는 신호 가운데 하나예요.'
            : '$gap일째 기록이 없어요. 체중 변화는 가장 먼저 나타나는 신호예요.',
        actionLabel: '기록하기',
        route: 'logWeight',
      ));
    }

    // 7순위 · 노령 정기 검진
    if (age != null &&
        ((p.species == Species.dog && age >= 7) ||
            (p.species == Species.cat && age >= 10))) {
      push(HomeCard(
        type: 'senior',
        score: 350,
        title: '정기 검진 시기예요',
        body: '${ageLabel(p)}이면 6개월마다 검진이 권장돼요. 마지막 검진일을 기록해두면 알려드릴게요.',
        actionLabel: '케어 일정 보기',
        route: 'care',
      ));
    }

    // 8순위 · 전체 기록 공백
    if (p.logs.isNotEmpty) {
      final g = now.difference(p.logs.first.at).inDays;
      if (g >= 7) {
        push(HomeCard(
          type: 'anygap',
          score: 300,
          title: '오늘 한 줄 남겨볼까요',
          body: '$g일째 기록이 없어요.',
          actionLabel: '기록하기',
          route: 'log',
        ));
      }
    }

    // 9순위 · 프로필 미완성. 비난하지 않고 초대한다.
    if (p.breedName == null && (p.breedFreeText ?? '').isEmpty) {
      push(HomeCard(
        type: 'profile',
        score: 200,
        title: '품종을 알려주시면',
        body: '그 품종이 특히 주의할 것을 함께 챙겨드릴 수 있어요. 모르셔도 앱은 그대로 쓸 수 있어요.',
        actionLabel: '품종 알려주기',
        route: 'editPet',
      ));
    } else if (p.birth == null) {
      push(HomeCard(
        type: 'birth',
        score: 195,
        title: '나이를 알려주시면',
        body: '접종과 검진 시기를 계산해 드릴 수 있어요.',
        actionLabel: '나이 알려주기',
        route: 'editPet',
      ));
    }

    // 10순위 · 기본 카드
    push(HomeCard(
      type: 'base',
      score: 100,
      title: '오늘 기록 남기기',
      body: '체중이든 밥이든, 한 줄이면 충분해요.',
      actionLabel: '기록하기',
      route: 'log',
    ));

    out.sort((a, b) => b.score.compareTo(a.score));
    return out;
  }

  /// 접종 일정 생성. 이력을 모르면 만들지 않는다.
  /// 재접종 여부는 수의사 판단 영역이므로 앱이 계산하지 않는다.
  static void seedTasks(Pet p, String Function() uid) {
    p.tasks.removeWhere((t) => t.type != CareType.visit && t.doneAt == null);
    if (p.vaxHistory == VaxHistory.unknown || p.birth == null) return;
    final now = DateTime.now();
    var anchor = DateTime(now.year, p.birth!.month, p.birth!.day);
    if (anchor.isBefore(now)) anchor = DateTime(now.year + 1, p.birth!.month, p.birth!.day);
    final months = now.difference(p.birth!).inDays / 30.0;
    if (months >= 4) {
      p.tasks.add(CareTask(
          id: uid(), type: CareType.vaccine, name: '종합백신 추가 접종', due: anchor));
      p.tasks.add(CareTask(
          id: uid(),
          type: CareType.vaccine,
          name: '광견병 접종',
          due: anchor.add(const Duration(days: 7))));
    }
    p.tasks.add(CareTask(
        id: uid(),
        type: CareType.checkup,
        name: '정기 건강검진',
        due: anchor.subtract(const Duration(days: 30))));
  }
}
