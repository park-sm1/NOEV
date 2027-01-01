import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'config.dart';
import 'models.dart';
import 'logic/cards.dart';
import 'services/notification_service.dart';
import 'services/photo_service.dart';

/// 앱 전역 상태. ChangeNotifier 로 화면에 변경을 알린다.
/// v1 은 기기 저장(shared_preferences)만 사용한다.
/// 서버 연동 시에는 saveAll() 안쪽만 API 호출로 바꾸면 된다.
class AppStore extends ChangeNotifier {
  static const _key = 'noev.state.v1';

  List<Pet> pets = [];
  String? currentPetId;
  Map<String, bool> dismissed = {};
  List<SitterPost> sitterPosts = [];
  /// 병원 등록 신청서. 제휴 접수가 열리기 전까지 기기에만 둔다.
  List<ClinicApplication> clinicApps = [];
  /// 산책 모임. 서버가 붙기 전까지는 이 기기에서 만든 모임만 있다.
  List<WalkMeetup> walkMeetups = [];
  bool notifyVaccine = true;
  bool notifyLog = true;
  /// 글자 크기 배율. 1.0 보통 · 1.15 크게 · 1.3 아주 크게
  double textScale = 1.0;
  bool loaded = false;

  int _seq = 1;
  String uid() => 'id${DateTime.now().millisecondsSinceEpoch}_${_seq++}';

  Pet? get pet {
    if (currentPetId == null) return null;
    for (final p in pets) {
      if (p.id == currentPetId) return p;
    }
    return pets.isEmpty ? null : pets.first;
  }

  // ---------- 저장 ----------
  Future<void> load() async {
    final sp = await SharedPreferences.getInstance();
    final raw = sp.getString(_key);
    if (raw != null) {
      try {
        final j = jsonDecode(raw) as Map<String, dynamic>;
        pets = (j['pets'] as List).map((e) => Pet.fromJson(e)).toList();
        currentPetId = j['current'];
        dismissed = Map<String, bool>.from(j['dismissed'] ?? {});
        sitterPosts = ((j['sitterPosts'] ?? []) as List)
            .map((e) => SitterPost.fromJson(e))
            .toList();
        clinicApps = ((j['clinicApps'] ?? []) as List)
            .map((e) => ClinicApplication.fromJson(e))
            .toList();
        walkMeetups = ((j['walkMeetups'] ?? []) as List)
            .map((e) => WalkMeetup.fromJson(e))
            .toList();
        notifyVaccine = j['notifyVaccine'] ?? true;
        notifyLog = j['notifyLog'] ?? true;
        // 1.3배까지 키우면 좁은 휴대폰에서 한 화면에 들어오는 내용이 너무 적다.
        textScale =
            ((j['textScale'] as num?)?.toDouble() ?? 1.0).clamp(1.0, 1.2);
      } catch (_) {
        // 저장 형식이 바뀐 경우 초기화한다.
        pets = [];
      }
    }
    loaded = true;
    notifyListeners();
  }

