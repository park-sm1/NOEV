import 'package:flutter/material.dart';
import '../main.dart';
import '../models.dart';
import '../theme.dart';
import '../logic/cards.dart';
import '../services/link_service.dart';
import 'allergy.dart';
import 'care.dart';
import 'edit_pet.dart';
import 'farewell.dart';
import 'guide.dart';
import 'log_entry.dart';
import 'medical_history.dart';
import 'onboarding.dart';
import 'pet_info.dart';
import 'records.dart';
import 'walk.dart';
import '../logic/walk.dart';
import 'report.dart';

/// 내 아이 탭.
///
/// 아이에 관한 것은 전부 이 화면에서 시작한다.
///   위쪽   — 누구인지 (프로필, 등록 정보)
///   가운데 — 지금 상태 (체중, 다음 일정, 알레르기)
///   아래쪽 — 건강 수첩 (진료·접종, 알레르기, 일정, 기록, 진료 준비)
///
/// 예전에는 프로필은 더보기에, 기록은 기록 탭에, 일정은 더보기 안쪽에 흩어져 있었다.
class MyPetScreen extends StatelessWidget {
  const MyPetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final p = store.pet;
        if (p == null) return const SizedBox();
        final memorial = p.status == PetStatus.memorial;

        return ListView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
          children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text('내 아이', style: T.h2),
              InkWell(
                onTap: () => openPage(context, const OnboardingScreen()),
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child:
                      Text('＋ 아이 추가', style: T.label.copyWith(color: T.teal)),
                ),
              ),
            ]),

            // 여러 마리면 위에서 바로 바꾼다
            if (store.pets.length > 1) ...[
              const SizedBox(height: 10),
              Wrap(
                children: store.pets
                    .map((x) => NPill(
                        x.status == PetStatus.memorial
                            ? '${x.name} · 추모'
                            : x.name,
                        on: x.id == p.id,
                        onTap: () => store.selectPet(x.id)))
                    .toList(),
              ),
            ],

            const SizedBox(height: 10),
            _profile(context, p),

            if (!memorial) ...[
              const SizedBox(height: T.cardGap),
              _status(context, p),
            ],

            // ── 건강 수첩 ──
            const SectionLabel('건강 수첩'),
            MenuTile(
                icon: Icons.medical_information_outlined,
                title: '진료와 접종 기록',
                sub: '어느 병원에서 무엇을 했는지 · 다른 병원에 그대로 보여주기',
                badge: p.medical.length + p.vaccines.length == 0
                    ? null
                    : '${p.medical.length + p.vaccines.length}',
                onTap: () => openPage(context, const MedicalHistoryScreen())),
            MenuTile(
                icon: Icons.healing_outlined,
                title: '알레르기와 음식',
                sub: '조심할 재료, 주면 안 되는 것, 대체 상품',
                badge: p.allergies.isEmpty ? null : '${p.allergies.length}',
                onTap: () => openPage(context, const AllergyScreen())),
            if (!memorial)
              MenuTile(
                  icon: Icons.event_available_outlined,
                  title: '케어 일정',
                  sub: '접종 · 구충 · 검진 예정일과 알림',
                  badge: _openTasks(p) == 0 ? null : '${_openTasks(p)}',
                  onTap: () => openPage(context, const CareScreen())),
            MenuTile(
                icon: Icons.edit_note_outlined,
                title: '매일 기록',
                sub: '체중 · 밥 · 화장실 · 증상 · 약 · 사진',
                badge: p.logs.isEmpty ? null : '${p.logs.length}',
                onTap: () => openPage(context,
                    const SubPage(title: '기록', child: RecordsScreen()))),
            if (!memorial)
              MenuTile(
                  icon: Icons.assignment_outlined,
                  title: '진료 준비 카드',
                  sub: '증상 · 접종 · 알레르기 · 질문을 한 장으로',
                  onTap: () => openPage(context, const ReportScreen())),

            // ── 생활 정보 ──
            SectionLabel('생활 · 등록 정보',
                action: '수정',
                onAction: () => openPage(context, const PetInfoScreen())),
            _lifeInfo(context, p),

            // ── 산책 (강아지만) ──
            if (p.species == Species.dog && !memorial) ...[
              const SectionLabel('산책'),
              _walkTile(context, p),
            ],

            // ── 품종 ──
            const SectionLabel('품종 정보'),
            MenuTile(
                icon: Icons.menu_book_outlined,
                title: '${PetLogic.breedLabel(p)} 건강 가이드',
                sub: '잘 겪는 질환 · 예방접종 · 물어볼 질문',
                onTap: () => openPage(context,
                    const SubPage(title: '품종 가이드', child: GuideScreen()))),

            if (memorial)
              MenuTile(
                  icon: Icons.spa_outlined,
                  title: '작별 안내',
                  sub: '장례 절차와 이후에 해야 할 일',
                  onTap: () => openPage(context, const FarewellScreen())),
          ],
        );
      },
    );
  }

  /// 다음 산책 모임을 보여주는 칸
  Widget _walkTile(BuildContext context, Pet p) {
    final mine = store.walkMeetups
        .where((m) =>
            !m.cancelled &&
            !m.past &&
            (m.hostPetId == p.id || m.joinedPetIds.contains(p.id)))
        .toList()
      ..sort((a, b) => a.nextTime().compareTo(b.nextTime()));
    final next = mine.isEmpty ? null : mine.first;
    return MenuTile(
        icon: Icons.directions_walk,
        title: '산책 친구',
        sub: next == null
            ? '동네에서 같이 걸을 친구와 모임 찾기'
            : '다음 모임 · ${WalkLogic.repeatLabel(next)}',
        badge: mine.isEmpty ? null : '${mine.length}',
        onTap: () =>
            openPage(context, WalkScreen(initialTab: next == null ? 0 : 1)));
  }

  static int _openTasks(Pet p) => p.tasks.where((t) => !t.done).length;

  static String _sex(Pet p) {
    final s = switch (p.sex) {
      Sex.male => '수컷',
      Sex.female => '암컷',
      Sex.unknown => null,
    };
    final n = switch (p.neutered) {
      Tri.yes => '중성화 함',
      Tri.no => '중성화 안 함',
      Tri.unknown => null,
    };
    return [s, n].whereType<String>().join(' · ');
  }

  /// 프로필 카드. 채운 정도를 링으로 보여주고 빈 항목을 알려준다.
  Widget _profile(BuildContext context, Pet p) {
    final fill = store.profileFill;
    final sexLine = _sex(p);
    return NCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          ProgressRing(
              value: fill.all == 0 ? 0 : fill.done / fill.all,
              size: 54,
              quiet: p.status == PetStatus.memorial,
              label: '${fill.done}/${fill.all}'),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(p.name,
                      style: const TextStyle(
                          fontFamily: T.disp, fontSize: 21, color: T.ink)),
                  const SizedBox(height: 2),
                  Text(
                      '${p.species == Species.dog ? '강아지' : '고양이'} · '
                      '${PetLogic.breedLabel(p)} · ${PetLogic.ageLabel(p)}',
                      style: T.bodyS),
                  if (sexLine.isNotEmpty) Text(sexLine, style: T.sub),
                  if ((p.regNo ?? '').isNotEmpty)
                    Text('등록번호 ${p.regNo}',
                        style: const TextStyle(
                            fontFamily: T.mono, fontSize: 11.5, color: T.faint)),
                ]),
          ),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(
            child: NButton('프로필 수정',
                secondary: true,
                onTap: () => openPage(context, const EditPetScreen())),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: NButton('기록 남기기',
                onTap: p.status == PetStatus.memorial
                    ? null
                    : () => openPage(context, const LogEntryScreen())),
          ),
        ]),
        if (fill.missing.isNotEmpty && p.status != PetStatus.memorial) ...[
          const SizedBox(height: 10),
          Text('아직 비어 있는 것: ${fill.missing.join(' · ')}', style: T.fine),
        ],
      ]),
    );
  }

  /// 지금 상태 세 칸: 체중 · 다음 일정 · 알레르기
  Widget _status(BuildContext context, Pet p) {
    final lw = PetLogic.lastWeight(p);
    final wc = PetLogic.weightChange(p);
    final open = p.tasks.where((t) => !t.done && t.due != null).toList()
      ..sort((a, b) => a.due!.compareTo(b.due!));
    final next = open.isEmpty ? null : open.first;
    final dday =
        next == null ? null : next.due!.difference(DateTime.now()).inDays;
    final active = store.activeAllergies.length;

    Widget cell(String label, String value, String sub, VoidCallback tap,
            {bool warn = false}) =>
        Expanded(
          child: InkWell(
            onTap: tap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 4),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: T.label),
                    const SizedBox(height: 5),
                    Text(value,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontFamily: T.mono,
                            fontSize: 17,
                            color: warn ? T.stamp : T.ink)),
                    const SizedBox(height: 2),
                    Text(sub,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: T.fine),
                  ]),
            ),
          ),
        );

    return NCard(
      padding: const EdgeInsets.fromLTRB(10, 12, 10, 12),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        cell(
            '체중',
            lw == null ? '—' : '${lw.num!.toStringAsFixed(1)}kg',
            lw == null
                ? '기록 없음'
                : (wc == null
                    ? '${lw.at.month}.${lw.at.day} 기록'
                    : '${wc.pct >= 0 ? '+' : ''}${wc.pct.toStringAsFixed(1)}%'),
            () => openPage(
                context, const LogEntryScreen(initial: LogType.weight))),
        Container(width: 1, height: 52, color: T.rule),
        cell(
            '다음 일정',
            dday == null ? '—' : (dday < 0 ? '${-dday}일 지남' : 'D-$dday'),
            next == null ? '예정 없음' : next.name,
            () => openPage(context, const CareScreen()),
            warn: dday != null && dday < 0),
        Container(width: 1, height: 52, color: T.rule),
        cell('알레르기', active == 0 ? '—' : '$active건',
            active == 0 ? '기록 없음' : '의심·확인 포함',
            () => openPage(context, const AllergyScreen())),
      ]),
    );
  }

  /// 생활·등록 정보 요약. 비어 있으면 적어 달라고 안내한다.
  Widget _lifeInfo(BuildContext context, Pet p) {
    final rows = <List<String>>[
      if ((p.mainClinic ?? '').isNotEmpty) ['다니는 병원', p.mainClinic!],
      if ((p.food ?? '').isNotEmpty) ['먹는 사료', p.food!],
      if ((p.meds ?? '').isNotEmpty) ['약 · 영양제', p.meds!],
      if ((p.insurance ?? '').isNotEmpty) ['보험', p.insurance!],
      if ((p.memo ?? '').isNotEmpty) ['알아둘 점', p.memo!],
    ];

    if (rows.isEmpty) {
      return NCard(
        dashed: true,
        onTap: () => openPage(context, const PetInfoScreen()),
        child: Row(children: [
          const Expanded(
            child: Text(
                '다니는 병원, 먹는 사료, 먹는 약, 보험, 성격을 적어 두세요. '
                '병원에 가거나 아이를 맡길 때 그대로 보여줄 수 있어요.',
                style: T.sub),
          ),
          const SizedBox(width: 8),
          Text('적기', style: T.label.copyWith(color: T.teal)),
        ]),
      );
    }

    final phone = p.mainClinicPhone ?? '';
    return NCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        for (final r in rows)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SizedBox(width: 82, child: Text(r[0], style: T.sub)),
              Expanded(child: Text(r[1], style: T.bodyS)),
            ]),
          ),
        if (phone.isNotEmpty)
          NButton('${p.mainClinic ?? '병원'}에 전화',
              secondary: true, onTap: () => LinkService.call(phone)),
      ]),
    );
  }
}
