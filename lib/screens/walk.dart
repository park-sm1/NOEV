import 'package:flutter/material.dart';
import '../main.dart';
import '../models.dart';
import '../theme.dart';
import '../logic/cards.dart';
import '../logic/walk.dart';
import 'care.dart';
import 'dog_park.dart';
import 'medical_history.dart';
import 'pet_info.dart';

/// 산책 친구 (강아지 보호자용)
///
/// 동네에서 같이 산책할 보호자를 찾고, 반려견끼리 천천히 친해질 수 있게
/// 작은 산책 모임을 만들거나 참여한다.
///
///   모임 찾기  — 우리 아이와 잘 맞는 순서로, 맞는 이유·주의할 점과 함께
///   내 모임   — 연 모임과 참여한 모임. 다녀오면 기록에 남긴다
///   나가기 전에 — 점검표, 법으로 정해진 것, 처음 만날 때 인사법, 안전 수칙
///
/// 지금은 서버가 없어서 이 기기에서 만든 모임만 보인다. 화면에 그렇게 적는다.
/// 예시 모임은 "예시"로 표시하고 참여할 수 없게 한다.
class WalkScreen extends StatefulWidget {
  final int initialTab;
  const WalkScreen({super.key, this.initialTab = 0});
  @override
  State<WalkScreen> createState() => _WalkScreenState();
}

class _WalkScreenState extends State<WalkScreen> {
  late int tab = widget.initialTab;
  bool onlyFit = false;
  bool showExamples = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final p = store.pet;
        if (p == null) return const SubPage(title: '산책 친구', child: SizedBox());

        if (p.species != Species.dog) {
          return SubPage(
            title: '산책 친구',
            child: ListView(padding: const EdgeInsets.all(18), children: [
              const NCard(
                dashed: true,
                child: Text(
                    '산책 모임은 강아지 보호자를 위한 기능이에요. '
                    '강아지를 함께 키우고 있다면 내 아이 탭에서 아이를 바꿔 주세요.',
                    style: T.bodyS),
              ),
              if (store.pets.any((x) => x.species == Species.dog)) ...[
                const SizedBox(height: 12),
                Wrap(
                  children: store.pets
                      .where((x) =>
                          x.species == Species.dog &&
                          x.status == PetStatus.active)
                      .map((x) => NPill(x.name,
                          on: false, onTap: () => store.selectPet(x.id)))
                      .toList(),
                ),
              ],
            ]),
          );
        }

