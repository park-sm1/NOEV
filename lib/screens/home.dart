import 'package:flutter/material.dart';
import '../main.dart';
import '../models.dart';
import '../theme.dart';
import '../logic/cards.dart';
import '../widgets/logo.dart';
import '../widgets/pet_head.dart';
import 'log_entry.dart';
import 'care.dart';
import 'edit_pet.dart';
import 'vaccine_watch.dart';
import 'farewell.dart';
import 'guide.dart';
import 'shell.dart';

/// 오늘. 지금 챙길 것 하나와, 한 줄 기록으로 들어가는 버튼만 둔다.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const _types = [
    (LogType.weight, '체중', Icons.monitor_weight_outlined),
    (LogType.food, '밥', Icons.restaurant_outlined),
    (LogType.litter, '화장실', Icons.water_drop_outlined),
    (LogType.symptom, '증상', Icons.healing_outlined),
    (LogType.med, '약', Icons.medication_outlined),
    (LogType.note, '메모', Icons.edit_outlined),
  ];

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
        // 기본 카드(기록 남기기)는 아래 버튼과 겹치므로 목록에서는 뺀다.
        final rest =
            cards.skip(1).where((c) => c.type != 'base').take(2).toList();
        final now = DateTime.now();
        final done = {
          for (final l in p.logs)
            if (l.at.year == now.year &&
                l.at.month == now.month &&
                l.at.day == now.day)
              l.type
        };
        final due = p.tasks.where((t) => !t.done && t.due != null).toList()
          ..sort((a, b) => a.due!.compareTo(b.due!));

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            const PetHead('오늘'),
            if (top != null)
              _FocusCard(card: top, dog: p.species == Species.dog),

            SectionLabel(done.isEmpty ? '오늘 한 줄' : '오늘 ${done.length}가지 남겼어요'),
            GridView.count(
              crossAxisCount: 3,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1.22 / store.textScale,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                for (final t in _types)
                  _LogButton(
                      label: t.$2,
                      icon: t.$3,
                      done: done.contains(t.$1),
                      onTap: () =>
                          openPage(context, LogEntryScreen(initial: t.$1))),
              ],
            ),

            if (rest.isNotEmpty) ...[
              const SectionLabel('이어서 볼 것'),
              for (final c in rest) _line(c.route == 'editPet' ? c.actionLabel : c.title, null, () => run(context, c)),
            ],

            SectionLabel('다가오는 일정',
                action: '모두 보기',
                onAction: () => openPage(context, const CareScreen())),
            if (due.isEmpty)
              _line('접종이나 검진 날짜를 적어 두세요', null,
                  () => openPage(context, const CareScreen()))
            else
              for (final t in due.take(3))
                _line(t.name, _dday(t.due!),
                    () => openPage(context, const CareScreen())),
          ],
        );
      },
    );
  }

  static String _dday(DateTime d) {
    final now = DateTime.now();
    final n = DateTime(d.year, d.month, d.day)
        .difference(DateTime(now.year, now.month, now.day))
        .inDays;
    if (n == 0) return '오늘';
    return n > 0 ? '$n일 뒤' : '${-n}일 지남';
  }

  Widget _line(String title, String? right, VoidCallback tap) => InkWell(
        onTap: tap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 56),
          decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: T.rule))),
          child: Row(children: [
            Expanded(
              child: KoText(title,
                  style: const TextStyle(
                      fontFamily: T.body,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: T.ink)),
            ),
            if (right != null)
              KoText(right,
                  style: T.label.copyWith(
                      color: right.contains('지남') ? T.stamp : T.soft))
            else
              const Icon(Icons.chevron_right, size: 22, color: T.faint),
          ]),
        ),
      );

  static void run(BuildContext context, HomeCard c) {
    switch (c.route) {
      case 'addQuestion':
        store.addQuestion(c.payload!);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: const KoText('진료 준비에 담았어요'),
            action: SnackBarAction(
                label: '보기',
                textColor: T.yellow,
                onPressed: () => shellTab.value = 2)));
      case 'logWeight':
        openPage(context, const LogEntryScreen(initial: LogType.weight));
      case 'log':
        openPage(context, const LogEntryScreen());
      case 'report':
        shellTab.value = 2;
      case 'care':
        openPage(context, const CareScreen());
      case 'guide':
        openPage(
            context, const SubPage(title: '품종 가이드', child: GuideScreen()));
      case 'vaccineWatch':
        for (final v in store.pet!.vaccines) {
          if (v.id == c.payload) {
            openPage(context, VaccineWatchScreen(vaccine: v));
            break;
          }
        }
      case 'editPet':
        openPage(context, const EditPetScreen());
    }
  }
}

