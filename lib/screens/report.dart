import 'package:flutter/material.dart';
import '../main.dart';
import '../models.dart';
import '../theme.dart';
import '../logic/cards.dart';
import '../services/link_service.dart';

/// 진료 준비 카드. 진료실에서 그대로 보여주는 화면이라 글자를 키운다.
class ReportScreen extends StatelessWidget {
  const ReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final p = store.pet!;
        final wc = PetLogic.weightChange(p);
        final lw = PetLogic.lastWeight(p);
        final sym = PetLogic.logsOf(p, LogType.symptom)
            .where((l) => DateTime.now().difference(l.at).inDays <= 21)
            .take(5)
            .toList();
        final meds = PetLogic.logsOf(p, LogType.med)
            .where((l) => DateTime.now().difference(l.at).inDays <= 30)
            .take(3)
            .toList();
        final qs = p.questions.where((q) => q.open).toList();

        return Scaffold(
          backgroundColor: T.appBg,
          appBar: AppBar(
            backgroundColor: T.appBg,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            scrolledUnderElevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: T.soft, size: 20),
              onPressed: () => Navigator.pop(context),
            ),
            title: const Text('진료 준비 카드',
                style: TextStyle(
                    fontFamily: T.body,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w500,
                    color: T.ink)),
            titleSpacing: 0,
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(18, 4, 18, 28),
            children: [
              NCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                          '${p.name} · ${PetLogic.breedLabel(p)} · ${PetLogic.ageLabel(p)}',
                          style: T.label),
                      const Divider(color: T.rule, height: 22),
                      _sec('체중'),
                      Text(
                        lw == null
                            ? '기록 없음'
                            : wc == null
                                ? '${lw.num!.toStringAsFixed(1)}kg'
                                : '${wc.from.toStringAsFixed(1)} → ${wc.to.toStringAsFixed(1)}kg '
                                    '(${wc.pct > 0 ? '+' : ''}${wc.pct.toStringAsFixed(1)}%, ${wc.days}일)',
                        style: TextStyle(
                            fontFamily: T.body,
                            fontSize: 15,
                            color: (wc?.pct ?? 0) < 0 ? T.stamp : T.ink),
                      ),
                      const Divider(color: T.rule, height: 22),
                      _sec('최근 3주 증상'),
                      if (sym.isEmpty)
                        Text('기록 없음', style: T.bodyS)
                      else
                        ...sym.map((l) => Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Text('${l.at.month}.${l.at.day}  ${l.text}',
                                  style: T.bodyS),
                            )),
                      const Divider(color: T.rule, height: 22),
                      _sec('복용 중인 약'),
                      Text(
                          meds.isEmpty
                              ? '없음'
                              : meds.map((m) => m.text).join(', '),
                          style: T.bodyS),
                      const Divider(color: T.rule, height: 22),
                      _sec('알레르기'),
                      if (store.activeAllergies.isEmpty)
                        Text('등록된 알레르기 없음', style: T.bodyS)
                      else
                        ...store.activeAllergies.map((a) => Padding(
                              padding: const EdgeInsets.only(bottom: 3),
                              child: Text(
                                  '${a.trigger} (${a.kind}) · '
                                  '${a.status == AllergyStatus.confirmed ? '수의사 확인' : '의심'}'
                                  '${a.symptom != null ? ' · ${a.symptom}' : ''}',
                                  style: T.bodyS.copyWith(
                                      color: a.status == AllergyStatus.confirmed
                                          ? T.stamp
                                          : T.soft)),
                            )),
                      const Divider(color: T.rule, height: 22),
                      _sec('접종 이력'),
                      if (p.vaccines.isEmpty)
                        Text(
                          p.vaxHistory == VaxHistory.unknown
                              ? '이력 미상 — 재접종 여부는 수의사 판단이 필요합니다'
                              : '기록 없음',
                          style: T.bodyS.copyWith(
                              color: p.vaxHistory == VaxHistory.unknown
                                  ? T.stamp
                                  : T.soft),
                        )
                      else
                        ...p.vaccines.take(4).map((v) => Padding(
                              padding: const EdgeInsets.only(bottom: 3),
                              child: Text(
                                  '${v.at.year}.${v.at.month}.${v.at.day}  '
                                  '${v.name} · ${v.clinic}'
                                  '${v.reaction != null ? '  [이상반응: ${v.reaction}]' : ''}',
                                  style: T.bodyS.copyWith(
                                      color: v.reaction != null
                                          ? T.stamp
                                          : T.soft)),
                            )),
                      const Divider(color: T.rule, height: 22),
                      _sec('진료 내역'),
                      if (p.medical.isEmpty)
                        Text('기록 없음', style: T.bodyS)
                      else
                        ...p.medical.take(4).map((m) => Padding(
                              padding: const EdgeInsets.only(bottom: 5),
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                        '${m.at.year}.${m.at.month}.${m.at.day}  '
                                        '${m.clinic} · ${m.reason}',
                                        style: T.bodyS),
                                    if (m.diagnosis != null ||
                                        m.medication != null)
                                      Text(
                                          '   ${m.diagnosis ?? ''}'
                                          '${m.diagnosis != null && m.medication != null ? ' · ' : ''}'
                                          '${m.medication != null ? '처방 ${m.medication}' : ''}',
                                          style: T.sub),
                                  ]),
                            )),
                    ]),
              ),
              const SizedBox(height: T.cardGap),
              NCard(
                bg: T.wash,
                border: T.teal,
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('물어볼 것 ${qs.length}',
                                style: T.label.copyWith(color: T.teal)),
                            InkWell(
                              onTap: () => _addSheet(context),
                              child: Text('＋ 추가',
                                  style: T.label.copyWith(color: T.teal)),
                            ),
                          ]),
                      const SizedBox(height: 7),
                      if (qs.isEmpty)
                        Text('아직 없어요. 기록하면서 담아둘 수 있어요.', style: T.sub)
                      else
                        ...qs.asMap().entries.map((e) => Padding(
                              padding: const EdgeInsets.only(bottom: 5),
                              child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Text('${e.key + 1}. ${e.value.text}',
                                          style: const TextStyle(
                                              fontFamily: T.body,
                                              fontWeight: FontWeight.w300,
                                              fontSize: 13,
                                              height: 1.7,
                                              color: T.deep)),
                                    ),
                                    InkWell(
                                      onTap: () =>
                                          store.removeQuestion(e.value.id),
                                      child: const Icon(Icons.close,
                                          size: 14, color: T.faint),
                                    ),
                                  ]),
                            )),
                    ]),
              ),
              const SizedBox(height: 14),
              Row(children: [
                Expanded(
                  child: NButton('저장', onTap: () {
                    store.saveReport();
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                        content: Text('저장했어요. 진료실에서 이 화면을 보여주세요')));
                  }),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: NButton('공유', secondary: true, onTap: () {
                    final b = StringBuffer()
                      ..writeln('${p.name} · ${PetLogic.breedLabel(p)} · '
                          '${PetLogic.ageLabel(p)}')
                      ..writeln();
                    if (lw != null) {
                      b.writeln(wc == null
                          ? '체중 ${lw.num!.toStringAsFixed(1)}kg'
                          : '체중 ${wc.from.toStringAsFixed(1)} → '
                              '${wc.to.toStringAsFixed(1)}kg '
                              '(${wc.pct.toStringAsFixed(1)}%, ${wc.days}일)');
                    }
                    if (sym.isNotEmpty) {
                      b.writeln();
                      b.writeln('최근 증상');
                      for (final l in sym) {
                        b.writeln('  ${l.at.month}.${l.at.day} ${l.text}');
                      }
                    }
                    if (store.activeAllergies.isNotEmpty) {
                      b.writeln();
                      b.writeln('알레르기');
                      for (final a in store.activeAllergies) {
                        b.writeln('  ${a.trigger} (${a.kind}) '
                            '${a.status == AllergyStatus.confirmed ? '수의사 확인' : '의심'}');
                      }
                    }
                    if (p.vaccines.isNotEmpty) {
                      b.writeln();
                      b.writeln('접종 이력');
                      for (final v in p.vaccines.take(6)) {
                        b.writeln('  ${v.at.year}.${v.at.month}.${v.at.day} '
                            '${v.name} ${v.clinic}'
                            '${v.reaction != null ? ' [이상반응: ${v.reaction}]' : ''}');
                      }
                    }
                    if (p.medical.isNotEmpty) {
                      b.writeln();
                      b.writeln('진료 내역');
                      for (final m in p.medical.take(6)) {
                        b.writeln('  ${m.at.year}.${m.at.month}.${m.at.day} '
                            '${m.clinic} ${m.reason}'
                            '${m.diagnosis != null ? ' 진단:${m.diagnosis}' : ''}'
                            '${m.medication != null ? ' 처방:${m.medication}' : ''}');
                      }
                    }
                    if (qs.isNotEmpty) {
                      b.writeln();
                      b.writeln('물어볼 것');
                      for (var i = 0; i < qs.length; i++) {
                        b.writeln('  ${i + 1}. ${qs[i].text}');
                      }
                    }
                    LinkService.shareText(b.toString(),
                        subject: '${p.name} 진료 준비');
                  }),
                ),
              ]),
              const SizedBox(height: 12),
              const Text(
                  '저장하면 이 시점의 내용이 그대로 굳어요. 나중에 기록을 고쳐도 병원에 보여드린 내용은 바뀌지 않아요.',
                  style: T.fine),
            ],
          ),
        );
      },
    );
  }

  Widget _sec(String s) => Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Text(s, style: T.label),
      );

  void _addSheet(BuildContext context) {
    final c = TextEditingController();
    showModalBottomSheet(
      context: context,
      backgroundColor: T.appBg,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
            18, 20, 18, MediaQuery.of(ctx).viewInsets.bottom + 20),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('물어볼 것 추가', style: T.h2),
          const SizedBox(height: 14),
          TextField(
            controller: c,
            autofocus: true,
            style: T.bodyM,
            decoration: InputDecoration(
              hintText: '예: 사료를 바꿔도 될까요?',
              hintStyle: T.sub,
              filled: true,
              fillColor: T.card,
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(T.radiusBtn),
                  borderSide: const BorderSide(color: T.rule2)),
            ),
          ),
          const SizedBox(height: 12),
          NButton('담기', onTap: () {
            if (c.text.trim().isEmpty) return;
            store.addQuestion(c.text.trim());
            Navigator.pop(ctx);
          }),
        ]),
      ),
    );
  }
}
