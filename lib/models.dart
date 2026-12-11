// NOEV 데이터 모델
// noev-schema.sql 의 테이블 구조를 Dart 로 옮긴 것이다.
// 핵심 원칙: 값과 함께 "정확도"를 저장한다.
// birthPrecision 과 breedConfidence 가 없으면 "약 8세"와 "8세"를 구분할 수 없고
// 온보딩 26개 케이스가 전부 무너진다.

enum Species { cat, dog }

enum BreedConfidence { sure, unsure, mix, unknown }

enum BirthPrecision { day, month, estimate, unknown }

enum Tri { yes, no, unknown }

enum PetStatus { active, memorial }

enum VaxHistory { known, unknown }

enum LogType { weight, food, litter, symptom, med, note }

enum CareType { vaccine, deworm, dental, checkup, visit, custom }

enum ReviewStatus { draft, approved, revise, rejected }

enum Sex { male, female, unknown }

/// 병원 등록 신청 상태.
/// 지금은 제휴 접수가 열리기 전이라 pending(기기에 보관)만 쓴다.
/// 서버가 붙으면 submitted → verified 순서로 넘어간다.
enum ClinicAppStatus { pending, submitted, verified }

/// 산책 모임에서 쓰는 크기 구분. 품종 분류(소형견·중형견·대형견)를 따르고,
/// 믹스나 품종을 모를 때는 체중으로 나눈다 (10kg 미만 / 25kg 미만 / 그 이상).
enum DogSize { small, medium, large }

/// 다른 개를 만났을 때의 모습. 보호자가 직접 고른다.
enum Social { friendly, shy, careful, unknown }

/// 모임의 걷는 속도
enum WalkPace { easy, normal, active }

enum WalkRepeat { once, weekly }

class Risk {
  final String name;
  final String why;
  const Risk(this.name, this.why);
}

class Breed {
  final Species species;
  final String name;
  final String group;
  final String traits;
  final String lifespan;
  final bool isMix;
  final String ask;
  final List<Risk> risks;
  const Breed({
    required this.species,
    required this.name,
    required this.group,
    required this.traits,
    required this.lifespan,
    required this.isMix,
    required this.ask,
    required this.risks,
  });
}

class Condition {
  final String key;
  final String dx;
  final String tx;
  final String fee;
  final ReviewStatus review;
  const Condition({
    required this.key,
    required this.dx,
    required this.tx,
    required this.fee,
    required this.review,
  });
}

class LogEntry {
  final String id;
  final DateTime at;
  final LogType type;
  final double? num;
  final String? unit;
  final String? text;
  /// 기기 내부 저장소의 사진 경로.
  /// 서버 연동 시에는 오브젝트 스토리지 키로 바꾼다.
  final List<String> photos;
  LogEntry({
    required this.id,
    required this.at,
    required this.type,
    this.num,
    this.unit,
    this.text,
    List<String>? photos,
  }) : photos = photos ?? [];

  Map<String, dynamic> toJson() => {
        'id': id,
        'at': at.millisecondsSinceEpoch,
        'type': type.name,
        'num': num,
        'unit': unit,
        'text': text,
        'photos': photos,
      };

  static LogEntry fromJson(Map<String, dynamic> j) => LogEntry(
        id: j['id'],
        at: DateTime.fromMillisecondsSinceEpoch(j['at']),
        type: LogType.values.byName(j['type']),
        num: j['num'] == null ? null : double.parse('${j['num']}'),
        unit: j['unit'],
        text: j['text'],
        photos: List<String>.from(j['photos'] ?? []),
      );
}

class CareTask {
  final String id;
  final CareType type;
  final String name;
  DateTime? due;
  DateTime? doneAt;
  CareTask({
    required this.id,
    required this.type,
    required this.name,
    this.due,
    this.doneAt,
  });

