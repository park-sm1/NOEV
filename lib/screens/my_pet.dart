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
import 'medical_history.dart';
import 'onboarding.dart';
import 'pet_info.dart';
import 'more.dart';
import '../widgets/logo.dart';
import '../widgets/pet_head.dart';

/// 내 아이 탭. 아이에 관한 정보와 설정이 여기서 시작한다.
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
        final open = p.tasks.where((t) => !t.done).length;
        final rec = p.medical.length + p.vaccines.length;

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            const PetHead('내 아이'),
            _profile(context, p),

            const SectionLabel('건강'),
            MenuTile(
                icon: Icons.vaccines_outlined,
                title: '접종과 진료 기록',
                sub: '맞은 백신, 다녀온 병원과 처방',
                badge: rec == 0 ? null : '$rec',
                onTap: () => openPage(context, const MedicalHistoryScreen())),
            if (!memorial)
              MenuTile(
                  icon: Icons.event_available_outlined,
                  title: '다가오는 일정',
                  sub: '접종, 구충, 검진 예정일과 알림',
                  badge: open == 0 ? null : '$open',
                  onTap: () => openPage(context, const CareScreen())),
            MenuTile(
                icon: Icons.no_food_outlined,
                title: '알레르기와 음식',
                sub: '조심할 재료와 주면 안 되는 것',
                badge: p.allergies.isEmpty ? null : '${p.allergies.length}',
                onTap: () => openPage(context, const AllergyScreen())),
            MenuTile(
                icon: Icons.menu_book_outlined,
                title: '품종 가이드',
                sub: '${PetLogic.breedLabel(p)}에게 자주 보고되는 질환',
                onTap: () => openPage(context,
                    const SubPage(title: '품종 가이드', child: GuideScreen()))),
            if (memorial)
              MenuTile(
                  icon: Icons.spa_outlined,
                  title: '작별 안내',
                  sub: '장례 절차와 이후에 해야 할 일',
                  onTap: () => openPage(context, const FarewellScreen())),

            SectionLabel('생활 정보',
                action: '수정',
                onAction: () => openPage(context, const PetInfoScreen())),
            _lifeInfo(context, p),

            const SectionLabel('앱'),
            MenuTile(
                icon: Icons.add_circle_outline,
                title: '아이 추가',
                onTap: () => openPage(context, const OnboardingScreen())),
            MenuTile(
                icon: Icons.settings_outlined,
                title: '설정',
                sub: '알림, 글자 크기, 내보내기',
                onTap: () => openPage(context,
                    const SubPage(title: '설정', child: MoreScreen()))),
          ],
        );
      },
    );
  }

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
    return [s, n].whereType<String>().join(', ');
  }

  Widget _profile(BuildContext context, Pet p) {
    final fill = store.profileFill;
    final sexLine = _sex(p);
    final quiet = p.status == PetStatus.memorial;
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
          color: quiet ? T.card : T.wash,
          borderRadius: BorderRadius.circular(26)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
          Expanded(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  KoText(p.name, style: T.h1.copyWith(fontSize: 32)),
                  const SizedBox(height: 4),
                  KoText('${PetLogic.breedLabel(p)}, ${PetLogic.ageLabel(p)}',
                      style: T.bodyM),
                  if (sexLine.isNotEmpty) KoText(sexLine, style: T.sub),
                  if ((p.regNo ?? '').isNotEmpty)
                    KoText('등록번호 ${p.regNo}', style: T.sub),
                ]),
          ),
          PetMark(
              height: 76,
              dog: p.species == Species.dog,
              color: quiet ? T.faint : T.ink,
              eye: quiet ? T.card : T.yellow),
        ]),
        const SizedBox(height: 18),
        NButton('프로필 수정',
            onTap: () => openPage(context, const EditPetScreen())),
        if (fill.missing.isNotEmpty && !quiet) ...[
          const SizedBox(height: 12),
          KoText('아직 비어 있어요: ${fill.missing.join(', ')}', style: T.sub),
        ],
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
        onTap: () => openPage(context, const PetInfoScreen()),
        child: Row(children: [
          const Expanded(
            child: KoText(
                '다니는 병원, 먹는 사료, 먹는 약, 보험, 성격을 적어 두세요. '
                '병원에 가거나 아이를 맡길 때 그대로 보여줄 수 있어요.',
                style: T.sub),
          ),
          const SizedBox(width: 8),
          KoText('적기', style: T.label.copyWith(color: T.teal)),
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
              SizedBox(width: 96, child: KoText(r[0], style: T.sub)),
              Expanded(child: KoText(r[1], style: T.bodyS)),
            ]),
          ),
        if (phone.isNotEmpty)
          NButton('${p.mainClinic ?? '병원'}에 전화',
              secondary: true, onTap: () => LinkService.call(phone)),
      ]),
    );
  }
}
