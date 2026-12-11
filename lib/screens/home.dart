import 'package:flutter/material.dart';
import '../main.dart';
import '../models.dart';
import '../theme.dart';
import '../logic/cards.dart';
import 'log_entry.dart';
import 'report.dart';
import 'care.dart';
import 'edit_pet.dart';
import 'vaccine_watch.dart';
import 'assistant.dart';
import 'farewell.dart';
import 'guide.dart';
import 'allergy.dart';
import 'fees.dart';
import 'walk.dart';
import '../data/breed_allergy.dart';
import '../data/food.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final p = store.pet;
        if (p == null) return const SizedBox();
        if (p.status == PetStatus.memorial) return _Memorial(pet: p);

        final cards = store.cards();
        final top = cards.isEmpty ? null : cards.first;
        final rest = cards.skip(1).take(3).toList();
        final today = p.logs
            .where((l) =>
                DateTime.now().difference(l.at).inDays == 0)
            .length;

        return ListView(
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 28),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () => _petSheet(context),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('오늘', style: T.label),
                        const SizedBox(height: 2),
                        Text(
                          '${p.name} · ${PetLogic.ageLabel(p)} · ${PetLogic.breedLabel(p)}'
                          '${store.pets.length > 1 ? ' ▾' : ''}',
                          style: const TextStyle(
                              fontFamily: T.body, fontSize: 15.5, color: T.ink),
                        ),
                      ],
                    ),
                  ),
                ),
                // 오늘 남긴 기록 수를 링 안에 보여준다.
                // 0일 때 색이 없어 고장처럼 보이던 문제를 숫자로 해결한다.
                InkWell(
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const LogEntryScreen())),
                  borderRadius: BorderRadius.circular(30),
                  child: ProgressRing(
                      value: (today / 3).clamp(0, 1),
                      size: 52,
                      label: '$today/3'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (top != null) _FocusCard(card: top),
            const SizedBox(height: 14),
            ...rest.map((c) => Padding(
                  padding: const EdgeInsets.only(bottom: T.cardGap),
                  child: NCard(
                    onTap: () => _run(context, c),
                    child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                              child: Text(c.title,
                                  style: const TextStyle(
                                      fontFamily: T.body,
                                      fontSize: 14,
                                      color: T.ink))),
                          Icon(Icons.chevron_right,
                              size: 18,
                              color: c.score >= 800 ? T.stamp : T.faint),
                        ]),
                  ),
                )),
            const Divider(color: T.rule, height: 26),
            NCard(
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const AssistantScreen())),
              child: Row(children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration:
                      const BoxDecoration(color: T.wash, shape: BoxShape.circle),
                  child: const Icon(Icons.chat_bubble_outline,
                      size: 16, color: T.teal),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('무엇이든 물어보세요',
                            style: TextStyle(
                                fontFamily: T.body,
                                fontSize: 14,
                                color: T.ink)),
                        Text('${p.name}에 맞춰 답해드려요', style: T.sub),
                      ]),
                ),
                const Icon(Icons.chevron_right, size: 18, color: T.faint),
              ]),
            ),
            const SizedBox(height: 12),
            // 자주 쓰는 것 네 가지. 나머지는 각 탭에 있다.
            Row(children: [
              _quick(context, Icons.monitor_weight_outlined, '체중 기록',
                  const LogEntryScreen(initial: LogType.weight)),
              _quick(context, Icons.assignment_outlined, '진료 준비',
                  const ReportScreen()),
              _quick(context, Icons.event_available_outlined, '케어 일정',
                  const CareScreen()),
              _quick(context, Icons.receipt_long_outlined, '진료비',
                  const FeesScreen()),
            ]),
            const SizedBox(height: 20),
            _BreedSummary(pet: p),
            if (p.questions.where((q) => q.open).isNotEmpty) ...[
              const SizedBox(height: 14),
              NCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('병원에서 물어볼 것 ${p.questions.where((q) => q.open).length}',
                        style: T.label),
                    const SizedBox(height: 7),
                    ...p.questions
                        .where((q) => q.open)
                        .take(3)
                        .toList()
                        .asMap()
                        .entries
                        .map((e) => Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Text('${e.key + 1}. ${e.value.text}',
                                  style: T.bodyS),
                            )),
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  static Widget _quick(
          BuildContext context, IconData icon, String label, Widget page) =>
      Expanded(
        child: InkWell(
          onTap: () => openPage(context, page),
          borderRadius: BorderRadius.circular(T.radiusCard),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                    color: T.card,
                    shape: BoxShape.circle,
                    border: Border.all(color: T.rule)),
                child: Icon(icon, size: 20, color: T.teal),
              ),
              const SizedBox(height: 6),
              Text(label,
                  style: const TextStyle(
                      fontFamily: T.body, fontSize: 12.5, color: T.soft)),
            ]),
          ),
        ),
      );

  static void _run(BuildContext context, HomeCard c) {
    switch (c.route) {
      case 'addQuestion':
        store.addQuestion(c.payload!);
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('질문에 담았어요'), duration: Duration(seconds: 2)));
        break;
      case 'logWeight':
        Navigator.push(context,
            MaterialPageRoute(builder: (_) => const LogEntryScreen(initial: LogType.weight)));
        break;
      case 'log':
        Navigator.push(
            context, MaterialPageRoute(builder: (_) => const LogEntryScreen()));
        break;
      case 'report':
        Navigator.push(
            context, MaterialPageRoute(builder: (_) => const ReportScreen()));
        break;
      case 'care':
        Navigator.push(
            context, MaterialPageRoute(builder: (_) => const CareScreen()));
        break;
      case 'vaccineWatch':
        final list =
            store.pet!.vaccines.where((v) => v.id == c.payload).toList();
        if (list.isNotEmpty) {
          Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => VaccineWatchScreen(vaccine: list.first)));
        }
        break;
      case 'editPet':
        Navigator.push(
            context, MaterialPageRoute(builder: (_) => const EditPetScreen()));
        break;
      case 'walk':
        openPage(context, const WalkScreen(initialTab: 1));
        break;
    }
  }

  static void _petSheet(BuildContext context) {
    if (store.pets.length < 2) return;
    showModalBottomSheet(
      context: context,
      backgroundColor: T.appBg,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(18),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('아이 전환', style: T.h2),
          const SizedBox(height: 14),
          ...store.pets.map((p) => Padding(
                padding: const EdgeInsets.only(bottom: T.cardGap),
                child: NCard(
                  selected: p.id == store.currentPetId,
                  onTap: () {
                    store.selectPet(p.id);
                    Navigator.pop(ctx);
                  },
                  child: Text(
                      '${p.name} · ${PetLogic.breedLabel(p)}'
                      '${p.status == PetStatus.memorial ? ' · 추모' : ''}',
                      style: const TextStyle(
                          fontFamily: T.body, fontSize: 14.5, color: T.ink)),
                ),
              )),
        ]),
      ),
    );
  }
}