  bool get done => doneAt != null;

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.name,
        'name': name,
        'due': due?.millisecondsSinceEpoch,
        'doneAt': doneAt?.millisecondsSinceEpoch,
      };

  static CareTask fromJson(Map<String, dynamic> j) => CareTask(
        id: j['id'],
        type: CareType.values.byName(j['type']),
        name: j['name'],
        due: j['due'] == null
            ? null
            : DateTime.fromMillisecondsSinceEpoch(j['due']),
        doneAt: j['doneAt'] == null
            ? null
            : DateTime.fromMillisecondsSinceEpoch(j['doneAt']),
      );
}

class Question {
  final String id;
  final String text;
  final DateTime at;
  bool open;
  Question({
    required this.id,
    required this.text,
    required this.at,
    this.open = true,
  });

  Map<String, dynamic> toJson() =>
      {'id': id, 'text': text, 'at': at.millisecondsSinceEpoch, 'open': open};

  static Question fromJson(Map<String, dynamic> j) => Question(
        id: j['id'],
        text: j['text'],
        at: DateTime.fromMillisecondsSinceEpoch(j['at']),
        open: j['open'] ?? true,
      );
}

class VisitReport {
  final String id;
  final DateTime at;
  // 생성 시점의 값을 그대로 굳힌다.
  // 나중에 기록을 고쳐도 병원에 보여준 내용은 바뀌지 않아야 한다.
  final Map<String, dynamic> snapshot;
  VisitReport({required this.id, required this.at, required this.snapshot});

  Map<String, dynamic> toJson() =>
      {'id': id, 'at': at.millisecondsSinceEpoch, 'snapshot': snapshot};

  static VisitReport fromJson(Map<String, dynamic> j) => VisitReport(
        id: j['id'],
        at: DateTime.fromMillisecondsSinceEpoch(j['at']),
        snapshot: Map<String, dynamic>.from(j['snapshot']),
      );
}


