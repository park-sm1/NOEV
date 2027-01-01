import 'package:flutter/material.dart';
import '../main.dart';
import '../models.dart';
import '../config.dart';
import '../theme.dart';
import '../data/links.dart';
import '../services/link_service.dart';
import '../logic/walk.dart';

/// 생활·등록 정보 입력.
///
/// 품종과 나이 같은 기본 프로필(EditPetScreen)과 나눠 둔 이유:
/// 여기 있는 것은 전부 선택 입력이고, 병원에 갈 때나 아이를 맡길 때
/// 꺼내 보는 정보라서 성격이 다르다.
/// 비워 둬도 앱의 다른 기능에는 영향이 없다.
class PetInfoScreen extends StatefulWidget {
  const PetInfoScreen({super.key});
  @override
  State<PetInfoScreen> createState() => _PetInfoScreenState();
}

class _PetInfoScreenState extends State<PetInfoScreen> {
  late final TextEditingController regNo;
  late final TextEditingController clinic;
  late final TextEditingController clinicPhone;
  late final TextEditingController food;
  late final TextEditingController meds;
  late final TextEditingController insurance;
  late final TextEditingController memo;
  late final TextEditingController walkArea;
  late Sex sex;
  late Social social;
  DogSize? sizeOverride;
  String? error;

  @override
  void initState() {
    super.initState();
    final p = store.pet!;
    regNo = TextEditingController(text: p.regNo ?? '');
    clinic = TextEditingController(text: p.mainClinic ?? '');
    clinicPhone = TextEditingController(text: p.mainClinicPhone ?? '');
    food = TextEditingController(text: p.food ?? '');
    meds = TextEditingController(text: p.meds ?? '');
    insurance = TextEditingController(text: p.insurance ?? '');
    memo = TextEditingController(text: p.memo ?? '');
    sex = p.sex;
    walkArea = TextEditingController(text: p.walkArea ?? '');
    social = p.social;
    sizeOverride = p.sizeOverride;
  }

