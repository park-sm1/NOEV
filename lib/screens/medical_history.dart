import 'package:flutter/material.dart';
import '../main.dart';
import '../models.dart';
import '../theme.dart';

/// 진료 내역과 접종 기록.
///
/// 다른 병원에 갔을 때 그대로 보여줄 수 있어야 하므로
/// "어느 병원에서 무엇을 했는지" 를 반드시 남긴다.
/// 접종은 이상반응 관찰까지 함께 기록해, 나중에 증상이 생겼을 때
/// 시기를 되짚을 수 있게 한다.
class MedicalHistoryScreen extends StatefulWidget {
  const MedicalHistoryScreen({super.key});
  @override
  State<MedicalHistoryScreen> createState() => _MedicalHistoryScreenState();
}

class _MedicalHistoryScreenState extends State<MedicalHistoryScreen> {
  int tab = 0;

  String _d(DateTime d) =>
      '${d.year}.${d.month.toString().padLeft(2, '0')}.${d.day.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final p = store.pet!;
        return Scaffold(
          backgroundColor: T.appBg,
          appBar: AppBar(
            backgroundColor: T.appBg,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            scrolledUnderElevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: T.ink, size: 24),
              onPressed: () => Navigator.pop(context),
            ),
            title: const KoText('진료와 접종 기록',
                style: TextStyle(
                    fontFamily: T.body,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: T.ink)),
            titleSpacing: 0,
            actions: [
              TextButton(
                onPressed: () =>
                    tab == 0 ? _medicalSheet() : _vaccineSheet(),
                child: KoText('추가', style: T.label.copyWith(color: T.teal)),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
            children: [
              Row(children: [
                Expanded(child: _tabBtn(0, '진료 내역', p.medical.length)),
                const SizedBox(width: 9),
                Expanded(child: _tabBtn(1, '접종 기록', p.vaccines.length)),
              ]),
              const SizedBox(height: 16),
              if (tab == 0) ..._medicalList(p) else ..._vaccineList(p),
              const SizedBox(height: 16),
              const NCard(
                dashed: true,
                child: KoText(
                    '여기에 남긴 기록은 진료 준비 카드에 함께 담겨요. '
                    '다른 병원에 처음 가더라도 지금까지 어떤 진료를 받았는지 그대로 보여드릴 수 있어요.',
                    style: T.sub),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _tabBtn(int i, String label, int count) {
    final on = tab == i;
    return InkWell(
      onTap: () => setState(() => tab = i),
      borderRadius: BorderRadius.circular(T.radiusBtn),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 11),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: on ? T.teal : Colors.transparent,
          borderRadius: BorderRadius.circular(T.radiusBtn),
          border: Border.all(color: on ? T.teal : T.rule2),
        ),
        child: KoText('$label $count',
            style: TextStyle(
                fontFamily: T.body,
                fontSize: 16,
                fontWeight: on ? FontWeight.w500 : FontWeight.w400,
                color: on ? Colors.white : T.soft)),
      ),
    );
  }

  // ── 진료 내역 ──
  List<Widget> _medicalList(Pet p) {
    if (p.medical.isEmpty) {
      return [
        Padding(
          padding: const EdgeInsets.only(top: 40),
          child: Center(
            child: KoText(
                '아직 진료 기록이 없어요.\n병원에 다녀온 날 한 번 남겨두면\n다음 병원에서 그대로 보여줄 수 있어요.',
                textAlign: TextAlign.center,
                style: T.sub),
          ),
        ),
      ];
    }
    return p.medical
        .map((m) => Padding(
              padding: const EdgeInsets.only(bottom: T.cardGap),
              child: NCard(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: KoText(m.clinic,
                                  style: const TextStyle(
                                      fontFamily: T.body,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                      color: T.ink)),
                            ),
                            KoText(_d(m.at), style: T.label),
                          ]),
                      const SizedBox(height: 6),
                      _line('방문 이유', m.reason),
                      if (m.diagnosis != null) _line('진단', m.diagnosis!),
                      if (m.treatment != null) _line('처치', m.treatment!),
                      if (m.medication != null) _line('처방약', m.medication!),
                      if (m.cost != null) _line('비용', won(m.cost!)),
                      if (m.note != null) _line('메모', m.note!),
                      const SizedBox(height: 4),
                      Align(
                        alignment: Alignment.centerRight,
                        child: InkWell(
                          onTap: () => store.removeMedical(m.id),
                          child: KoText('삭제', style: T.fine),
                        ),
                      ),
                    ]),
              ),
            ))
        .toList();
  }

  Widget _line(String k, String v) => Padding(
        padding: const EdgeInsets.only(top: 5),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(width: 56, child: KoText(k, style: T.label)),
          Expanded(child: KoText(v, style: T.bodyS)),
        ]),
      );

  // ── 접종 기록 ──
  List<Widget> _vaccineList(Pet p) {
    if (p.vaccines.isEmpty) {
      return [
        Padding(
          padding: const EdgeInsets.only(top: 40),
          child: Center(
            child: KoText(
                '아직 접종 기록이 없어요.\n접종한 날 바로 남기면\n이상반응 관찰까지 함께 도와드려요.',
                textAlign: TextAlign.center,
                style: T.sub),
          ),
        ),
      ];
    }
    return p.vaccines
        .map((v) => Padding(
              padding: const EdgeInsets.only(bottom: T.cardGap),
              child: NCard(
                border: v.reaction != null ? T.stamp : null,
                bg: v.reaction != null ? T.stampWash : null,
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: KoText(v.name,
                                  style: const TextStyle(
                                      fontFamily: T.body,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                      color: T.ink)),
                            ),
                            KoText(_d(v.at), style: T.label),
                          ]),
                      const SizedBox(height: 6),
                      _line('병원', v.clinic),
                      if (v.product != null) _line('제품', v.product!),
                      if (v.reaction != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: KoText('이상반응 · ${v.reaction}',
                              style: const TextStyle(
                                  fontFamily: T.body,
                                  fontWeight: FontWeight.w500,
                                  fontSize: 15,
                                  color: T.stampInk)),
                        ),
                      if (v.reaction == null && !v.watchDone)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: KoText('관찰 중', style: T.label.copyWith(color: T.teal)),
                        ),
                    ]),
              ),
            ))
        .toList();
  }

  // ── 입력 시트 ──
  void _medicalSheet() {
    final clinic = TextEditingController();
    final reason = TextEditingController();
    final diag = TextEditingController();
    final treat = TextEditingController();
    final med = TextEditingController();
    final cost = TextEditingController();
    // 다니는 병원을 적어 뒀다면 미리 채운다.
    clinic.text = store.pet?.mainClinic ?? '';
    DateTime when = DateTime.now();

    showModalBottomSheet(
      context: context,
      backgroundColor: T.appBg,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.fromLTRB(
              18, 20, 18, MediaQuery.of(ctx).viewInsets.bottom + 20),
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const KoText('진료 내역 추가', style: T.h2),
              const SizedBox(height: 6),
              KoText('진료실에서 들은 말을 그대로 적어두면 가장 정확해요', style: T.sub),
              const SizedBox(height: 14),
              _field(clinic, '병원 이름', autofocus: true),
              _field(reason, '방문 이유 (예: 피부를 계속 긁어서)'),
              _field(diag, '진단명 (수의사가 알려준 이름)'),
              _field(treat, '받은 처치 (예: 주사, 약욕)'),
              _field(med, '처방약 (이름과 복용법)'),
              Padding(
                padding: const EdgeInsets.only(bottom: 9),
                child: TextField(
                  controller: cost,
                  keyboardType: TextInputType.number,
                  style: T.bodyM,
                  decoration: nInput('낸 금액 (원, 숫자만 · 선택)'),
                ),
              ),
              const SizedBox(height: 4),
              NButton('날짜: ${_d(when)}', secondary: true, onTap: () async {
                final d = await showDatePicker(
                  context: ctx,
                  initialDate: when,
                  firstDate: DateTime(DateTime.now().year - 20),
                  lastDate: DateTime.now(),
                );
                if (d != null) setSheet(() => when = d);
              }),
              const SizedBox(height: 12),
              NButton('저장', onTap: () {
                if (clinic.text.trim().isEmpty || reason.text.trim().isEmpty) {
                  return;
                }
                store.addMedical(MedicalRecord(
                  id: store.uid(),
                  at: when,
                  clinic: clinic.text.trim(),
                  reason: reason.text.trim(),
                  diagnosis:
                      diag.text.trim().isEmpty ? null : diag.text.trim(),
                  treatment:
                      treat.text.trim().isEmpty ? null : treat.text.trim(),
                  medication:
                      med.text.trim().isEmpty ? null : med.text.trim(),
                  // 쉼표나 "원"을 같이 적어도 숫자만 남긴다.
                  cost: int.tryParse(
                      cost.text.replaceAll(RegExp(r'[^0-9]'), '')),
                ));
                Navigator.pop(ctx);
              }),
            ]),
          ),
        ),
      ),
    );
  }

  void _vaccineSheet() {
    final p = store.pet!;
    final clinic = TextEditingController();
    final product = TextEditingController();
    String name = p.species == Species.cat ? '종합백신 (FVRCP)' : '종합백신 (DHPPL)';
    DateTime when = DateTime.now();

    final names = p.species == Species.cat
        ? ['종합백신 (FVRCP)', '광견병', '백혈병 (FeLV)', '기타']
        : ['종합백신 (DHPPL)', '광견병', '켄넬코프', '코로나 장염', '인플루엔자', '기타'];

    showModalBottomSheet(
      context: context,
      backgroundColor: T.appBg,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.fromLTRB(
              18, 20, 18, MediaQuery.of(ctx).viewInsets.bottom + 20),
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const KoText('접종 기록 추가', style: T.h2),
              const SizedBox(height: 6),
              KoText('접종 직후에 남기면 이상반응 관찰을 함께 도와드려요', style: T.sub),
              const SizedBox(height: 14),
              Wrap(
                children: names
                    .map((n) => NPill(n,
                        on: name == n, onTap: () => setSheet(() => name = n)))
                    .toList(),
              ),
              const SizedBox(height: 10),
              _field(clinic, '병원 이름', autofocus: true),
              _field(product, '백신 제품명이나 로트번호 (알면 적어두세요)'),
              NButton('날짜: ${_d(when)}', secondary: true, onTap: () async {
                final d = await showDatePicker(
                  context: ctx,
                  initialDate: when,
                  firstDate: DateTime(DateTime.now().year - 20),
                  lastDate: DateTime.now(),
                );
                if (d != null) setSheet(() => when = d);
              }),
              const SizedBox(height: 10),
              const InfoBox(
                child: KoText(
                    '제품명이나 로트번호를 남겨두면, 나중에 이상반응이 생겼을 때 '
                    '같은 제품을 피할지 수의사와 상의할 수 있어요.',
                    style: TextStyle(
                        fontFamily: T.body,
                        fontWeight: FontWeight.w400,
                        fontSize: 15,
                        height: 1.65,
                        color: T.deep)),
              ),
              const SizedBox(height: 12),
              NButton('저장하고 관찰 시작', onTap: () {
                if (clinic.text.trim().isEmpty) return;
                store.addVaccine(VaccineRecord(
                  id: store.uid(),
                  at: when,
                  name: name,
                  clinic: clinic.text.trim(),
                  product: product.text.trim().isEmpty
                      ? null
                      : product.text.trim(),
                ));
                Navigator.pop(ctx);
              }),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _field(TextEditingController c, String hint,
          {bool autofocus = false}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 9),
        child: TextField(
          controller: c,
          autofocus: autofocus,
          style: T.bodyM,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: T.sub,
            filled: true,
            fillColor: T.appBg,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 13, vertical: 13),
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(T.radiusBtn),
                borderSide: const BorderSide(color: T.rule2)),
            enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(T.radiusBtn),
                borderSide: const BorderSide(color: T.rule2)),
          ),
        ),
      );
}