/// 진료 내역.
/// 다른 병원에 갔을 때 그대로 보여줄 수 있어야 하므로
/// 병원 이름, 무엇 때문에 갔는지, 진단명, 처치, 처방약을 모두 남긴다.
class MedicalRecord {
  final String id;
  final DateTime at;
  final String clinic;      // 병원 이름
  final String reason;      // 방문 이유
  final String? diagnosis;  // 수의사가 알려준 진단명
  final String? treatment;  // 받은 처치
  final String? medication; // 처방약
  final String? note;
  final int? cost;
  MedicalRecord({
    required this.id,
    required this.at,
    required this.clinic,
    required this.reason,
    this.diagnosis,
    this.treatment,
    this.medication,
    this.note,
    this.cost,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'at': at.millisecondsSinceEpoch,
        'clinic': clinic,
        'reason': reason,
        'diagnosis': diagnosis,
        'treatment': treatment,
        'medication': medication,
        'note': note,
        'cost': cost,
      };

  static MedicalRecord fromJson(Map<String, dynamic> j) => MedicalRecord(
        id: j['id'],
        at: DateTime.fromMillisecondsSinceEpoch(j['at']),
        clinic: j['clinic'] ?? '',
        reason: j['reason'] ?? '',
        diagnosis: j['diagnosis'],
        treatment: j['treatment'],
        medication: j['medication'],
        note: j['note'],
        cost: j['cost'],
      );
}

/// 접종 기록.
/// 어느 병원에서 무슨 백신을 맞았는지와,
/// 그 후 이상반응이 있었는지를 함께 남긴다.
/// 접종과 증상의 시기를 잇는 것이 이 기록의 핵심이다.
class VaccineRecord {
  final String id;
  final DateTime at;
  final String name;        // 종합백신, 광견병 등
  final String clinic;
  final String? product;    // 제품명이나 로트번호를 알면 남긴다
  String? reaction;         // 관찰된 이상반응
  DateTime? reactionAt;
  bool watchDone;           // 관찰을 마쳤는지
  VaccineRecord({
    required this.id,
    required this.at,
    required this.name,
    required this.clinic,
    this.product,
    this.reaction,
    this.reactionAt,
    this.watchDone = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'at': at.millisecondsSinceEpoch,
        'name': name,
        'clinic': clinic,
        'product': product,
        'reaction': reaction,
        'reactionAt': reactionAt?.millisecondsSinceEpoch,
        'watchDone': watchDone,
      };

  static VaccineRecord fromJson(Map<String, dynamic> j) => VaccineRecord(
        id: j['id'],
        at: DateTime.fromMillisecondsSinceEpoch(j['at']),
        name: j['name'] ?? '',
        clinic: j['clinic'] ?? '',
        product: j['product'],
        reaction: j['reaction'],
        reactionAt: j['reactionAt'] == null
            ? null
            : DateTime.fromMillisecondsSinceEpoch(j['reactionAt']),
        watchDone: j['watchDone'] ?? false,
      );
}

/// 알레르기 기록.
/// 확진 여부를 구분해서 저장한다.
/// 앱이 진단하지 않으므로 "의심" 과 "수의사 확인" 을 나눈다.
enum AllergyStatus { suspected, confirmed, ruled_out }

class AllergyRecord {
  final String id;
  final String trigger;      // 의심 원인 (소고기, 닭고기, 접종 등)
  final String kind;         // 식이 · 환경 · 약물 · 접종 · 기타
  AllergyStatus status;
  final DateTime noticedAt;
  final String? symptom;
  String? note;
  AllergyRecord({
    required this.id,
    required this.trigger,
    required this.kind,
    required this.noticedAt,
    this.status = AllergyStatus.suspected,
    this.symptom,
    this.note,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'trigger': trigger,
        'kind': kind,
        'status': status.name,
        'noticedAt': noticedAt.millisecondsSinceEpoch,
        'symptom': symptom,
        'note': note,
      };

  static AllergyRecord fromJson(Map<String, dynamic> j) => AllergyRecord(
        id: j['id'],
        trigger: j['trigger'] ?? '',
        kind: j['kind'] ?? '',
        status: AllergyStatus.values.byName(j['status'] ?? 'suspected'),
        noticedAt: DateTime.fromMillisecondsSinceEpoch(j['noticedAt']),
        symptom: j['symptom'],
        note: j['note'],
      );
}


/// 펫시터 공고.
///
/// 현재는 기기 안에만 저장되는 게시판 형태이다.
/// 실제 매칭 서비스로 운영하려면 서버, 신원 확인, 사고 대응 체계가 필요하고
/// 가정집 돌봄은 규제샌드박스 승인 등 별도 요건이 있다.
enum SitterPostKind { owner, sitter }

class SitterPost {
  final String id;
  final SitterPostKind kind;   // 보호자가 구함 / 시터가 지원
  final String title;
  final String region;
  final String body;
  final String? pay;
  final List<String> tags;     // 방문돌봄 · 산책 · 자격증 보유 등
  final DateTime at;
  SitterPost({
    required this.id,
    required this.kind,
    required this.title,
    required this.region,
    required this.body,
    required this.at,
    this.pay,
    this.tags = const [],
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'kind': kind.name,
        'title': title,
        'region': region,
        'body': body,
        'pay': pay,
        'tags': tags,
        'at': at.millisecondsSinceEpoch,
      };

  static SitterPost fromJson(Map<String, dynamic> j) => SitterPost(
        id: j['id'],
        kind: SitterPostKind.values.byName(j['kind']),
        title: j['title'] ?? '',
        region: j['region'] ?? '',
        body: j['body'] ?? '',
        pay: j['pay'],
        tags: List<String>.from(j['tags'] ?? []),
        at: DateTime.fromMillisecondsSinceEpoch(j['at']),
      );
}

/// 동물병원 등록 신청서.
///
/// 수의사나 병원 관계자가 직접 작성한다.
/// 병원 제휴는 아직 준비 단계라서 신청서는 기기에만 보관하고,
/// 접수 창구가 열리면 같은 내용을 그대로 서버로 보낸다.
/// 면허 확인을 거치기 전에는 어떤 병원도 "등록 병원"으로 표시하지 않는다.
class ClinicApplication {
  final String id;
  final String clinicName;
  final String vetName;
  final String licenseNo;      // 수의사 면허번호. 확인 절차에만 쓴다.
  final String phone;
  final String address;
  final List<String> fields;   // 주 진료 분야. "전문"이라는 말은 쓰지 않는다.
  final String? hours;
  final String? intro;
  final DateTime at;
  ClinicAppStatus status;
  ClinicApplication({
    required this.id,
    required this.clinicName,
    required this.vetName,
    required this.licenseNo,
    required this.phone,
    required this.address,
    required this.at,
    this.fields = const [],
    this.hours,
    this.intro,
    this.status = ClinicAppStatus.pending,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'clinicName': clinicName,
        'vetName': vetName,
        'licenseNo': licenseNo,
        'phone': phone,
        'address': address,
        'fields': fields,
        'hours': hours,
        'intro': intro,
        'at': at.millisecondsSinceEpoch,
        'status': status.name,
      };

  static ClinicApplication fromJson(Map<String, dynamic> j) =>
      ClinicApplication(
        id: j['id'],
        clinicName: j['clinicName'] ?? '',
        vetName: j['vetName'] ?? '',
        licenseNo: j['licenseNo'] ?? '',
        phone: j['phone'] ?? '',
        address: j['address'] ?? '',
        fields: List<String>.from(j['fields'] ?? []),
        hours: j['hours'],
        intro: j['intro'],
        at: DateTime.fromMillisecondsSinceEpoch(j['at']),
        status: ClinicAppStatus.values.byName(j['status'] ?? 'pending'),
      );
}

/// 동네 산책 모임.
///
/// 지금은 서버가 없어서 이 기기에서 만든 모임만 보인다.
/// 서버가 붙으면 같은 동네(area) 보호자에게 보이고, joinedPetIds 는
/// 참여자 테이블로 옮겨간다. 필드 이름은 noev-schema.sql 의 walk_meetup 과 같다.
///
/// 지키는 것
///   place 는 공원·산책로 같은 공개된 장소만 적게 한다. 집 주소는 받지 않는다.
///   hostPetName 은 아이 이름만 보여주고 보호자 실명·연락처는 받지 않는다.
class WalkMeetup {
  final String id;
  final String title;
  final String area;          // 동네 (예: 수영구 광안동)
  final String place;         // 만나는 공개 장소 (예: 민락수변공원 입구)
  final DateTime when;
  final int minutes;          // 예상 산책 시간
  final WalkRepeat repeat;
  final int capacity;         // 참여 가능한 반려견 수 (모임장 포함)
  final List<DogSize> sizes;  // 비어 있으면 크기 무관
  final WalkPace pace;
  final String? note;
  final String hostPetId;
  final String hostPetName;
  final String hostBreed;
  final List<String> joinedPetIds;
  final DateTime createdAt;
  bool cancelled;