  @override
  void dispose() {
    for (final c in [regNo, clinic, clinicPhone, food, meds, insurance, memo, walkArea]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _clean(TextEditingController c) {
    final t = c.text.trim();
    return t.isEmpty ? null : t;
  }

  void _save() {
    // 동물등록번호는 15자리 숫자다. 적었다면 형식만 확인한다.
    final reg = regNo.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (regNo.text.trim().isNotEmpty && reg.length != 15) {
      setState(() => error = '동물등록번호는 숫자 15자리예요. 지금 ${reg.length}자리가 적혀 있어요.');
      return;
    }
    store.updatePet((x) {
      x.sex = sex;
      x.regNo = reg.isEmpty ? null : reg;
      x.mainClinic = _clean(clinic);
      x.mainClinicPhone = _clean(clinicPhone);
      x.food = _clean(food);
      x.meds = _clean(meds);
      x.insurance = _clean(insurance);
      x.memo = _clean(memo);
      x.social = social;
      x.walkArea = _clean(walkArea);
      x.sizeOverride = sizeOverride;
    });
    Navigator.pop(context);
  }

  /// 산책 모임에서 쓰는 정보 (강아지만)
  List<Widget> _walkSection(Pet p) {
    // 자동 판단 값을 보여주려고, 직접 고른 값을 잠시 빼고 계산한다.
    final keep = p.sizeOverride;
    p.sizeOverride = null;
    final auto = WalkLogic.sizeOf(p);
    p.sizeOverride = keep;
    return [
      const SectionLabel('산책'),
      const KoText('다른 개를 만났을 때', style: T.sub),
      const SizedBox(height: 4),
      Wrap(
        children: Social.values
            .map((v) => NPill(WalkLogic.socialLabel(v),
                on: social == v, onTap: () => setState(() => social = v)))
            .toList(),
      ),
      const SizedBox(height: 8),
      TextField(
          controller: walkArea,
          style: T.bodyM,
          decoration: nInput('주로 산책하는 동네 (예: 수영구 광안동)')),
      const KoText('구·동 단위까지만 적어 주세요. 같은 동네 모임을 먼저 보여드려요.', style: T.fine),
      const SizedBox(height: 10),
      const KoText('크기', style: T.sub),
      const SizedBox(height: 4),
      Wrap(children: [
        NPill(
            auto.size == null
                ? '자동 (아직 모름)'
                : '자동 (${WalkLogic.sizeLabel(auto.size!)}견)',
            on: sizeOverride == null,
            onTap: () => setState(() => sizeOverride = null)),
        ...DogSize.values.map((v) => NPill('${WalkLogic.sizeLabel(v)}견',
            on: sizeOverride == v,
            onTap: () => setState(() => sizeOverride = v))),
      ]),
      KoText(
          auto.size == null
              ? '품종을 모르거나 믹스라면 체중을 기록하면 자동으로 정해져요 (10kg 미만 소형 · 25kg 미만 중형).'
              : '자동: ${auto.basis}. 실제 체격과 다르면 직접 골라 주세요.',
          style: T.fine),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final p = store.pet!;
    return SubPage(
      title: '${p.name} 생활·등록 정보',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          const KoText('모두 선택 입력이에요. 아는 것만 적어도 됩니다.', style: T.fine),

          const SectionLabel('성별', top: 14),
          Wrap(children: [
            NPill('수컷',
                on: sex == Sex.male,
                onTap: () => setState(() => sex = Sex.male)),
            NPill('암컷',
                on: sex == Sex.female,
                onTap: () => setState(() => sex = Sex.female)),
            NPill('모름',
                on: sex == Sex.unknown,
                onTap: () => setState(() => sex = Sex.unknown)),
          ]),

          const SectionLabel('동물등록'),
          TextField(
            controller: regNo,
            keyboardType: TextInputType.number,
            maxLength: 15,
            style: T.bodyM,
            decoration: nInput('동물등록번호 15자리'),
          ),
          KoText(
              p.species == Species.dog
                  ? '등록증이나 내장칩 확인서에 적혀 있어요. 번호를 모르면 아래에서 조회할 수 있어요.'
                  : '고양이를 등록했다면 등록증에 적힌 번호를 적어 주세요.',
              style: T.fine),
          const SizedBox(height: 8),
          NButton('국가동물보호정보시스템에서 조회',
              secondary: true,
              onTap: () => LinkService.openUrl(LinkData.animalGo)),

          const SectionLabel('다니는 병원'),
          TextField(
              controller: clinic,
              style: T.bodyM,
              decoration: nInput('병원 이름')),
          const SizedBox(height: 8),
          TextField(
              controller: clinicPhone,
              keyboardType: TextInputType.phone,
              style: T.bodyM,
              decoration: nInput('병원 전화번호')),
          const KoText('적어 두면 내 아이 화면에서 바로 전화를 걸 수 있어요.', style: T.fine),

          const SectionLabel('먹는 것'),
          TextField(
              controller: food,
              style: T.bodyM,
              decoration: nInput('지금 먹는 사료 (제품 이름)')),
          const SizedBox(height: 8),
          TextField(
              controller: meds,
              maxLines: 2,
              style: T.bodyM,
              decoration: nInput('먹고 있는 약이나 영양제')),
          const KoText('병원에서 "지금 먹는 약 있나요?"라고 물을 때 그대로 보여주면 돼요.',
              style: T.fine),

          const SectionLabel('보험'),
          TextField(
              controller: insurance,
              style: T.bodyM,
              decoration: nInput('가입한 보험 (회사와 상품 이름)')),

          const SectionLabel('알아둘 점'),
          TextField(
              controller: memo,
              maxLines: 4,
              maxLength: 300,
              style: T.bodyM,
              decoration: nInput('성격, 겁내는 것, 만지면 싫어하는 곳, 병원이나 시터에게 알릴 점')),

          if (Features.later && p.species == Species.dog) ..._walkSection(p),

          if (error != null) ...[
            const SizedBox(height: 6),
            KoText(error!,
                style: const TextStyle(
                    fontFamily: T.body, fontSize: 15, color: T.stamp)),
          ],
          const SizedBox(height: 14),
          NButton('저장', onTap: _save),
        ],
      ),
    );
  }
}