  Future<void> save() async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString(
      _key,
      jsonEncode({
        'pets': pets.map((e) => e.toJson()).toList(),
        'current': currentPetId,
        'dismissed': dismissed,
        'sitterPosts': sitterPosts.map((e) => e.toJson()).toList(),
        'clinicApps': clinicApps.map((e) => e.toJson()).toList(),
        'walkMeetups': walkMeetups.map((e) => e.toJson()).toList(),
        'notifyVaccine': notifyVaccine,
        'notifyLog': notifyLog,
        'textScale': textScale,
      }),
    );
  }

  void _commit() {
    notifyListeners();
    save();
  }

  // ---------- 반려동물 ----------
  void addPet(Pet p) {
    pets.add(p);
    currentPetId = p.id;
    PetLogic.seedTasks(p, uid);
    _commit();
    syncNotifications();
  }

  void selectPet(String id) {
    currentPetId = id;
    _commit();
  }

  void updatePet(void Function(Pet) fn) {
    final p = pet;
    if (p == null) return;
    fn(p);
    _commit();
  }

  /// 추모 모드. 기록은 지우지 않고 알림만 멈춘다.
  /// 실제 앱에서는 여기서 예약된 로컬 알림과 서버 푸시를 모두 취소해야 한다.
  Future<void> setMemorial(bool on) async {
    final p = pet;
    if (p == null) return;
    p.status = on ? PetStatus.memorial : PetStatus.active;
    p.memorialAt = on ? DateTime.now() : null;
    // 예약된 알림까지 전부 취소한다. 이 호출이 빠지면
    // 세상을 떠난 아이에게 접종 알림이 계속 간다.
    if (on) {
      await NotificationService.cancelAll();
      // 산책 모임에서도 빠진다. 아이가 연 모임은 취소로 바꾼다.
      for (final m in walkMeetups) {
        m.joinedPetIds.remove(p.id);
        if (m.hostPetId == p.id) m.cancelled = true;
      }
    } else {
      await syncNotifications();
    }
    _commit();
  }

  /// 케어 일정이나 알림 설정이 바뀔 때마다 예약을 다시 건다.
  Future<void> syncNotifications() async {
    final p = pet;
    if (p == null || p.status == PetStatus.memorial) {
      await NotificationService.cancelAll();
      return;
    }
    await NotificationService.resyncCare(
      petName: p.name,
      tasks: p.tasks
          .where((t) => !t.done)
          .map((t) => (id: t.id, name: t.name, due: t.due))
          .toList(),
      enabled: notifyVaccine,
    );
    if (notifyLog) {
      await NotificationService.scheduleDailyLog(p.name);
    } else {
      await NotificationService.cancelDailyLog();
    }
  }

  // ---------- 기록 ----------
  void addLog(LogType type,
      {double? num,
      String? unit,
      String? text,
      List<String>? photos,
      DateTime? at}) {
    final p = pet;
    if (p == null) return;
    p.logs.insert(
        0,
        LogEntry(
            id: uid(),
            at: at ?? DateTime.now(),
            type: type,
            num: num,
            unit: unit,
            text: text,
            photos: photos));
    // 지난 날짜로 남긴 기록도 시간 순서를 지킨다.
    p.logs.sort((a, b) => b.at.compareTo(a.at));
    _commit();
  }

  /// 기록을 지우면 첨부 사진 파일도 함께 지운다.
  Future<void> removeLog(String id) async {
    final p = pet;
    if (p == null) return;
    final target = p.logs.where((l) => l.id == id).toList();
    for (final l in target) {
      for (final path in l.photos) {
        await PhotoService.delete(path);
      }
    }
    p.logs.removeWhere((l) => l.id == id);
    _commit();
  }

  // ---------- 질문 ----------
  void addQuestion(String text) {
    final p = pet;
    if (p == null) return;
    // 같은 질문을 두 번 담지 않는다.
    if (p.questions.any((q) => q.open && q.text == text)) return;
    p.questions
        .insert(0, Question(id: uid(), text: text, at: DateTime.now()));
    _commit();
  }

  void removeQuestion(String id) {
    pet?.questions.removeWhere((q) => q.id == id);
    _commit();
  }

  // ---------- 케어 ----------
  void addTask(String name, DateTime? due, {CareType type = CareType.custom}) {
    pet?.tasks.add(CareTask(id: uid(), type: type, name: name, due: due));
    _commit();
    syncNotifications();
  }

  void completeTask(String id) {
    final list = pet?.tasks.where((x) => x.id == id).toList() ?? [];
    if (list.isEmpty) return;
    list.first.doneAt = DateTime.now();
    _commit();
    syncNotifications();
  }

  void setVaxHistory(VaxHistory v) {
    final p = pet;
    if (p == null) return;
    p.vaxHistory = v;
    PetLogic.seedTasks(p, uid);
    _commit();
    syncNotifications();
  }

  // ---------- 진료 내역 ----------
  void addMedical(MedicalRecord r) {
    pet?.medical.insert(0, r);
    _commit();
  }

  void removeMedical(String id) {
    pet?.medical.removeWhere((m) => m.id == id);
    _commit();
  }

  // ---------- 접종 기록 ----------
  void addVaccine(VaccineRecord v) {
    pet?.vaccines.insert(0, v);
    pet?.vaccines.sort((a, b) => b.at.compareTo(a.at));
    // 접종 기록이 생기면 이력 미상 상태를 해제한다
    if (pet != null && pet!.vaxHistory == VaxHistory.unknown) {
      pet!.vaxHistory = VaxHistory.known;
      PetLogic.seedTasks(pet!, uid);
    }
    _commit();
    syncNotifications();
  }

  void updateVaccine(String id, {String? reaction, bool? watchDone}) {
    final list = pet?.vaccines.where((v) => v.id == id).toList() ?? [];
    if (list.isEmpty) return;
    final v = list.first;
    if (reaction != null) {
      v.reaction = reaction;
      v.reactionAt = DateTime.now();
    }
    if (watchDone != null) v.watchDone = watchDone;
    _commit();
  }

  /// 관찰이 끝나지 않은 최근 접종. 홈에서 관찰 카드를 띄우는 근거가 된다.
  VaccineRecord? get watchingVaccine {
    final p = pet;
    if (p == null) return null;
    for (final v in p.vaccines) {
      if (!v.watchDone &&
          DateTime.now().difference(v.at).inHours < 72) {
        return v;
      }
    }
    return null;
  }

  // ---------- 알레르기 ----------
  void addAllergy(AllergyRecord a) {
    pet?.allergies.insert(0, a);
    _commit();
  }

  void updateAllergyStatus(String id, AllergyStatus st) {
    final list = pet?.allergies.where((a) => a.id == id).toList() ?? [];
    if (list.isEmpty) return;
    list.first.status = st;
    _commit();
  }

  void removeAllergy(String id) {
    pet?.allergies.removeWhere((a) => a.id == id);
    _commit();
  }

  /// 확진 또는 의심 상태인 알레르겐 목록.
  /// 진료 준비 카드와 쇼핑 화면에서 쓴다.
  List<AllergyRecord> get activeAllergies =>
      pet?.allergies
          .where((a) => a.status != AllergyStatus.ruled_out)
          .toList() ??
      [];

  // ---------- 진료 준비 카드 ----------
  /// 생성 시점의 값을 그대로 굳힌다.
  void saveReport() {
    final p = pet;
    if (p == null) return;
    final wc = PetLogic.weightChange(p);
    final lw = PetLogic.lastWeight(p);
    p.reports.insert(
      0,
      VisitReport(id: uid(), at: DateTime.now(), snapshot: {
        'weight': lw?.num,
        'from': wc?.from,
        'to': wc?.to,
        'pct': wc?.pct,
        'questions':
            p.questions.where((q) => q.open).map((q) => q.text).toList(),
        'symptoms': PetLogic.logsOf(p, LogType.symptom)
            .take(5)
            .map((l) => '${l.at.month}.${l.at.day} ${l.text}')
            .toList(),
        'allergies': activeAllergies
            .map((a) => '${a.trigger} (${a.kind})')
            .toList(),
        'vaccines': p.vaccines
            .take(5)
            .map((v) =>
                '${v.at.year}.${v.at.month} ${v.name} · ${v.clinic}'
                '${v.reaction != null ? ' · 이상반응: ${v.reaction}' : ''}')
            .toList(),
        'medical': p.medical
            .take(5)
            .map((m) =>
                '${m.at.year}.${m.at.month}.${m.at.day} ${m.clinic} · ${m.reason}'
                '${m.diagnosis != null ? ' · ${m.diagnosis}' : ''}')
            .toList(),
      }),
    );
    _commit();
  }

  void setTextScale(double v) {
    textScale = v;
    _commit();
  }

  // ---------- 펫시터 게시판 ----------
  void addSitterPost(SitterPost post) {
    sitterPosts.insert(0, post);
    _commit();
  }

  void removeSitterPost(String id) {
    sitterPosts.removeWhere((x) => x.id == id);
    _commit();
  }

  // ---------- 병원 등록 신청 ----------
  void addClinicApp(ClinicApplication a) {
    clinicApps.insert(0, a);
    _commit();
  }

  void removeClinicApp(String id) {
    clinicApps.removeWhere((x) => x.id == id);
    _commit();
  }

  // ---------- 산책 모임 ----------
  void addMeetup(WalkMeetup m) {
    walkMeetups.insert(0, m);
    _commit();
  }

  /// 모임장이 취소하면 지우지 않고 취소 표시만 한다.
  /// 서버가 붙으면 참여자에게 "취소됨"을 보여줘야 하기 때문이다.
  void cancelMeetup(String id) {
    for (final m in walkMeetups) {
      if (m.id == id) m.cancelled = true;
    }
    _commit();
  }

  void deleteMeetup(String id) {
    walkMeetups.removeWhere((m) => m.id == id);
    _commit();
  }

  /// 지금 고른 아이로 참여하거나 참여를 취소한다. 결과로 참여 중인지를 돌려준다.
  bool toggleJoin(String meetupId) {
    final p = pet;
    if (p == null) return false;
    final m = walkMeetups.firstWhere((x) => x.id == meetupId);
    final joined = m.joinedPetIds.contains(p.id);
    if (joined) {
      m.joinedPetIds.remove(p.id);
    } else if (!m.full && !m.cancelled) {
      m.joinedPetIds.add(p.id);
    }
    _commit();
    return m.joinedPetIds.contains(p.id);
  }

  /// 산책을 다녀왔다고 남기면 기록 탭에 메모로 들어간다.
  void logWalk(WalkMeetup m, {String? how}) {
    final extra = (how ?? '').trim();
    addLog(LogType.note,
        text: '산책 모임 · ${m.place} · ${m.minutes}분'
            '${extra.isEmpty ? '' : ' — $extra'}');
  }

  // ---------- 진료비 지출 ----------
  /// 진료 내역에 적어 둔 금액을 올해 기준으로 합친다.
  /// 금액을 적지 않은 기록은 건수에만 넣고 합계에서는 뺀다.
  ({int total, int count, int withCost}) get spendThisYear {
    final p = pet;
    if (p == null) return (total: 0, count: 0, withCost: 0);
    final y = DateTime.now().year;
    final list = p.medical.where((m) => m.at.year == y).toList();
    var total = 0;
    var withCost = 0;
    for (final m in list) {
      if (m.cost != null) {
        total += m.cost!;
        withCost++;
      }
    }
    return (total: total, count: list.length, withCost: withCost);
  }

  /// 프로필이 얼마나 채워졌는지. 내 아이 화면의 링과 안내에 쓴다.
  /// 반환값은 (채운 수, 전체 수, 아직 비어 있는 항목 이름).
  ({int done, int all, List<String> missing}) get profileFill {
    final p = pet;
    if (p == null) return (done: 0, all: 0, missing: <String>[]);
    final checks = <String, bool>{
      '품종': p.breedName != null || p.breedFreeText != null,
      '생일': p.birth != null,
      '성별': p.sex != Sex.unknown,
      '중성화 여부': p.neutered != Tri.unknown,
      '동물등록번호': (p.regNo ?? '').isNotEmpty,
      '다니는 병원': (p.mainClinic ?? '').isNotEmpty,
      '먹는 사료': (p.food ?? '').isNotEmpty,
      '체중 기록': p.logs.any((l) => l.type == LogType.weight),
    };
    final missing =
        checks.entries.where((e) => !e.value).map((e) => e.key).toList();
    return (
      done: checks.length - missing.length,
      all: checks.length,
      missing: missing
    );
  }

  // ---------- 홈 카드 ----------
  List<HomeCard> cards() {
    final out = PetLogic.buildCards(pet, dismissed);
    final w = Features.later ? _walkCard() : null;
    if (w != null) {
      out.add(w);
      out.sort((a, b) => b.score.compareTo(a.score));
    }
    return out;
  }

  /// 12시간 안에 참여하는 산책 모임이 있으면 홈 카드로 알린다.
  /// 병원 방문 D-1(900) 바로 아래 순위다. 건강 신호보다 앞서지 않는다.
  HomeCard? _walkCard() {
    final p = pet;
    if (p == null ||
        p.status == PetStatus.memorial ||
        p.species != Species.dog) {
      return null;
    }
    final now = DateTime.now();
    final mine = walkMeetups
        .where((m) =>
            !m.cancelled &&
            (m.hostPetId == p.id || m.joinedPetIds.contains(p.id)))
        .toList();
    if (mine.isEmpty) return null;
    mine.sort((a, b) => a.nextTime().compareTo(b.nextTime()));
    final m = mine.first;
    final t = m.nextTime();
    final h = t.difference(now).inMinutes / 60;
    if (h < 0 || h > 12) return null;
    final type = 'walk:${m.id}:${t.millisecondsSinceEpoch}';
    if (dismissed['${p.id}:$type'] ?? false) return null;
    final hh = t.hour % 12 == 0 ? 12 : t.hour % 12;
    return HomeCard(
      type: type,
      score: 850,
      title: '오늘 ${t.hour < 12 ? '오전' : '오후'} $hh:${t.minute.toString().padLeft(2, '0')} 산책 모임',
      body: '${m.place}에서 만나요. 목줄(2m 이내), 인식표, 배변봉투, 물을 챙겨 주세요.',
      actionLabel: '모임 보기',
      route: 'walk',
      payload: m.id,
    );
  }

  void dismiss(String type) {
    final p = pet;
    if (p == null) return;
    dismissed['${p.id}:$type'] = true;
    _commit();
  }

  // ---------- 계정 ----------
  /// 실제 앱에서는 DB 행뿐 아니라 오브젝트 스토리지의 사진까지 함께 지워야 한다.
  /// 스토리지에 고아 파일이 남지 않는지 반드시 검증한다.
  /// 계정 삭제. DB 행뿐 아니라 사진 파일과 예약 알림까지 모두 정리한다.
  /// 반환값은 삭제 후 남은 사진 수이며 0 이어야 정상이다.
  Future<int> deleteAll() async {
    await NotificationService.cancelAll();
    final left = await PhotoService.deleteAll();
    pets = [];
    currentPetId = null;
    dismissed = {};
    sitterPosts = [];
    clinicApps = [];
    walkMeetups = [];
    final sp = await SharedPreferences.getInstance();
    await sp.remove(_key);
    notifyListeners();
    return left;
  }

  String exportText() {
    final p = pet;
    if (p == null) return '';
    final b = StringBuffer()
      ..writeln('NOEV 기록 내보내기')
      ..writeln('아이: ${p.name} · ${PetLogic.breedLabel(p)} · ${PetLogic.ageLabel(p)}')
      ..writeln();
    final info = <String, String?>{
      '동물등록번호': p.regNo,
      '다니는 병원': p.mainClinic,
      '병원 전화': p.mainClinicPhone,
      '먹는 사료': p.food,
      '약·영양제': p.meds,
      '보험': p.insurance,
      '알아둘 점': p.memo,
      '산책 동네': p.walkArea,
    };
    final filled = info.entries.where((e) => (e.value ?? '').isNotEmpty);
    if (filled.isNotEmpty) {
      b.writeln('[생활·등록 정보]');
      for (final e in filled) {
        b.writeln('  ${e.key}: ${e.value}');
      }
      b.writeln();
    }
    if (activeAllergies.isNotEmpty) {
      b.writeln('[알레르기]');
      for (final a in activeAllergies) {
        b.writeln('  ${a.trigger} (${a.kind}) · '
            '${a.status == AllergyStatus.confirmed ? '수의사 확인' : '의심'}');
      }
      b.writeln();
    }
    if (p.vaccines.isNotEmpty) {
      b.writeln('[접종 이력]');
      for (final v in p.vaccines.reversed) {
        b.writeln('  ${v.at.year}.${v.at.month}.${v.at.day}  ${v.name}  '
            '${v.clinic}${v.reaction != null ? '  이상반응: ${v.reaction}' : ''}');
      }
      b.writeln();
    }
    if (p.medical.isNotEmpty) {
      b.writeln('[진료 내역]');
      for (final m in p.medical.reversed) {
        b.writeln('  ${m.at.year}.${m.at.month}.${m.at.day}  ${m.clinic}  '
            '${m.reason}${m.diagnosis != null ? '  진단: ${m.diagnosis}' : ''}'
            '${m.medication != null ? '  처방: ${m.medication}' : ''}');
      }
      b.writeln();
    }
    b.writeln('[기록]');
    for (final l in p.logs.reversed) {
      final d = '${l.at.year}.${l.at.month.toString().padLeft(2, '0')}.'
          '${l.at.day.toString().padLeft(2, '0')}';
      b.writeln(l.type == LogType.weight
          ? '$d  체중 ${l.num}kg'
          : '$d  ${l.type.name} ${l.text ?? ''}');
    }
    return b.toString();
  }
}