/// 홈에 하나만 존재한다. 두 개 이상이면 우선순위가 사라진다.
class _FocusCard extends StatelessWidget {
  final HomeCard card;
  const _FocusCard({required this.card});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
          color: T.deep, borderRadius: BorderRadius.circular(T.radiusCard)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('지금 챌 것',
            style: T.label.copyWith(color: const Color(0x99DDE8E2))),
        const SizedBox(height: 7),
        Text(card.title,
            style: const TextStyle(
                fontFamily: T.disp, fontSize: 19, color: Color(0xFFFCFDFA))),
        const SizedBox(height: 7),
        Text(card.body,
            style: const TextStyle(
                fontFamily: T.body,
                fontWeight: FontWeight.w300,
                fontSize: 12.5,
                height: 1.6,
                color: Color(0xC7DDE8E2))),
        const SizedBox(height: 14),
        NButton(card.actionLabel,
            color: const Color(0xFFFCFDFA),
            fg: T.deep,
            onTap: () => HomeScreen._run(context, card)),
        if (card.score < 1000)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: TextButton(
              onPressed: () => store.dismiss(card.type),
              child: const Text('오늘은 넘기기',
                  style: TextStyle(
                      fontFamily: T.body, fontSize: 12, color: Color(0x99DDE8E2))),
            ),
          ),
      ]),
    );
  }
}

/// 추모 모드. 기록을 지우지 않고 알림만 멈춘다. 삭제를 먼저 묻지 않는다.
class _Memorial extends StatelessWidget {
  final Pet pet;
  const _Memorial({required this.pet});

  @override
  Widget build(BuildContext context) {
    String f(DateTime? d) => d == null ? '' : '${d.year}.${d.month}';
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 28),
      children: [
        NCard(
          padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 18),
          child: Column(children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: T.faint, width: 2.4)),
              child: const Center(
                child: CircleAvatar(radius: 5, backgroundColor: T.faint),
              ),
            ),
            const SizedBox(height: 16),
            Text('${pet.name}와 함께한 시간', style: T.h2),
            const SizedBox(height: 7),
            Text('${f(pet.birth)} — ${f(pet.memorialAt)}', style: T.sub),
          ]),
        ),
        const SizedBox(height: T.cardGap),
        const NCard(
          child: Text('기록은 지우지 않고 그대로 보관했어요. 알림은 모두 껐습니다.', style: T.bodyS),
        ),
        const SizedBox(height: T.cardGap),
        Builder(builder: (context) {
          // 동물등록 말소신고 기한이 남아 있으면 조용히 알려준다
          final due = pet.memorialAt?.add(const Duration(days: 30));
          final left = due == null
              ? null
              : due.difference(DateTime.now()).inDays;
          return NCard(
            onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const FarewellScreen())),
            child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('작별 안내',
                              style: TextStyle(
                                  fontFamily: T.body,
                                  fontSize: 14,
                                  color: T.ink)),
                          const SizedBox(height: 3),
                          Text(
                              left != null && left >= 0
                                  ? '장례 절차와 말소신고 안내 · 신고 기한 $left일 남음'
                                  : '장례 절차와 이후에 해야 할 일',
                              style: T.sub),
                        ]),
                  ),
                  const Icon(Icons.chevron_right, size: 18, color: T.faint),
                ]),
          );
        }),
        const SizedBox(height: T.cardGap),
        NCard(
          dashed: true,
          onTap: () => store.setMemorial(false),
          child: Text('다시 활성 상태로 되돌리기', style: T.sub),
        ),
        const SizedBox(height: 16),
        const Text('삭제는 따로 요청하실 때만 진행해요. 먼저 묻지 않습니다.', style: T.fine),
      ],
    );
  }
}