class _LogButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool done;
  final VoidCallback onTap;
  const _LogButton(
      {required this.label,
      required this.icon,
      required this.done,
      required this.onTap});

  @override
  Widget build(BuildContext context) => Material(
        color: done ? T.wash : T.card,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(done ? Icons.check : icon, size: 26, color: T.ink),
            const SizedBox(height: 7),
            KoText(label,
                style: const TextStyle(
                    fontFamily: T.body,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: T.ink)),
          ]),
        ),
      );
}

/// 홈에 하나만 존재한다. 두 개 이상이면 우선순위가 사라진다.
class _FocusCard extends StatelessWidget {
  final HomeCard card;
  final bool dog;
  const _FocusCard({required this.card, required this.dog});

  @override
  Widget build(BuildContext context) => Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            // 카드 위에 앉아 있는 아이. 급한 일이 없으면 잔다.
            Padding(
              padding: const EdgeInsets.only(right: 30),
              child: Transform.translate(
                offset: const Offset(0, 1),
                child: PetPose(
                    card.score >= 600 || dog ? Pose.sit : Pose.sleep,
                    dog: dog,
                    height: card.score >= 600 || dog ? 52 : 34),
              ),
            ),
            _card(context),
          ]);

  Widget _card(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(22, 24, 22, 18),
        decoration: BoxDecoration(
            color: T.ink, borderRadius: BorderRadius.circular(26)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          KoText(card.title,
              style: const TextStyle(
                  fontFamily: T.disp,
                  fontSize: 23,
                  height: 1.32,
                  letterSpacing: -0.7,
                  color: T.onInk)),
          const SizedBox(height: 10),
          KoText(card.body, style: T.bodyS.copyWith(color: T.onInkSoft)),
          const SizedBox(height: 20),
          NButton(card.actionLabel,
              color: T.yellow,
              fg: T.ink,
              onTap: () => HomeScreen.run(context, card)),
          // 건강 신호(1000점 이상)와 기본 카드는 넘길 수 없다.
          if (card.score < 1000 && card.type != 'base')
            Center(
              child: TextButton(
                onPressed: () => store.dismiss(card.type),
                style: TextButton.styleFrom(
                    minimumSize: const Size(120, 44),
                    foregroundColor: T.onInkSoft),
                child: const KoText('그만 보기',
                    style: TextStyle(
                        fontFamily: T.body,
                        fontSize: 15,
                        fontWeight: FontWeight.w500)),
              ),
            )
          else
            const SizedBox(height: 6),
        ]),
      );
}

/// 추모 모드. 기록을 지우지 않고 알림만 멈춘다. 삭제를 먼저 묻지 않는다.
class _Memorial extends StatelessWidget {
  final Pet pet;
  const _Memorial({required this.pet});

  @override
  Widget build(BuildContext context) {
    String f(DateTime? d) => d == null ? '' : '${d.year}.${d.month}';
    // 동물등록 말소신고 기한이 남아 있으면 조용히 알려준다
    final due = pet.memorialAt?.add(const Duration(days: 30));
    final left = due?.difference(DateTime.now()).inDays;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      children: [
        if (store.pets.length > 1) const PetHead('오늘'),
        NCard(
          padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
          child: Column(children: [
            PetMark(
                height: 60,
                dog: pet.species == Species.dog,
                color: T.faint,
                eye: T.card),
            const SizedBox(height: 22),
            KoText('${pet.name}와 함께한 시간', style: T.h2),
            const SizedBox(height: 6),
            KoText(
                [f(pet.birth), f(pet.memorialAt)]
                    .where((s) => s.isNotEmpty)
                    .join(' ~ '),
                style: T.sub),
          ]),
        ),
        const SizedBox(height: 18),
        const KoText('기록은 지우지 않고 그대로 보관했어요. 알림은 모두 껐습니다.', style: T.bodyS),
        const SizedBox(height: 18),
        MenuTile(
            icon: Icons.spa_outlined,
            title: '작별 안내',
            sub: left != null && left >= 0
                ? '장례 절차와 말소신고. 신고 기한 $left일 남음'
                : '장례 절차와 이후에 해야 할 일',
            onTap: () => openPage(context, const FarewellScreen())),
        NButton('다시 활성 상태로 되돌리기',
            secondary: true, onTap: () => store.setMemorial(false)),
        const SizedBox(height: 16),
        const KoText('삭제는 따로 요청하실 때만 진행해요. 먼저 묻지 않습니다.', style: T.fine),
      ],
    );
  }
}