  WalkMeetup({
    required this.id,
    required this.title,
    required this.area,
    required this.place,
    required this.when,
    required this.hostPetId,
    required this.hostPetName,
    required this.hostBreed,
    required this.createdAt,
    this.minutes = 40,
    this.repeat = WalkRepeat.once,
    this.capacity = 4,
    this.sizes = const [],
    this.pace = WalkPace.normal,
    this.note,
    List<String>? joinedPetIds,
    this.cancelled = false,
  }) : joinedPetIds = joinedPetIds ?? [];

  /// 모임장을 포함한 현재 인원
  int get count => 1 + joinedPetIds.length;
  bool get full => count >= capacity;

  /// 매주 모임이면 지난 날짜를 다음 주 같은 요일·시간으로 넘긴다.
  DateTime nextTime([DateTime? now]) {
    final n = now ?? DateTime.now();
    if (repeat == WalkRepeat.once || when.isAfter(n)) return when;
    var t = when;
    while (!t.isAfter(n)) {
      t = t.add(const Duration(days: 7));
    }
    return t;
  }

  /// 한 번뿐인 모임이 끝났는지 (시작 후 산책 시간만큼 지나면 끝난 것으로 본다)
  bool get past =>
      repeat == WalkRepeat.once &&
      DateTime.now().isAfter(when.add(Duration(minutes: minutes)));

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'area': area,
        'place': place,
        'when': when.millisecondsSinceEpoch,
        'minutes': minutes,
        'repeat': repeat.name,
        'capacity': capacity,
        'sizes': sizes.map((e) => e.name).toList(),
        'pace': pace.name,
        'note': note,
        'hostPetId': hostPetId,
        'hostPetName': hostPetName,
        'hostBreed': hostBreed,
        'joinedPetIds': joinedPetIds,
        'createdAt': createdAt.millisecondsSinceEpoch,
        'cancelled': cancelled,
      };

