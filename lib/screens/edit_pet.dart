import 'package:flutter/material.dart';
import '../main.dart';
import '../models.dart';
import '../theme.dart';
import '../logic/cards.dart';
import '../widgets/breed_picker.dart';

class EditPetScreen extends StatefulWidget {
  const EditPetScreen({super.key});
  @override
  State<EditPetScreen> createState() => _EditPetScreenState();
}

class _EditPetScreenState extends State<EditPetScreen> {
  late final TextEditingController nameCtrl;

  @override
  void initState() {
    super.initState();
    nameCtrl = TextEditingController(text: store.pet!.name);
  }

  @override
  void dispose() {
    nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
        title: const KoText('프로필 수정',
            style: TextStyle(
                fontFamily: T.body,
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: T.ink)),
        titleSpacing: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          KoText('이름', style: T.label),
          const SizedBox(height: 8),
          TextField(
            controller: nameCtrl,
            style: T.bodyM,
            decoration: InputDecoration(
              filled: true,
              fillColor: T.appBg,
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(T.radiusBtn),
                  borderSide: const BorderSide(color: T.rule2)),
            ),
            onChanged: (v) => store.updatePet((x) => x.name = v),
          ),
          const SizedBox(height: 16),
          KoText('품종', style: T.label),
          const SizedBox(height: 8),
          NCard(
            onTap: _pickBreed,
            child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  KoText(PetLogic.breedLabel(p),
                      style: const TextStyle(
                          fontFamily: T.body, fontSize: 16, color: T.ink)),
                  const Icon(Icons.chevron_right, size: 18, color: T.faint),
                ]),
          ),
          const SizedBox(height: 16),
          KoText('나이', style: T.label),
          const SizedBox(height: 8),
          NCard(
            child: Column(children: [
              Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    KoText(PetLogic.ageLabel(p),
                        style: const TextStyle(
                            fontFamily: T.body, fontSize: 16, color: T.ink)),
                    KoText(
                        {
                          BirthPrecision.day: '정확',
                          BirthPrecision.month: '대략',
                          BirthPrecision.estimate: '추정',
                          BirthPrecision.unknown: '미상',
                        }[p.birthPrecision]!,
                        style: T.label),
                  ]),
              const SizedBox(height: 10),
              NButton('생년월일 고르기', secondary: true, onTap: () async {
                final now = DateTime.now();
                final d = await showDatePicker(
                  context: context,
                  initialDate: p.birth ?? DateTime(now.year - 2),
                  firstDate: DateTime(now.year - 30),
                  lastDate: now,
                );
                if (d != null) {
                  store.updatePet((x) {
                    x.birth = d;
                    x.birthPrecision = BirthPrecision.day;
                  });
                  PetLogic.seedTasks(p, store.uid);
                  setState(() {});
                }
              }),
            ]),
          ),
          const SizedBox(height: 16),
          KoText('상태', style: T.label),
          const SizedBox(height: 8),
          _tri('중성화', p.neutered, (v) => store.updatePet((x) => x.neutered = v)),
          _tri('실외 출입', p.outdoorAccess,
              (v) => store.updatePet((x) => x.outdoorAccess = v)),
          NCard(
            child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const KoText('접종 이력',
                      style: TextStyle(
                          fontFamily: T.body, fontSize: 16, color: T.ink)),
                  Row(children: [
                    _seg('알아요', p.vaxHistory == VaxHistory.known,
                        () => store.setVaxHistory(VaxHistory.known)),
                    _seg('몰라요', p.vaxHistory == VaxHistory.unknown,
                        () => store.setVaxHistory(VaxHistory.unknown)),
                  ]),
                ]),
          ),
          const SizedBox(height: 20),
          NButton('저장', onTap: () => Navigator.pop(context)),
        ],
      ),
    );
  }

  Widget _tri(String label, Tri v, void Function(Tri) set) => Padding(
        padding: const EdgeInsets.only(bottom: T.cardGap),
        child: NCard(
          child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                KoText(label,
                    style: const TextStyle(
                        fontFamily: T.body, fontSize: 16, color: T.ink)),
                Row(children: [
                  _seg('예', v == Tri.yes, () => setState(() => set(Tri.yes))),
                  _seg('아니요', v == Tri.no, () => setState(() => set(Tri.no))),
                  _seg('모름', v == Tri.unknown,
                      () => setState(() => set(Tri.unknown))),
                ]),
              ]),
        ),
      );

  Widget _seg(String label, bool on, VoidCallback tap) => InkWell(
        onTap: tap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          margin: const EdgeInsets.only(left: 4),
          decoration: BoxDecoration(
            color: on ? T.teal : Colors.transparent,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: on ? T.teal : T.rule2),
          ),
          child: KoText(label,
              style: TextStyle(
                  fontFamily: T.body,
                  fontSize: 15,
                  color: on ? Colors.white : T.soft)),
        ),
      );

  void _pickBreed() {
    final p = store.pet!;
    showModalBottomSheet(
      context: context,
      backgroundColor: T.appBg,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (ctx) => SizedBox(
        height: MediaQuery.of(ctx).size.height * 0.75,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 18, 20),
          child: Column(children: [
            const KoText('품종 선택', style: T.h2),
            const SizedBox(height: 14),
            Expanded(
              child: BreedPicker(
                species: p.species,
                onPick: (b) {
                  store.updatePet((x) {
                    x.breedName = b.name;
                    x.breedConfidence = b.isMix
                        ? BreedConfidence.mix
                        : BreedConfidence.sure;
                    x.breedFreeText = null;
                  });
                  Navigator.pop(ctx);
                  setState(() {});
                },
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
