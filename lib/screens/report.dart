import 'package:flutter/material.dart';
import '../main.dart';
import '../models.dart';
import '../theme.dart';
import '../logic/cards.dart';
import '../services/link_service.dart';
import '../widgets/pet_head.dart';
import 'medical_history.dart';

/// 진료 준비에 들어가는 내용. 화면, 크게 보기, 공유가 모두 이것을 쓴다.
/// 셋이 따로 만들면 병원에 보여준 것과 보낸 것이 달라질 수 있다.
class _Row {
  final String title;
  final List<String> lines;
  final bool warn;
  const _Row(this.title, this.lines, {this.warn = false});
}

List<_Row> _rows(Pet p) {
  String d(DateTime x) => '${x.month}월 ${x.day}일';
  final now = DateTime.now();
  final wc = PetLogic.weightChange(p);
  final lw = PetLogic.lastWeight(p);
  final sym = PetLogic.logsOf(p, LogType.symptom)
      .where((l) => now.difference(l.at).inDays <= 21)
      .take(6)
      .toList();
  final meds = PetLogic.logsOf(p, LogType.med)
      .where((l) => now.difference(l.at).inDays <= 30)
      .take(3)
      .map((m) => m.text ?? '')
      .toList();
  final lp = PetLogic.linkedPattern(p);
  return [
    _Row(
        '체중',
        [
          lw == null
              ? '기록 없음'
              : wc == null
                  ? '${lw.num!.toStringAsFixed(1)}kg (${d(lw.at)})'
                  : '${wc.from.toStringAsFixed(1)} → ${wc.to.toStringAsFixed(1)}kg, '
                      '${wc.days}일 동안 ${wc.pct.abs().toStringAsFixed(1)}% '
                      '${wc.pct < 0 ? '감소' : '증가'}'
        ],
        warn: (wc?.pct ?? 0) <= -5),
    _Row('최근 증상', [
      if (sym.isEmpty) '기록 없음',
      for (final l in sym) '${d(l.at)}  ${l.text}',
      if (lp != null) '${lp.vaccineName} ${lp.since} 이어짐',
    ]),
    _Row('접종', [
      if (p.vaccines.isEmpty)
        p.vaxHistory == VaxHistory.unknown ? '이력을 모름. 재접종 여부는 수의사 판단 필요' : '기록 없음',
      for (final v in p.vaccines.take(4))
        '${v.at.year}.${v.at.month}.${v.at.day}  ${v.name.split(' (').first}, ${v.clinic}'
            '${v.product != null ? ' (${v.product})' : ''}'
            '${v.reaction != null ? '\n이상반응: ${v.reaction}' : ''}',
    ], warn: p.vaccines.any((v) => v.reaction != null)),
    _Row('알레르기', [
      if (store.activeAllergies.isEmpty) '적어 둔 것 없음',
      for (final a in store.activeAllergies)
        '${a.trigger}, ${a.status == AllergyStatus.confirmed ? '수의사 확인' : '보호자 의심'}'
            '${a.symptom != null ? ' (${a.symptom})' : ''}',
    ], warn: store.activeAllergies.any((a) => a.status == AllergyStatus.confirmed)),
    _Row('먹는 약', [
      if (meds.isEmpty && (p.meds ?? '').isEmpty) '적어 둔 것 없음',
      if ((p.meds ?? '').isNotEmpty) p.meds!,
      ...meds,
    ]),
    if ((p.food ?? '').isNotEmpty) _Row('먹는 사료', [p.food!]),
    if (p.medical.isNotEmpty)
      _Row('지난 진료', [
        for (final m in p.medical.take(4))
          '${m.at.year}.${m.at.month}.${m.at.day}  ${m.clinic}, ${m.reason}'
              '${m.diagnosis != null ? '\n진단: ${m.diagnosis}' : ''}'
              '${m.medication != null ? '\n처방: ${m.medication}' : ''}',
      ]),
  ];
}

String _who(Pet p) =>
    '${PetLogic.breedLabel(p)}, ${PetLogic.ageLabel(p)}';

/// 진료 준비 탭
class ReportScreen extends StatelessWidget {
  const ReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final p = store.pet!;
        final qs = p.questions.where((q) => q.open).toList().reversed.toList();
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            const PetHead('진료 준비'),
            NButton('진료실에서 크게 보기',
                color: T.yellow,
                fg: T.ink,
                onTap: () => openPage(context, const BigView())),

            SectionLabel('물어볼 것${qs.isEmpty ? '' : ' ${qs.length}'}',
                action: '추가', onAction: () => _addSheet(context)),
            NCard(
              bg: T.yellowWash,
              child: qs.isEmpty
                  ? const KoText('아직 없어요. 떠오를 때 하나씩 담아 두면 진료실에서 잊지 않아요.',
                      style: T.bodyS)
                  : Column(children: [
                      for (final q in qs)
                        Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 9),
                                  child: KoText(q.text,
                                      style: T.bodyM.copyWith(
                                          fontWeight: FontWeight.w500,
                                          height: 1.5)),
                                ),
                              ),
                              IconButton(
                                tooltip: '질문 지우기',
                                onPressed: () => store.removeQuestion(q.id),
                                icon: const Icon(Icons.close,
                                    size: 20, color: T.soft),
                              ),
                            ]),
                    ]),
            ),

            const SectionLabel('보여줄 내용'),
            Container(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
              decoration: BoxDecoration(
                  border: Border.all(color: T.ink, width: 2),
                  borderRadius: BorderRadius.circular(24)),
              child: Column(children: [
                for (final (i, r) in _rows(p).indexed) ...[
                  if (i > 0) const Divider(color: T.rule, height: 1),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                              width: 88, child: KoText(r.title, style: T.sub)),
                          Expanded(
                            child: KoText(r.lines.join('\n'),
                                style: T.bodyM.copyWith(
                                    fontWeight: FontWeight.w500,
                                    color: r.warn ? T.stamp : T.ink)),
                          ),
                        ]),
                  ),
                ],
              ]),
            ),
            const SizedBox(height: 16),
            NButton('글로 보내기',
                secondary: true,
                onTap: () => LinkService.shareText(_asText(p, qs),
                    subject: '${p.name} 진료 준비')),
            const SizedBox(height: 10),
            NButton('다녀온 진료 적기',
                secondary: true,
                onTap: () => openPage(context, const MedicalHistoryScreen())),
            const SizedBox(height: 14),
            const KoText('기록한 내용을 모은 것이며 진단이 아니에요.', style: T.fine),
          ],
        );
      },
    );
  }

  static String _asText(Pet p, List<Question> qs) {
    final b = StringBuffer()..writeln('${p.name} (${_who(p)})');
    for (final r in _rows(p)) {
      b
        ..writeln()
        ..writeln('[${r.title}]')
        ..writeln(r.lines.join('\n'));
    }
    if (qs.isNotEmpty) {
      b
        ..writeln()
        ..writeln('[물어볼 것]');
      for (final (i, q) in qs.indexed) {
        b.writeln('${i + 1}. ${q.text}');
      }
    }
    return b.toString();
  }

  void _addSheet(BuildContext context) {
    final c = TextEditingController();
    showModalBottomSheet(
      context: context,
      backgroundColor: T.appBg,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
            20, 24, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
        child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const KoText('무엇을 물어볼까요?', style: T.h2),
              const SizedBox(height: 16),
              TextField(
                  controller: c,
                  autofocus: true,
                  maxLines: null,
                  style: T.bodyM,
                  decoration: nInput('예: 사료를 바꿔도 될까요?')),
              const SizedBox(height: 14),
              NButton('질문에 담기', onTap: () {
                if (c.text.trim().isEmpty) return;
                store.addQuestion(c.text.trim());
                Navigator.pop(ctx);
              }),
            ]),
      ),
    );
  }
}