  static WalkMeetup fromJson(Map<String, dynamic> j) => WalkMeetup(
        id: j['id'],
        title: j['title'] ?? '',
        area: j['area'] ?? '',
        place: j['place'] ?? '',
        when: DateTime.fromMillisecondsSinceEpoch(j['when']),
        minutes: j['minutes'] ?? 40,
        repeat: WalkRepeat.values.byName(j['repeat'] ?? 'once'),
        capacity: j['capacity'] ?? 4,
        sizes: ((j['sizes'] ?? []) as List)
            .map((e) => DogSize.values.byName(e))
            .toList(),
        pace: WalkPace.values.byName(j['pace'] ?? 'normal'),
        note: j['note'],
        hostPetId: j['hostPetId'] ?? '',
        hostPetName: j['hostPetName'] ?? '',
        hostBreed: j['hostBreed'] ?? '',
        joinedPetIds: List<String>.from(j['joinedPetIds'] ?? []),
        createdAt: DateTime.fromMillisecondsSinceEpoch(j['createdAt']),
        cancelled: j['cancelled'] ?? false,
      );
}

class Pet {
  final String id;
  String name;
  Species species;
  String? breedName;
  String? breedName2;
  BreedConfidence breedConfidence;
  String? breedFreeText;
  DateTime? birth;
  BirthPrecision birthPrecision;
  Tri neutered;
  Tri outdoorAccess;
  VaxHistory vaxHistory;
  PetStatus status;
  DateTime? memorialAt;

  // 생활·등록 정보. 모두 선택 입력이며 비어 있어도 앱은 그대로 동작한다.
  Sex sex;
  String? regNo;           // 동물등록번호 (15자리)
  String? mainClinic;      // 다니는 병원
  String? mainClinicPhone;
  String? food;            // 지금 먹는 사료
  String? meds;            // 먹고 있는 약·영양제
  String? insurance;       // 가입한 보험
  String? memo;            // 성격, 겁내는 것, 병원에 알릴 점

  // 산책 모임용 (강아지만). 모두 선택 입력.
  Social social;           // 다른 개를 만났을 때
  String? walkArea;        // 주로 산책하는 동네
  DogSize? sizeOverride;   // 비워 두면 품종·체중으로 자동 판단

  List<LogEntry> logs;
  List<CareTask> tasks;
  List<Question> questions;
  List<VisitReport> reports;
  List<MedicalRecord> medical;
  List<VaccineRecord> vaccines;
  List<AllergyRecord> allergies;