        final memorial = p.status == PetStatus.memorial;
        return SubPage(
          title: '산책 친구',
          actions: [
            if (!memorial)
              TextButton(
                onPressed: () =>
                    openPage(context, const WalkMeetupForm()),
                child: Text('＋ 모임 만들기',
                    style: T.label.copyWith(color: T.teal)),
              ),
          ],
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 4, 18, 28),
            children: [
              _profile(context, p),
              const SizedBox(height: 14),
              Row(children: [
                Expanded(child: _tabBtn(0, '모임 찾기')),
                const SizedBox(width: 8),
                Expanded(child: _tabBtn(1, '내 모임')),
                const SizedBox(width: 8),
                Expanded(child: _tabBtn(2, '나가기 전에')),
              ]),
              const SizedBox(height: 14),
              if (memorial)
                const NCard(
                    dashed: true,
                    child: Text('추모 중인 아이는 모임에 참여하지 않아요.', style: T.sub))
              else if (tab == 0)
                ..._find(context, p)
              else if (tab == 1)
                ..._mine(context, p)
              else
                ..._prepare(context, p),
            ],
          ),
        );
      },
    );
  }

  Widget _tabBtn(int i, String label) {
    final on = tab == i;
    return InkWell(
      onTap: () => setState(() => tab = i),
      borderRadius: BorderRadius.circular(T.radiusBtn),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: on ? T.teal : Colors.transparent,
          borderRadius: BorderRadius.circular(T.radiusBtn),
          border: Border.all(color: on ? T.teal : T.rule2),
        ),
        child: Text(label,
            style: TextStyle(
                fontFamily: T.body,
                fontSize: 13,
                fontWeight: on ? FontWeight.w500 : FontWeight.w300,
                color: on ? Colors.white : T.soft)),
      ),
    );
  }

  /// 우리 아이 산책 프로필
  Widget _profile(BuildContext context, Pet p) {
    final sz = WalkLogic.sizeOf(p);
    final area = (p.walkArea ?? '').trim();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
          color: T.deep, borderRadius: BorderRadius.circular(T.radiusCard)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
            child: Text('${p.name}의 산책 프로필',
                style: T.label.copyWith(color: const Color(0x99DDE8E2))),
          ),
          InkWell(
            onTap: () => openPage(context, const PetInfoScreen()),
            child: Padding(
              padding: const EdgeInsets.all(2),
              child: Text('수정',
                  style: T.label.copyWith(color: const Color(0xFFDDE8E2))),
            ),
          ),
        ]),
        const SizedBox(height: 8),
        _pline('크기',
            sz.size == null ? '아직 몰라요' : '${WalkLogic.sizeLabel(sz.size!)}견 · ${sz.basis}'),
        _pline('사회성', WalkLogic.socialLabel(p.social)),
        _pline('동네', area.isEmpty ? '아직 안 정했어요' : area),
      ]),
    );
  }

  Widget _pline(String k, String v) => Padding(
        padding: const EdgeInsets.only(top: 3),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(
              width: 52,
              child: Text(k,
                  style: const TextStyle(
                      fontFamily: T.body,
                      fontSize: 12.5,
                      color: Color(0x99DDE8E2)))),
          Expanded(
            child: Text(v,
                style: const TextStyle(
                    fontFamily: T.body,
                    fontSize: 13.5,
                    color: Color(0xFFFCFDFA))),
          ),
        ]),
      );

  // ───────── 모임 찾기 ─────────
  List<Widget> _find(BuildContext context, Pet p) {
    var list = WalkLogic.sortByFit(p, store.walkMeetups)
        .where((m) => m.hostPetId != p.id)
        .toList();
    if (onlyFit) list = list.where((m) => WalkLogic.fit(p, m).warns == 0).toList();

    return [
      const NCard(
        dashed: true,
        child: Text(
            '지금은 이 기기에서 만든 모임만 보여요. 서버가 연결되면 같은 동네 보호자의 모임이 여기에 나타납니다. '
            'NOEV는 참여자의 신원을 확인하지 않으니, 처음 만날 때는 공개된 장소에서 만나 주세요.',
            style: T.sub),
      ),
      const SizedBox(height: 10),
      Wrap(children: [
        NPill('맞는 모임만',
            on: onlyFit, onTap: () => setState(() => onlyFit = !onlyFit)),
        NPill('예시 보기',
            on: showExamples,
            onTap: () => setState(() => showExamples = !showExamples)),
      ]),
      if (list.isEmpty && !showExamples)
        NCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('아직 열린 모임이 없어요', style: T.bodyM),
            const SizedBox(height: 4),
            const Text(
                '먼저 모임을 열어 보세요. 2~3마리 작은 모임부터 시작하면 아이들도 보호자도 덜 부담스러워요.',
                style: T.sub),
            const SizedBox(height: 10),
            NButton('모임 만들기',
                onTap: () => openPage(context, const WalkMeetupForm())),
          ]),
        ),
      ...list.map((m) => _card(context, p, m)),
      if (showExamples) ...[
        const SectionLabel('예시 모임'),
        ...WalkLogic.examples().map((m) => _card(context, p, m, example: true)),
      ],
      const SizedBox(height: 6),
      MenuTile(
          icon: Icons.park_outlined,
          title: '근처 반려견 놀이터',
          sub: '목줄을 풀고 뛰어놀 수 있는 곳',
          onTap: () => openPage(context, const DogParkScreen())),
    ];
  }

  Widget _card(BuildContext context, Pet p, WalkMeetup m,
      {bool example = false}) {
    final f = WalkLogic.fit(p, m);
    final joined = m.joinedPetIds.contains(p.id);
    final host = m.hostPetId == p.id;
    final shown = f.notes.take(3).toList();

    return Padding(
      padding: const EdgeInsets.only(bottom: T.cardGap),
      child: NCard(
        selected: joined || host,
        onTap: () => _detail(context, p, m, example: example),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              child: Text(m.title,
                  style: const TextStyle(
                      fontFamily: T.body,
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: T.ink)),
            ),
            if (example)
              Text('예시', style: T.label.copyWith(color: T.gold))
            else if (m.cancelled)
              Text('취소됨', style: T.label.copyWith(color: T.stamp))
            else if (host)
              Text('내가 연 모임', style: T.label.copyWith(color: T.teal))
            else if (joined)
              Text('참여 중', style: T.label.copyWith(color: T.teal)),
          ]),
          const SizedBox(height: 4),
          Text(WalkLogic.repeatLabel(m), style: T.bodyS),
          Text('${m.place} · ${m.area}', style: T.sub),
          const SizedBox(height: 7),
          Wrap(children: [
            NTag(WalkLogic.sizesLabel(m.sizes)),
            NTag(WalkLogic.paceLabel(m.pace)),
            NTag('${m.minutes}분'),
            NTag('${m.count}/${m.capacity}마리'),
          ]),
          Text('모임장 ${m.hostPetName} (${m.hostBreed})', style: T.fine),
          if (shown.isNotEmpty) ...[
            const SizedBox(height: 6),
            ...shown.map(_note),
          ],
        ]),
      ),
    );
  }

  Widget _note(FitNote n) {
    final (icon, color) = switch (n.level) {
      FitLevel.good => (Icons.check_circle_outline, T.teal),
      FitLevel.warn => (Icons.error_outline, T.stamp),
      FitLevel.info => (Icons.info_outline, T.faint),
    };
    return Padding(
      padding: const EdgeInsets.only(top: 3),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icon, size: 14, color: color),
        ),
        const SizedBox(width: 6),
        Expanded(
            child: Text(n.text,
                style: TextStyle(
                    fontFamily: T.body,
                    fontSize: 12.5,
                    height: 1.5,
                    color: n.level == FitLevel.warn ? T.stampInk : T.soft))),
      ]),
    );
  }

  void _detail(BuildContext context, Pet p, WalkMeetup m,
      {bool example = false}) {
    final f = WalkLogic.fit(p, m);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: T.appBg,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.72,
        maxChildSize: 0.92,
        builder: (ctx, sc) => AnimatedBuilder(
          animation: store,
          builder: (ctx, _) {
            final joined = m.joinedPetIds.contains(p.id);
            final host = m.hostPetId == p.id;
            return ListView(
              controller: sc,
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
              children: [
                Text(m.title, style: T.h2),
                const SizedBox(height: 6),
                Text(WalkLogic.repeatLabel(m), style: T.bodyS),
                Text('${m.place} · ${m.area}', style: T.sub),
                const SizedBox(height: 10),
                Wrap(children: [
                  NTag(WalkLogic.sizesLabel(m.sizes)),
                  NTag(WalkLogic.paceLabel(m.pace)),
                  NTag('${m.minutes}분'),
                  NTag('${m.count}/${m.capacity}마리'),
                ]),
                Text('모임장 ${m.hostPetName} (${m.hostBreed})', style: T.sub),
                if ((m.note ?? '').isNotEmpty) ...[
                  const SizedBox(height: 12),
                  NCard(child: Text(m.note!, style: T.bodyS)),
                ],
                if (f.notes.isNotEmpty) ...[
                  SectionLabel('${p.name}에게 맞는지'),
                  ...f.notes.map(_note),
                ],
                const SectionLabel('챙길 것'),
                const Text('목줄(2m 이내) · 인식표 · 배변봉투 · 물', style: T.bodyS),
                const SizedBox(height: 18),
                if (example)
                  const NCard(
                      dashed: true,
                      child: Text('예시 모임이라 참여할 수 없어요. 화면 구성을 보여드리기 위한 것입니다.',
                          style: T.sub))
                else if (m.cancelled) ...[
                  const NCard(
                      dashed: true,
                      child: Text('모임장이 취소한 모임이에요.', style: T.sub)),
                  const SizedBox(height: 9),
                  NButton('목록에서 지우기', secondary: true, onTap: () {
                    store.deleteMeetup(m.id);
                    Navigator.pop(ctx);
                  }),
                ] else if (host) ...[
                  NButton('다녀왔어요 · 기록에 남기기', onTap: () {
                    store.logWalk(m);
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                        content: Text('기록에 산책 모임을 남겼어요'),
                        duration: Duration(seconds: 2)));
                  }),
                  const SizedBox(height: 9),
                  NButton('모임 취소', color: T.soft, onTap: () {
                    store.cancelMeetup(m.id);
                    Navigator.pop(ctx);
                  }),
                ] else ...[
                  NButton(
                      joined
                          ? '참여 취소'
                          : (m.full ? '자리가 다 찼어요' : '${p.name}(으)로 참여하기'),
                      secondary: joined,
                      onTap: (!joined && m.full)
                          ? null
                          : () {
                              final now = store.toggleJoin(m.id);
                              ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                      content: Text(now
                                          ? '참여했어요. 모임 12시간 전부터 홈에 알려드려요.'
                                          : '참여를 취소했어요'),
                                      duration: const Duration(seconds: 2)));
                            }),
                  if (joined) ...[
                    const SizedBox(height: 9),
                    NButton('다녀왔어요 · 기록에 남기기', onTap: () {
                      store.logWalk(m);
                      Navigator.pop(ctx);
                    }),
                  ],
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  // ───────── 내 모임 ─────────
  List<Widget> _mine(BuildContext context, Pet p) {
    final hosted = store.walkMeetups.where((m) => m.hostPetId == p.id).toList();
    final joined =
        store.walkMeetups.where((m) => m.joinedPetIds.contains(p.id)).toList();
    int byTime(WalkMeetup a, WalkMeetup b) =>
        a.nextTime().compareTo(b.nextTime());
    hosted.sort(byTime);
    joined.sort(byTime);

    if (hosted.isEmpty && joined.isEmpty) {
      return [
        NCard(
          dashed: true,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('아직 연 모임도, 참여한 모임도 없어요.', style: T.sub),
            const SizedBox(height: 10),
            NButton('모임 만들기',
                onTap: () => openPage(context, const WalkMeetupForm())),
          ]),
        ),
      ];
    }

    final walks = p.logs
        .where((l) => (l.text ?? '').startsWith('산책 모임'))
        .length;
    return [
      if (walks > 0)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Text('지금까지 산책 모임 $walks번 다녀왔어요', style: T.sub),
        ),
      if (hosted.isNotEmpty) ...[
        const SectionLabel('내가 연 모임', top: 4),
        ...hosted.map((m) => _card(context, p, m)),
      ],
      if (joined.isNotEmpty) ...[
        const SectionLabel('참여한 모임'),
        ...joined.map((m) => _card(context, p, m)),
      ],
    ];
  }

  // ───────── 나가기 전에 ─────────
  List<Widget> _prepare(BuildContext context, Pet p) {
    final ready = WalkLogic.readiness(p);
    return [
      SectionLabel('${p.name} 점검', top: 4),
      ...ready.map((r) {
        final (icon, color) = switch (r.level) {
          FitLevel.good => (Icons.check_circle_outline, T.teal),
          FitLevel.warn => (Icons.error_outline, T.stamp),
          FitLevel.info => (Icons.info_outline, T.faint),
        };
        VoidCallback? tap;
        if (r.action == 'info') {
          tap = () => openPage(context, const PetInfoScreen());
        } else if (r.action == 'vaccine') {
          tap = () => openPage(context, const MedicalHistoryScreen());
        }
        return Padding(
          padding: const EdgeInsets.only(bottom: T.cardGap),
          child: NCard(
            onTap: tap,
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(r.title,
                          style: const TextStyle(
                              fontFamily: T.body, fontSize: 14.5, color: T.ink)),
                      const SizedBox(height: 2),
                      Text(r.detail, style: T.sub),
                    ]),
              ),
              if (tap != null)
                const Icon(Icons.chevron_right, size: 18, color: T.faint),
            ]),
          ),
        );
      }),
      if (WalkLogic.vaccineState(p).overdue)
        MenuTile(
            icon: Icons.event_available_outlined,
            title: '케어 일정 열기',
            sub: '지난 접종 일정 확인',
            onTap: () => openPage(context, const CareScreen())),

      const SectionLabel('외출할 때 법으로 정해진 것'),
      NCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          for (final r in WalkLogic.rules)
            Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(r[0],
                        style: const TextStyle(
                            fontFamily: T.body,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: T.ink)),
                    Text(r[1], style: T.sub),
                  ]),
            ),
          const Text('동물보호법에 따른 의무이며, 지키지 않으면 과태료가 부과될 수 있어요 (최대 50만 원).',
              style: T.fine),
        ]),
      ),

      const SectionLabel('처음 만났을 때'),
      NCard(
        child: Column(children: [
          for (var i = 0; i < WalkLogic.greeting.length; i++)
            Padding(
              padding: EdgeInsets.only(
                  bottom: i == WalkLogic.greeting.length - 1 ? 0 : 11),
              child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 22,
                      height: 22,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                          color: T.wash, shape: BoxShape.circle),
                      child: Text('${i + 1}',
                          style: const TextStyle(
                              fontFamily: T.mono,
                              fontSize: 11,
                              color: T.deep)),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(WalkLogic.greeting[i][0],
                                style: const TextStyle(
                                    fontFamily: T.body,
                                    fontSize: 14,
                                    color: T.ink)),
                            Text(WalkLogic.greeting[i][1], style: T.sub),
                          ]),
                    ),
                  ]),
            ),
        ]),
      ),

      const SectionLabel('이럴 땐 쉬어 가요'),
      NCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: WalkLogic.skipWhen
              .map((s) => Padding(
                    padding: const EdgeInsets.only(bottom: 3),
                    child: Text('· $s', style: T.bodyS),
                  ))
              .toList(),
        ),
      ),

      const SectionLabel('보호자끼리 지킬 것'),
      NCard(
        dashed: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: WalkLogic.safety
              .map((s) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text('· $s', style: T.sub),
                  ))
              .toList(),
        ),
      ),
      const SizedBox(height: 12),
      MenuTile(
          icon: Icons.park_outlined,
          title: '근처 반려견 놀이터',
          sub: '목줄을 풀고 뛰어놀 수 있는 곳',
          onTap: () => openPage(context, const DogParkScreen())),
    ];
  }
}

