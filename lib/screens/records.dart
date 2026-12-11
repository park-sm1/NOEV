import 'package:flutter/material.dart';
import '../main.dart';
import '../models.dart';
import '../theme.dart';
import '../logic/cards.dart';
import 'log_entry.dart';
import 'dart:io';
import 'package:flutter/foundation.dart';

class RecordsScreen extends StatelessWidget {
  const RecordsScreen({super.key});

  static const labels = {
    LogType.weight: '체중',
    LogType.food: '밥',
    LogType.litter: '화장실',
    LogType.symptom: '증상',
    LogType.med: '약',
    LogType.note: '메모',
  };

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final p = store.pet!;
        final weights = PetLogic.logsOf(p, LogType.weight);
        final byMonth = <String, List<LogEntry>>{};
        for (final l in p.logs) {
          byMonth.putIfAbsent('${l.at.month}월', () => []).add(l);
        }

        return ListView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
          children: [
            Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('${p.name}의 기록', style: T.h2),
                  TextButton(
                    onPressed: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const LogEntryScreen())),
                    child: Text('＋ 추가', style: T.label.copyWith(color: T.teal)),
                  ),
                ]),
            if (weights.length >= 2) _chart(weights),
            if (p.logs.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 60),
                child: Center(
                  child: Text('아직 기록이 없어요.\n체중 한 번이면 시작이에요.',
                      textAlign: TextAlign.center, style: T.sub),
                ),
              ),
            ...byMonth.entries.map((e) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 16, bottom: 4),
                      child: Text(e.key, style: T.label),
                    ),
                    ...e.value.map((l) => _row(context, l)),
                  ],
                )),
          ],
        );
      },
    );
  }

  Widget _row(BuildContext context, LogEntry l) => Container(
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration:
            const BoxDecoration(border: Border(bottom: BorderSide(color: T.rule))),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(
            width: 46,
            child: Text(
                '${l.at.month.toString().padLeft(2, '0')}.${l.at.day.toString().padLeft(2, '0')}',
                style: const TextStyle(
                    fontFamily: T.mono, fontSize: 10.5, color: T.faint)),
          ),
          Expanded(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l.type == LogType.weight
                        ? '체중 ${l.num!.toStringAsFixed(1)}kg'
                        : '${labels[l.type]}  ${l.text ?? ''}',
                    style: const TextStyle(
                        fontFamily: T.body,
                        fontWeight: FontWeight.w300,
                        fontSize: 13.5,
                        color: T.ink),
                  ),
                  if (l.photos.isNotEmpty && !kIsWeb)
                    Padding(
                      padding: const EdgeInsets.only(top: 7),
                      child: Wrap(
                        spacing: 6,
                        children: l.photos
                            .where((p) => File(p).existsSync())
                            .map((p) => GestureDetector(
                                  onTap: () => _viewPhoto(context, p),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(6),
                                    child: Image.file(File(p),
                                        width: 54, height: 54, fit: BoxFit.cover),
                                  ),
                                ))
                            .toList(),
                      ),
                    ),
                ]),
          ),
          InkWell(
            onTap: () => store.removeLog(l.id),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text('삭제', style: T.fine),
            ),
          ),
        ]),
      );

  void _viewPhoto(BuildContext context, String path) {
    showDialog(
      context: context,
      builder: (ctx) => GestureDetector(
        onTap: () => Navigator.pop(ctx),
        child: Container(
          color: const Color(0xE61B2A2C),
          child: Center(child: InteractiveViewer(child: Image.file(File(path)))),
        ),
      ),
    );
  }

  Widget _chart(List<LogEntry> w) {
    final pts = w.take(12).toList().reversed.toList();
    final drop = pts.last.num! < pts.first.num!;
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: NCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('체중 추이', style: T.label),
            Text(
                '${drop ? '↓ ' : '↑ '}'
                '${(pts.last.num! - pts.first.num!).abs().toStringAsFixed(1)}kg',
                style: T.label.copyWith(color: drop ? T.stamp : T.faint)),
          ]),
          const SizedBox(height: 10),
          SizedBox(
            height: 64,
            child: CustomPaint(
                size: const Size(double.infinity, 64),
                painter: _Chart(pts.map((e) => e.num!).toList(), drop)),
          ),
        ]),
      ),
    );
  }
}

class _Chart extends CustomPainter {
  final List<double> vals;
  final bool drop;
  _Chart(this.vals, this.drop);

  @override
  void paint(Canvas c, Size s) {
    if (vals.length < 2) return;
    final mn = vals.reduce((a, b) => a < b ? a : b);
    final mx = vals.reduce((a, b) => a > b ? a : b);
    final rg = (mx - mn) == 0 ? 1.0 : (mx - mn);
    final path = Path();
    for (var i = 0; i < vals.length; i++) {
      final x = 4 + i * ((s.width - 8) / (vals.length - 1));
      final y = s.height - 8 - ((vals[i] - mn) / rg) * (s.height - 20);
      i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
    }
    c.drawLine(Offset(0, s.height - 2), Offset(s.width, s.height - 2),
        Paint()..color = T.rule);
    c.drawPath(
        path,
        Paint()
          ..color = drop ? T.stamp : T.teal
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round);
  }

  @override
  bool shouldRepaint(covariant _Chart o) => true;
}