  Pet({
    required this.id,
    required this.name,
    required this.species,
    this.breedName,
    this.breedName2,
    this.breedConfidence = BreedConfidence.unknown,
    this.breedFreeText,
    this.birth,
    this.birthPrecision = BirthPrecision.unknown,
    this.neutered = Tri.unknown,
    this.outdoorAccess = Tri.unknown,
    this.vaxHistory = VaxHistory.unknown,
    this.status = PetStatus.active,
    this.memorialAt,
    this.sex = Sex.unknown,
    this.regNo,
    this.mainClinic,
    this.mainClinicPhone,
    this.food,
    this.meds,
    this.insurance,
    this.memo,
    this.social = Social.unknown,
    this.walkArea,
    this.sizeOverride,
    List<LogEntry>? logs,
    List<CareTask>? tasks,
    List<Question>? questions,
    List<VisitReport>? reports,
    List<MedicalRecord>? medical,
    List<VaccineRecord>? vaccines,
    List<AllergyRecord>? allergies,
  })  : logs = logs ?? [],
        tasks = tasks ?? [],
        questions = questions ?? [],
        reports = reports ?? [],
        medical = medical ?? [],
        vaccines = vaccines ?? [],
        allergies = allergies ?? [];

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'species': species.name,
        'breedName': breedName,
        'breedName2': breedName2,
        'breedConfidence': breedConfidence.name,
        'breedFreeText': breedFreeText,
        'birth': birth?.millisecondsSinceEpoch,
        'birthPrecision': birthPrecision.name,
        'neutered': neutered.name,
        'outdoorAccess': outdoorAccess.name,
        'vaxHistory': vaxHistory.name,
        'status': status.name,
        'memorialAt': memorialAt?.millisecondsSinceEpoch,
        'sex': sex.name,
        'regNo': regNo,
        'mainClinic': mainClinic,
        'mainClinicPhone': mainClinicPhone,
        'food': food,
        'meds': meds,
        'insurance': insurance,
        'memo': memo,
        'social': social.name,
        'walkArea': walkArea,
        'sizeOverride': sizeOverride?.name,
        'logs': logs.map((e) => e.toJson()).toList(),
        'tasks': tasks.map((e) => e.toJson()).toList(),
        'questions': questions.map((e) => e.toJson()).toList(),
        'reports': reports.map((e) => e.toJson()).toList(),
        'medical': medical.map((e) => e.toJson()).toList(),
        'vaccines': vaccines.map((e) => e.toJson()).toList(),
        'allergies': allergies.map((e) => e.toJson()).toList(),
      };

  static Pet fromJson(Map<String, dynamic> j) => Pet(
        id: j['id'],
        name: j['name'],
        species: Species.values.byName(j['species']),
        breedName: j['breedName'],
        breedName2: j['breedName2'],
        breedConfidence: BreedConfidence.values.byName(j['breedConfidence']),
        breedFreeText: j['breedFreeText'],
        birth: j['birth'] == null
            ? null
            : DateTime.fromMillisecondsSinceEpoch(j['birth']),
        birthPrecision: BirthPrecision.values.byName(j['birthPrecision']),
        neutered: Tri.values.byName(j['neutered']),
        outdoorAccess: Tri.values.byName(j['outdoorAccess']),
        vaxHistory: VaxHistory.values.byName(j['vaxHistory']),
        status: PetStatus.values.byName(j['status']),
        memorialAt: j['memorialAt'] == null
            ? null
            : DateTime.fromMillisecondsSinceEpoch(j['memorialAt']),
        sex: Sex.values.byName(j['sex'] ?? 'unknown'),
        regNo: j['regNo'],
        mainClinic: j['mainClinic'],
        mainClinicPhone: j['mainClinicPhone'],
        food: j['food'],
        meds: j['meds'],
        insurance: j['insurance'],
        memo: j['memo'],
        social: Social.values.byName(j['social'] ?? 'unknown'),
        walkArea: j['walkArea'],
        sizeOverride: j['sizeOverride'] == null
            ? null
            : DogSize.values.byName(j['sizeOverride']),
        logs: (j['logs'] as List).map((e) => LogEntry.fromJson(e)).toList(),
        tasks: (j['tasks'] as List).map((e) => CareTask.fromJson(e)).toList(),
        questions:
            (j['questions'] as List).map((e) => Question.fromJson(e)).toList(),
        reports:
            (j['reports'] as List).map((e) => VisitReport.fromJson(e)).toList(),
        medical: ((j['medical'] ?? []) as List)
            .map((e) => MedicalRecord.fromJson(e))
            .toList(),
        vaccines: ((j['vaccines'] ?? []) as List)
            .map((e) => VaccineRecord.fromJson(e))
            .toList(),
        allergies: ((j['allergies'] ?? []) as List)
            .map((e) => AllergyRecord.fromJson(e))
            .toList(),
      );
}
