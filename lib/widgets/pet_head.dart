import 'package:flutter/material.dart';
import '../main.dart';
import '../models.dart';
import '../theme.dart';
import '../logic/cards.dart';
import 'logo.dart';

/// 탭마다 맨 위에 놓는 제목 줄. 오른쪽 이름을 누르면 아이를 바꾼다.
class PetHead extends StatelessWidget {
  final String title;
  const PetHead(this.title, {super.key});

  @override
  Widget build(BuildContext context) {
    final p = store.pet!;
    final many = store.pets.length > 1;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(children: [
        Expanded(child: Text(title, style: T.h1)),
        InkWell(
          onTap: many ? () => _sheet(context) : null,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            constraints: const BoxConstraints(minHeight: 44),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
                color: T.card, borderRadius: BorderRadius.circular(12)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              PetMark(height: 20, dog: p.species == Species.dog),
              const SizedBox(width: 8),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 120),
                child: Text(p.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontFamily: T.body,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: T.ink)),
              ),
              if (many) const Icon(Icons.expand_more, size: 20, color: T.ink),
            ]),
          ),
        ),
      ]),
    );
  }

  static void _sheet(BuildContext context) => showModalBottomSheet(
        context: context,
        backgroundColor: T.appBg,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
        builder: (ctx) => SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('어느 아이를 볼까요?', style: T.h2),
                  const SizedBox(height: 16),
                  for (final p in store.pets)
                    Padding(
                      padding: const EdgeInsets.only(bottom: T.cardGap),
                      child: NCard(
                        selected: p.id == store.currentPetId,
                        onTap: () {
                          store.selectPet(p.id);
                          Navigator.pop(ctx);
                        },
                        child: Row(children: [
                          PetMark(
                              height: 34,
                              dog: p.species == Species.dog,
                              color: p.status == PetStatus.memorial
                                  ? T.faint
                                  : T.ink),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(p.name, style: T.h3),
                                  Text(
                                      p.status == PetStatus.memorial
                                          ? '추모'
                                          : PetLogic.breedLabel(p),
                                      style: T.sub),
                                ]),
                          ),
                        ]),
                      ),
                    ),
                ]),
          ),
        ),
      );
}