/// 홈의 품종 요약.
/// 품종을 고르면 그 품종에 맞는 내용을 바로 볼 수 있어야 한다는 요청에 따라,
/// 관리 포인트 · 잘 겪는 문제 · 이 시기에 챙길 것을 한눈에 보여준다.
class _BreedSummary extends StatelessWidget {
  final Pet pet;
  const _BreedSummary({required this.pet});

  @override
  Widget build(BuildContext context) {
    final p = pet;
    final breed = PetLogic.breedOf(p.species, p.breedName);
    final bp = breedAllergyOf(p.species, p.breedName);
    final risks = PetLogic.risksOf(p);
    final age = PetLogic.ageYears(p);
    final stage = FoodData.stageOf(p.species, age, breed?.group);
    final info = FoodData.infoOf(p.species, stage);

    if (breed == null && p.breedFreeText == null) {
      return NCard(
        dashed: true,
        onTap: () => Navigator.push(
            context, MaterialPageRoute(builder: (_) => const EditPetScreen())),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Expanded(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('품종을 알려주시면',
                      style: TextStyle(
                          fontFamily: T.body, fontSize: 15, color: T.ink)),
                  const SizedBox(height: 4),
                  Text('그 품종이 잘 겪는 문제와 관리 방법을 여기서 바로 보여드려요',
                      style: T.sub),
                ]),
          ),
          const Icon(Icons.chevron_right, size: 18, color: T.faint),
        ]),
      );
    }

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text('${PetLogic.breedLabel(p)} 한눈에 보기', style: T.label),
        InkWell(
          onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => const SubPage(
                      title: '품종 가이드', child: GuideScreen()))),
          child: Text('전체 보기', style: T.label.copyWith(color: T.teal)),
        ),
      ]),
      const SizedBox(height: 8),

      // 이 시기에 챙길 것
      NCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Icon(Icons.schedule, size: 15, color: T.teal),
            const SizedBox(width: 7),
            Text('${info.label} · 지금 챙길 것',
                style: const TextStyle(
                    fontFamily: T.body,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: T.ink)),
          ]),
          const SizedBox(height: 7),
          ...info.needs.take(2).map((n) => Padding(
                padding: const EdgeInsets.only(bottom: 3),
                child: Text('· $n', style: T.bodyS),
              )),
        ]),
      ),

      // 잘 겪는 문제
      if (risks.isNotEmpty) ...[
        const SizedBox(height: T.cardGap),
        NCard(
          onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => const SubPage(
                      title: '품종 가이드', child: GuideScreen()))),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Icon(Icons.favorite_outline, size: 15, color: T.stamp),
              const SizedBox(width: 7),
              const Text('이 품종이 잘 겪는 것',
                  style: TextStyle(
                      fontFamily: T.body,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: T.ink)),
              const Spacer(),
              const Icon(Icons.chevron_right, size: 16, color: T.faint),
            ]),
            const SizedBox(height: 8),
            Wrap(children: risks.take(3).map((r) => NTag(r.name)).toList()),
            const SizedBox(height: 5),
            Text(risks.first.why, style: T.sub),
          ]),
        ),
      ],

      // 피부·알레르기
      if (bp != null && bp.documented) ...[
        const SizedBox(height: T.cardGap),
        NCard(
          onTap: () => Navigator.push(
              context, MaterialPageRoute(builder: (_) => const AllergyScreen())),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Icon(Icons.healing_outlined, size: 15, color: T.teal),
              const SizedBox(width: 7),
              const Text('피부와 알레르기',
                  style: TextStyle(
                      fontFamily: T.body,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: T.ink)),
              const Spacer(),
              const Icon(Icons.chevron_right, size: 16, color: T.faint),
            ]),
            const SizedBox(height: 8),
            Wrap(children: bp.conditions.take(3).map((c) => NTag(c)).toList()),
            const SizedBox(height: 5),
            Text(bp.watch, style: T.sub),
          ]),
        ),
      ],

      // 관리 포인트
      if (bp != null && bp.documented) ...[
        const SizedBox(height: T.cardGap),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          decoration: const BoxDecoration(
            color: T.wash,
            border: Border(left: BorderSide(color: T.teal, width: 2)),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('관리 포인트', style: T.label.copyWith(color: T.teal)),
            const SizedBox(height: 4),
            Text(bp.care,
                style: const TextStyle(
                    fontFamily: T.body,
                    fontWeight: FontWeight.w400,
                    fontSize: 13.5,
                    height: 1.7,
                    color: T.deep)),
          ]),
        ),
      ],
    ]);
  }
}