/// 산책 모임 만들기
class WalkMeetupForm extends StatefulWidget {
  const WalkMeetupForm({super.key});
  @override
  State<WalkMeetupForm> createState() => _WalkMeetupFormState();
}

class _WalkMeetupFormState extends State<WalkMeetupForm> {
  final title = TextEditingController();
  late final TextEditingController area =
      TextEditingController(text: store.pet?.walkArea ?? '');
  final place = TextEditingController();
  final note = TextEditingController();
  DateTime day = DateTime.now().add(const Duration(days: 1));
  TimeOfDay time = const TimeOfDay(hour: 7, minute: 30);
  int minutes = 40;
  int capacity = 4;
  WalkRepeat repeat = WalkRepeat.once;
  WalkPace pace = WalkPace.normal;
  late Set<DogSize> sizes = {
    if (store.pet != null && WalkLogic.sizeOf(store.pet!).size != null)
      WalkLogic.sizeOf(store.pet!).size!
  };
  bool agree = false;
  String? error;

  @override
  void dispose() {
    for (final c in [title, area, place, note]) {
      c.dispose();
    }
    super.dispose();
  }

  DateTime get _when =>
      DateTime(day.year, day.month, day.day, time.hour, time.minute);

  Future<void> _pickDay() async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: day,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 60)),
    );
    if (d != null) setState(() => day = d);
  }

  Future<void> _pickTime() async {
    final t = await showTimePicker(context: context, initialTime: time);
    if (t != null) setState(() => time = t);
  }

  void _submit() {
    final p = store.pet!;
    String? e;
    if (title.text.trim().isEmpty) {
      e = '모임 이름을 적어 주세요.';
    } else if (area.text.trim().isEmpty) {
      e = '동네를 적어 주세요. 예: 수영구 광안동';
    } else if (place.text.trim().isEmpty) {
      e = '만날 장소를 적어 주세요.';
    } else if (WalkLogic.looksLikeHome(place.text)) {
      e = '집 주소처럼 보여요. 공원 입구나 산책로처럼 누구나 오가는 장소를 적어 주세요.';
    } else if (!_when.isAfter(DateTime.now())) {
      e = '지난 시간이에요. 날짜와 시간을 다시 골라 주세요.';
    } else if (!agree) {
      e = '아래 약속에 동의해 주세요.';
    }
    if (e != null) {
      setState(() => error = e);
      return;
    }
    store.addMeetup(WalkMeetup(
      id: store.uid(),
      title: title.text.trim(),
      area: area.text.trim(),
      place: place.text.trim(),
      when: _when,
      minutes: minutes,
      repeat: repeat,
      capacity: capacity,
      sizes: sizes.length == 3 ? const [] : sizes.toList(),
      pace: pace,
      note: note.text.trim().isEmpty ? null : note.text.trim(),
      hostPetId: p.id,
      hostPetName: p.name,
      hostBreed: PetLogic.breedLabel(p),
      createdAt: DateTime.now(),
    ));
    // 처음 적은 동네는 산책 프로필에도 남긴다.
    if ((p.walkArea ?? '').isEmpty) {
      store.updatePet((x) => x.walkArea = area.text.trim());
    }
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('모임을 열었어요. 내 모임에서 볼 수 있어요.'),
        duration: Duration(seconds: 2)));
  }

  @override
  Widget build(BuildContext context) {
    final p = store.pet!;
    final mine = WalkLogic.sizeOf(p).size;
    return SubPage(
      title: '산책 모임 만들기',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 4, 18, 28),
        children: [
          Text('모임장: ${p.name} (${PetLogic.breedLabel(p)})', style: T.sub),

          const SectionLabel('모임 이름', top: 14),
          TextField(
              controller: title,
              maxLength: 30,
              style: T.bodyM,
              decoration: nInput('예: 출근 전 소형견 아침 산책')),

          const SectionLabel('어디서', top: 4),
          TextField(
              controller: area,
              style: T.bodyM,
              decoration: nInput('동네 (예: 수영구 광안동)')),
          const SizedBox(height: 8),
          TextField(
              controller: place,
              style: T.bodyM,
              decoration: nInput('만날 장소 (예: 민락수변공원 입구)')),
          const Text('공원 입구, 산책로처럼 누구나 오가는 곳을 적어 주세요. 집 주소는 적지 않아요.',
              style: T.fine),

          const SectionLabel('언제'),
          Row(children: [
            Expanded(
              child: NCard(
                onTap: _pickDay,
                child: Text(
                    '${day.month}월 ${day.day}일 (${const ['월', '화', '수', '목', '금', '토', '일'][day.weekday - 1]})',
                    style: T.bodyM),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: NCard(
                onTap: _pickTime,
                child: Text(
                    '${time.hour < 12 ? '오전' : '오후'} ${time.hour % 12 == 0 ? 12 : time.hour % 12}:${time.minute.toString().padLeft(2, '0')}',
                    style: T.bodyM),
              ),
            ),
          ]),
          const SizedBox(height: 6),
          Wrap(children: [
            NPill('한 번',
                on: repeat == WalkRepeat.once,
                onTap: () => setState(() => repeat = WalkRepeat.once)),
            NPill('매주 같은 시간',
                on: repeat == WalkRepeat.weekly,
                onTap: () => setState(() => repeat = WalkRepeat.weekly)),
          ]),
          Wrap(
            children: [20, 30, 40, 60]
                .map((m) => NPill('$m분',
                    on: minutes == m,
                    onTap: () => setState(() => minutes = m)))
                .toList(),
          ),

          const SectionLabel('누구와'),
          const Text('함께할 반려견 수 (모임장 포함)', style: T.sub),
          const SizedBox(height: 4),
          Wrap(
            children: [2, 3, 4, 6, 8]
                .map((c) => NPill('$c마리',
                    on: capacity == c,
                    onTap: () => setState(() => capacity = c)))
                .toList(),
          ),
          const Text('처음 여는 모임은 3~4마리를 권해요. 많을수록 다툼이 생기기 쉬워요.', style: T.fine),
          const SizedBox(height: 10),
          const Text('크기 (여러 개 고를 수 있어요)', style: T.sub),
          const SizedBox(height: 4),
          Wrap(
            children: DogSize.values
                .map((s) => NPill(
                    '${WalkLogic.sizeLabel(s)}${s == mine ? ' (우리 아이)' : ''}',
                    on: sizes.contains(s),
                    onTap: () => setState(() {
                          sizes.contains(s) ? sizes.remove(s) : sizes.add(s);
                        })))
                .toList(),
          ),
          const Text('하나도 고르지 않으면 크기 무관으로 열려요. 체급 차이가 크면 놀다가 다치기 쉬워요.',
              style: T.fine),
          const SizedBox(height: 10),
          const Text('걷는 속도', style: T.sub),
          const SizedBox(height: 4),
          Wrap(
            children: WalkPace.values
                .map((v) => NPill(WalkLogic.paceLabel(v),
                    on: pace == v, onTap: () => setState(() => pace = v)))
                .toList(),
          ),

          const SectionLabel('하고 싶은 말'),
          TextField(
              controller: note,
              maxLines: 3,
              maxLength: 200,
              style: T.bodyM,
              decoration: nInput('예: 비 오면 쉬어요. 인사 안 해도 괜찮은 모임이에요.')),

          NCard(
            selected: agree,
            onTap: () => setState(() => agree = !agree),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(agree ? Icons.check_circle : Icons.circle_outlined,
                  size: 20, color: agree ? T.teal : T.faint),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                    '공개된 장소에서 만나고, 목줄(2m 이내)·인식표·배변봉투를 챙깁니다. '
                    '모임 중 생긴 일은 보호자끼리 책임지며 NOEV가 중개하지 않는다는 것을 압니다.',
                    style: T.bodyS),
              ),
            ]),
          ),
          if (error != null) ...[
            const SizedBox(height: 10),
            Text(error!,
                style: const TextStyle(
                    fontFamily: T.body, fontSize: 13, color: T.stamp)),
          ],
          const SizedBox(height: 16),
          NButton('모임 열기', onTap: _submit),
        ],
      ),
    );
  }
}