/// 진료실에서 건네는 화면. 팔 길이에서도 읽히도록 글자를 키우고 버튼을 없앤다.
class BigView extends StatelessWidget {
  const BigView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = store.pet!;
    final qs = p.questions.where((q) => q.open).toList().reversed.toList();
    return Scaffold(
      backgroundColor: T.appBg,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 40),
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => Navigator.pop(context),
                style: TextButton.styleFrom(
                    foregroundColor: T.ink, minimumSize: const Size(64, 48)),
                child: const KoText('닫기',
                    style: TextStyle(
                        fontFamily: T.body,
                        fontSize: 17,
                        fontWeight: FontWeight.w700)),
              ),
            ),
            KoText(p.name,
                style: const TextStyle(
                    fontFamily: T.disp,
                    fontSize: 44,
                    height: 1.2,
                    letterSpacing: -1.4,
                    color: T.ink)),
            KoText(_who(p), style: T.bodyM.copyWith(fontSize: 20)),
            const SizedBox(height: 12),
            for (final r in _rows(p)) ...[
              const SizedBox(height: 22),
              KoText(r.title, style: T.label.copyWith(fontSize: 17)),
              const SizedBox(height: 4),
              KoText(r.lines.join('\n'),
                  style: TextStyle(
                      fontFamily: T.body,
                      fontSize: 22,
                      height: 1.5,
                      fontWeight: FontWeight.w700,
                      color: r.warn ? T.stamp : T.ink)),
            ],
            if (qs.isNotEmpty) ...[
              const SizedBox(height: 30),
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                    color: T.yellow, borderRadius: BorderRadius.circular(24)),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      KoText('물어볼 것',
                          style: T.label.copyWith(fontSize: 17, color: T.ink)),
                      for (final q in qs)
                        Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: KoText(q.text,
                              style: const TextStyle(
                                  fontFamily: T.body,
                                  fontSize: 22,
                                  height: 1.45,
                                  fontWeight: FontWeight.w700,
                                  color: T.ink)),
                        ),
                    ]),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
