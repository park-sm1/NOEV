import 'package:flutter/material.dart';
import '../models.dart';
import '../theme.dart';
import '../data/breeds.dart';

/// 품종 선택. 93종이라 칩으로 깔면 지저분해지므로 검색 + 그룹 목록으로 만든다.
class BreedPicker extends StatefulWidget {
  final Species species;
  final void Function(Breed) onPick;
  const BreedPicker({super.key, required this.species, required this.onPick});
  @override
  State<BreedPicker> createState() => _BreedPickerState();
}

class _BreedPickerState extends State<BreedPicker> {
  String q = '';

  static const groups = {
    Species.cat: ['단모종', '장모종', '무모·특수', '믹스'],
    Species.dog: ['소형견', '중형견', '대형견', '믹스'],
  };

  String _norm(String s) =>
      s.replaceAll(RegExp(r'[\s·()]'), '').toLowerCase();

  @override
  Widget build(BuildContext context) {
    final all = kBreeds.where((b) => b.species == widget.species).toList();
    final rows = q.isEmpty
        ? all
        : all.where((b) => _norm(b.name).contains(_norm(q))).toList();

    final items = <Widget>[];
    for (final g in groups[widget.species]!) {
      final inG = rows.where((b) => b.group == g).toList();
      if (inG.isEmpty) continue;
      items.add(Padding(
        padding: const EdgeInsets.only(top: 10, bottom: 6),
        child: Text(g, style: T.label.copyWith(letterSpacing: 1.4)),
      ));
      for (final b in inG) {
        items.add(InkWell(
          onTap: () => widget.onPick(b),
          child: Container(
            padding: const EdgeInsets.fromLTRB(2, 11, 6, 11),
            decoration:
                const BoxDecoration(border: Border(bottom: BorderSide(color: T.rule))),
            child: Row(children: [
              Expanded(
                  child: Text(b.name,
                      style: const TextStyle(
                          fontFamily: T.body,
                          fontWeight: FontWeight.w300,
                          fontSize: 14.5,
                          color: T.ink))),
              Text(b.traits,
                  style: const TextStyle(
                      fontFamily: T.mono, fontSize: 10, color: T.faint)),
            ]),
          ),
        ));
      }
    }

    return Column(children: [
      TextField(
        decoration: InputDecoration(
          hintText: '품종 이름으로 검색',
          hintStyle: T.sub,
          prefixIcon: const Icon(Icons.search, size: 18, color: T.faint),
          filled: true,
          fillColor: T.card,
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(T.radiusBtn),
            borderSide: const BorderSide(color: T.rule2),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(T.radiusBtn),
            borderSide: const BorderSide(color: T.rule2),
          ),
        ),
        style: T.bodyM,
        onChanged: (v) => setState(() => q = v),
      ),
      Expanded(
        child: rows.isEmpty
            ? Center(child: Text('검색 결과가 없어요', style: T.sub))
            : ListView(padding: EdgeInsets.zero, children: items),
      ),
    ]);
  }
}
