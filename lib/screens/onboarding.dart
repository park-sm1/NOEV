import 'package:flutter/material.dart';
import '../main.dart';
import '../models.dart';
import '../theme.dart';
import '../data/breeds.dart';
import '../logic/cards.dart';
import '../widgets/breed_picker.dart';
import '../widgets/logo.dart';

/// 온보딩 4단계.
/// 필수는 종 하나뿐이고 품종과 나이는 건너뛸 수 있다.
/// "모름"은 회색 작은 글씨가 아니라 다른 선택지와 같은 크기로 둔다.
/// 모르는 게 부끄러운 일이 되면 사용자는 거짓으로 답하고 데이터가 오염된다.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int step = 0;
  Species? species;
  String name = '';
  String? breedName;
  BreedConfidence conf = BreedConfidence.unknown;
  String? freeText;
  BirthPrecision prec = BirthPrecision.unknown;
  DateTime? birth;
  int estAge = 1;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: T.appBg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 18, 32),
          child: switch (step) {
            0 => _intro(),
            1 => _speciesStep(),
            2 => _nameStep(),
            3 => _breedStep(),
            _ => _ageStep(),
          },
        ),
      ),
    );
  }

  Widget _back(int to) => Align(
        alignment: Alignment.centerLeft,
        child: IconButton(
          padding: EdgeInsets.zero,
          alignment: Alignment.centerLeft,
          icon: const Icon(Icons.arrow_back, color: T.ink, size: 24),
          onPressed: () => setState(() => step = to),
        ),
      );

  Widget _stepLabel(String s) => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: KoText(s, style: T.label),
      );

  // ---------- 0. 시작 ----------
  Widget _intro() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 28),
          const NoevWordmark(height: 34),
          const SizedBox(height: 44),
          const KoText('“언제부터\n그랬어요?”',
              style: TextStyle(
                  fontFamily: T.disp,
                  fontSize: 42,
                  height: 1.2,
                  letterSpacing: -1.6,
                  color: T.ink)),
          const SizedBox(height: 16),
          const KoText('병원에서 꼭 듣는 질문에, 기억 대신 기록으로 답하세요. 매일 한 줄이면 병원에 보여줄 한 장이 됩니다.',
              style: T.bodyM),
          const SizedBox(height: 40),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(24, 30, 24, 0),
            decoration: BoxDecoration(
                color: T.wash,
                borderRadius: BorderRadius.circular(T.radiusCard)),
            child: Column(children: [
              const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    PetMark(height: 84),
                    SizedBox(width: 22),
                    PetMark(height: 84, dog: true),
                    SizedBox(width: 20),
                    PetMark(height: 52),
                  ]),
              Container(height: 4, color: T.ink),
              const SizedBox(height: 24),
            ]),
          ),
          const SizedBox(height: 28),
          NButton('시작하기', onTap: () => setState(() => step = 1)),
          const SizedBox(height: 14),
          const KoText('NOEV는 병을 진단하지 않아요. 기록을 정리하고 수의사에게 물어볼 것을 함께 준비해요.',
              style: T.fine),
          const SizedBox(height: 6),
          const KoText('계속하면 이용 안내와 개인정보 안내에 동의하는 것으로 봅니다.', style: T.fine),
        ],
      );

  // ---------- 1. 종 ----------
  Widget _speciesStep() {
    Widget opt(Species sp, String label) {
      final on = species == sp;
      final count = kBreeds.where((b) => b.species == sp).length;
      return Padding(
        padding: const EdgeInsets.only(bottom: T.cardGap),
        child: NCard(
          selected: on,
          onTap: () => setState(() {
            species = sp;
            breedName = null;
          }),
          child: Row(children: [
            PetMark(height: 40, dog: sp == Species.dog),
            const SizedBox(width: 16),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              KoText(label,
                  style: const TextStyle(
                      fontFamily: T.body, fontSize: 17, color: T.ink)),
              KoText('품종 $count가지', style: T.sub),
            ]),
            const Spacer(),
            _tick(on),
          ]),
        ),
      );
    }

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const SizedBox(height: 14),
      _stepLabel('1 / 4'),
      const KoText('어떤 아이와\n함께 지내세요?', style: T.h1),
      const SizedBox(height: 9),
      KoText('나중에 여러 마리를 추가할 수 있어요', style: T.sub),
      const SizedBox(height: 22),
      opt(Species.cat, '고양이'),
      opt(Species.dog, '강아지'),
      const SizedBox(height: 9),
      const NCard(
        dashed: true,
        child: KoText('두 종을 함께 키우세요? 먼저 한 아이만 등록하고 끝나면 바로 추가할 수 있어요.',
            style: T.sub),
      ),
      const SizedBox(height: 22),
      NButton('다음',
          onTap: species == null ? null : () => setState(() => step = 2)),
    ]);
  }

  // ---------- 2. 이름 ----------
  Widget _nameStep() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _back(1),
          _stepLabel('2 / 4'),
          const KoText('이름을 알려주세요', style: T.h1),
          const SizedBox(height: 9),
          KoText('앱에서 부를 이름이에요', style: T.sub),
          const SizedBox(height: 20),
          TextField(
            autofocus: true,
            decoration: _fieldDeco('예: 나비'),
            style: T.bodyM,
            onChanged: (v) => setState(() => name = v),
          ),
          const SizedBox(height: 20),
          NButton('다음',
              onTap: name.trim().isEmpty ? null : () => setState(() => step = 3)),
        ],
      );

  // ---------- 3. 품종 ----------
  Widget _breedStep() {
    Widget escape(String label, VoidCallback tap) => Padding(
          padding: const EdgeInsets.only(bottom: T.cardGap),
          child: NCard(
            onTap: tap,
            child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  KoText(label,
                      style: const TextStyle(
                          fontFamily: T.body, fontSize: 16, color: T.ink)),
                  const Icon(Icons.chevron_right, size: 18, color: T.faint),
                ]),
          ),
        );

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _back(2),
      _stepLabel('3 / 4'),
      const KoText('품종을 알고 계세요?', style: T.h1),
      const SizedBox(height: 9),
      KoText('알려주시면 그 품종이 주의할 것을 미리 챙겨드려요', style: T.sub),
      const SizedBox(height: 18),
      SizedBox(
        height: 300,
        child: BreedPicker(
          species: species!,
          onPick: (b) => setState(() {
            breedName = b.name;
            conf = b.isMix ? BreedConfidence.mix : BreedConfidence.sure;
            freeText = null;
            step = 4;
          }),
        ),
      ),
      const Divider(color: T.rule, height: 28),
      escape('잘 모르겠어요', () => setState(() {
            breedName = null;
            conf = BreedConfidence.unknown;
            step = 4;
          })),
      escape('목록에 없어요', _freeTextSheet),
      const SizedBox(height: 4),
      const KoText('몰라도 괜찮아요. 나중에 언제든 채울 수 있고, 그동안도 앱은 그대로 쓸 수 있어요.',
          style: T.fine),
    ]);
  }

  void _freeTextSheet() {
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
          const KoText('품종 이름을 알려주세요', style: T.h2),
          const SizedBox(height: 8),
          KoText('목록에 없는 품종도 저장해 둘게요. 안내는 종 공통 정보로 제공해요.', style: T.sub),
          const SizedBox(height: 16),
          TextField(
              controller: c,
              autofocus: true,
              decoration: _fieldDeco('품종 이름'),
              style: T.bodyM),
          const SizedBox(height: 14),
          NButton('저장', onTap: () {
            if (c.text.trim().isEmpty) return;
            setState(() {
              freeText = c.text.trim();
              breedName = null;
              conf = BreedConfidence.unknown;
              step = 4;
            });
            Navigator.pop(ctx);
          }),
        ]),
      ),
    );
  }

  // ---------- 4. 나이 ----------
  Widget _ageStep() {
    Widget opt(BirthPrecision p, String label, String tag) {
      final on = prec == p;
      return Padding(
        padding: const EdgeInsets.only(bottom: T.cardGap),
        child: NCard(
          selected: on,
          onTap: () => setState(() => prec = p),
          child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                KoText(label,
                    style: const TextStyle(
                        fontFamily: T.body, fontSize: 16, color: T.ink)),
                KoText(tag,
                    style: T.label.copyWith(color: on ? T.teal : T.faint)),
              ]),
        ),
      );
    }

    final ready = prec == BirthPrecision.unknown ||
        prec == BirthPrecision.estimate ||
        birth != null;

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _back(3),
      _stepLabel('4 / 4'),
      const KoText('나이는 어떻게\n알고 계세요?', style: T.h1),
      const SizedBox(height: 9),
      KoText('접종과 검진 시기를 계산하는 데 써요', style: T.sub),
      const SizedBox(height: 20),
      opt(BirthPrecision.day, '생년월일을 알아요', '정확'),
      opt(BirthPrecision.month, '연도와 월만 알아요', '대략'),
      opt(BirthPrecision.estimate, '대략 몇 살인지만 알아요', '추정'),
      opt(BirthPrecision.unknown, '모르겠어요', '건너뛰기'),
      if (prec == BirthPrecision.day || prec == BirthPrecision.month)
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: NButton(
            birth == null
                ? '날짜 고르기'
                : '${birth!.year}.${birth!.month}.${birth!.day}',
            secondary: true,
            onTap: _pickDate,
          ),
        ),
      if (prec == BirthPrecision.estimate)
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            _stepBtn('−', () => setState(() => estAge = (estAge - 1).clamp(0, 25))),
            SizedBox(
                width: 120,
                child: KoText('약 $estAge세',
                    textAlign: TextAlign.center, style: T.numStyle)),
            _stepBtn('+', () => setState(() => estAge = (estAge + 1).clamp(0, 25))),
          ]),
        ),
      if (prec == BirthPrecision.estimate || prec == BirthPrecision.month)
        const Padding(
          padding: EdgeInsets.only(top: 16),
          child: InfoBox(
            child: KoText(
                '추정 나이로 저장돼요. 화면에 "약 O세"로 표시되고, 병원에서 말할 때 헷갈리지 않도록 추정 표시가 유지돼요.',
                style: TextStyle(
                    fontFamily: T.body,
                    fontWeight: FontWeight.w400,
                    fontSize: 15,
                    height: 1.65,
                    color: T.deep)),
          ),
        ),
      if (prec == BirthPrecision.unknown)
        const Padding(
          padding: EdgeInsets.only(top: 16),
          child: InfoBox(
            child: KoText('나이를 몰라도 괜찮아요. 접종 시기 계산만 빠지고 나머지 기능은 그대로 쓸 수 있어요.',
                style: TextStyle(
                    fontFamily: T.body,
                    fontWeight: FontWeight.w400,
                    fontSize: 15,
                    height: 1.65,
                    color: T.deep)),
          ),
        ),
      const SizedBox(height: 20),
      NButton('시작하기', onTap: ready ? _finish : null),
    ]);
  }

  Widget _stepBtn(String s, VoidCallback tap) => InkWell(
        onTap: tap,
        borderRadius: BorderRadius.circular(21),
        child: Container(
          width: 52,
          height: 52,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: T.appBg,
            shape: BoxShape.circle,
            border: Border.all(color: T.rule2),
          ),
          child: KoText(s, style: const TextStyle(fontSize: 19, color: T.teal)),
        ),
      );

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: DateTime(now.year - 2, now.month),
      firstDate: DateTime(now.year - 30),
      lastDate: now,
    );
    if (d != null) setState(() => birth = d);
  }

  void _finish() {
    DateTime? b;
    if (prec == BirthPrecision.day || prec == BirthPrecision.month) {
      b = birth;
    } else if (prec == BirthPrecision.estimate) {
      b = DateTime.now().subtract(Duration(days: (estAge * 365.25).round()));
    }
    final p = Pet(
      id: store.uid(),
      name: name.trim(),
      species: species!,
      breedName: breedName,
      breedConfidence: conf,
      breedFreeText: freeText,
      birth: b,
      birthPrecision: prec,
    );
    store.addPet(p);
    // 더보기에서 push 로 열었다면 닫아준다.
    // 최초 실행이라면 루트가 자동으로 AppShell 로 바뀐다.
    if (Navigator.of(context).canPop()) Navigator.pop(context);
  }
}

Widget _tick(bool on) => Container(
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        color: on ? T.teal : Colors.transparent,
        shape: BoxShape.circle,
        border: Border.all(color: on ? T.teal : T.rule2, width: 1.5),
      ),
      child: on
          ? const Icon(Icons.check, size: 13, color: Colors.white)
          : null,
    );

InputDecoration _fieldDeco(String hint) => InputDecoration(
      hintText: hint,
      hintStyle: T.sub,
      filled: true,
      fillColor: T.appBg,
      contentPadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(T.radiusBtn),
        borderSide: const BorderSide(color: T.rule2),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(T.radiusBtn),
        borderSide: const BorderSide(color: T.rule2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(T.radiusBtn),
        borderSide: const BorderSide(color: T.teal, width: 1.5),
      ),
    );
