import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../main.dart';
import '../models.dart';
import '../theme.dart';
import '../logic/cards.dart';
import '../widgets/logo.dart';
import '../widgets/pet_head.dart';
import 'log_entry.dart';
import 'medical_history.dart';

/// 기록. 매일 남긴 줄과 접종을 한 줄 위에 시간 순서로 놓는다.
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
        final lp = p.status == PetStatus.memorial
            ? null
            : PetLogic.linkedPattern(p);
        final items = <(DateTime, LogEntry?, VaccineRecord?)>[
          for (final l in p.logs) (l.at, l, null),
          for (final v in p.vaccines) (v.at, null, v),
        ]..sort((a, b) => b.$1.compareTo(a.$1));

        final now = DateTime.now();
        final rows = <Widget>[];
        String? month;
        for (var i = 0; i < items.length; i++) {
          final at = items[i].$1;
          final m = at.year == now.year
              ? '${at.month}월'
              : '${at.year}년 ${at.month}월';
          if (m != month) {
            rows.add(SectionLabel(m));
            month = m;
          }
          final next = i + 1 < items.length ? items[i + 1].$1 : null;
          final last = next == null ||
              next.year != at.year ||
              next.month != at.month;
          rows.add(_row(context, items[i], last,
              lp?.logs.any((l) => l.id == items[i].$2?.id) ?? false));
        }

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            const PetHead('기록'),
            Row(children: [
              Expanded(
                  child: NButton('한 줄 남기기',
                      onTap: p.status == PetStatus.memorial
                          ? null
                          : () => openPage(context, const LogEntryScreen()))),
              const SizedBox(width: 10),
              Expanded(
                  child: NButton('접종·진료 적기',
                      secondary: true,
                      onTap: () =>
                          openPage(context, const MedicalHistoryScreen()))),
            ]),
            if (lp != null) ...[const SizedBox(height: 16), _linked(context, lp)],
            if (weights.length >= 2) ...[
              const SizedBox(height: 16),
              _chart(weights)
            ],
            if (items.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 56, bottom: 18),
                child: Center(
                    child: PetPose(
                        p.species == Species.dog ? Pose.sit : Pose.sleep,
                        height: p.species == Species.dog ? 72 : 48,
                        dog: p.species == Species.dog)),
              ),
            if (items.isEmpty)
              const Padding(
                padding: EdgeInsets.zero,
                child: KoText('아직 기록이 없어요.\n오늘 체중 한 번이면 시작이에요.',
                    textAlign: TextAlign.center, style: T.bodyS),
              ),
            ...rows,
          ],
        );
      },
    );
  }

  Widget _linked(BuildContext context, LinkedPattern lp) {
    final asked =
        store.pet!.questions.any((q) => q.open && q.text == lp.question);
    return InfoBox(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        KoText('${lp.since} ${lp.kind} 기록이 ${lp.logs.length}번 이어졌어요',
            style: T.h3),
        const SizedBox(height: 6),
        const KoText('접종이 원인이라는 뜻은 아니에요. 관련이 있는지는 수의사에게 물어보세요.',
            style: T.sub),
        const SizedBox(height: 14),
        NButton(asked ? '질문에 담았어요' : '질문에 담기',
            secondary: asked,
            onTap: asked
                ? null
                : () {
                    store.addQuestion(lp.question);
                    ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: KoText('진료 준비에 담았어요')));
                  }),
      ]),
    );
  }

  Widget _row(BuildContext context, (DateTime, LogEntry?, VaccineRecord?) it,
      bool last, bool hot) {
    final l = it.$2;
    final v = it.$3;
    final String text;
    if (v != null) {
      text = '${v.name.split(' (').first} 접종';
    } else if (l!.type == LogType.weight) {
      text = '체중 ${l.num!.toStringAsFixed(1)}kg';
    } else {
      text = (l.text ?? '').isEmpty ? '사진' : l.text!;
    }
    final sub = v != null
        ? v.clinic
        : (l!.type == LogType.weight ? '' : labels[l.type]!);

    return InkWell(
      onTap: v != null
          ? () => openPage(context, const MedicalHistoryScreen())
          : null,
      onLongPress: l == null ? null : () => _confirm(context, l, text),
      child: IntrinsicHeight(
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SizedBox(
            width: 44,
            child: Padding(
              padding: const EdgeInsets.only(top: 12),
              child: KoText('${it.$1.day}일',
                  style: T.label.copyWith(fontWeight: FontWeight.w500)),
            ),
          ),
          SizedBox(
            width: 30,
            child: CustomPaint(
                painter: _Dot(
                    last: last,
                    fill: v != null
                        ? T.yellow
                        : (hot ? T.stamp : T.appBg))),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 11),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    KoText(text,
                        style: TextStyle(
                            fontFamily: T.body,
                            fontSize: 16.5,
                            height: 1.45,
                            fontWeight:
                                v != null ? FontWeight.w700 : FontWeight.w500,
                            color: T.ink)),
                    if (sub.isNotEmpty) KoText(sub, style: T.fine),
                    if (l != null && l.photos.isNotEmpty && !kIsWeb)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Wrap(spacing: 8, children: [
                          for (final ph in l.photos)
                            if (File(ph).existsSync())
                              GestureDetector(
                                onTap: () => _viewPhoto(context, ph),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Image.file(File(ph),
                                      width: 72, height: 72, fit: BoxFit.cover),
                                ),
                              ),
                        ]),
                      ),
                  ]),
            ),
          ),
          if (l != null)
            IconButton(
              tooltip: '지우기',
              onPressed: () => _confirm(context, l, text),
              icon: const Icon(Icons.more_horiz, size: 22, color: T.faint),
            ),
        ]),
      ),
    );
  }

  void _confirm(BuildContext context, LogEntry l, String text) =>
      showModalBottomSheet(
        context: context,
        backgroundColor: T.appBg,
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
        builder: (ctx) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const KoText('이 기록을 지울까요?', style: T.h2),
                  const SizedBox(height: 8),
                  KoText('${l.at.month}월 ${l.at.day}일, $text', style: T.bodyS),
                  const SizedBox(height: 20),
                  NButton('기록 지우기', onTap: () {
                    store.removeLog(l.id);
                    Navigator.pop(ctx);
                  }),
                  const SizedBox(height: 10),
                  NButton('그대로 두기',
                      secondary: true, onTap: () => Navigator.pop(ctx)),
                ]),
          ),
        ),
      );

  void _viewPhoto(BuildContext context, String path) => showDialog(
        context: context,
        builder: (ctx) => GestureDetector(
          onTap: () => Navigator.pop(ctx),
          child: Container(
            color: const Color(0xE61B2559),
            child:
                Center(child: InteractiveViewer(child: Image.file(File(path)))),
          ),
        ),
      );

  Widget _chart(List<LogEntry> w) {
    final pts = w.take(12).toList().reversed.toList();
    final diff = pts.last.num! - pts.first.num!;
    // 5% 넘게 줄었을 때만 붉게 표시한다. 홈 카드와 같은 기준이다.
    final warn = diff / pts.first.num! <= -0.05;
    return NCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const KoText('체중', style: T.label),
        KoText('${pts.last.num!.toStringAsFixed(1)}kg', style: T.numStyle),
        KoText(
            diff.abs() < 0.05
                ? '${pts.first.at.month}월 ${pts.first.at.day}일과 같아요'
                : '${pts.first.at.month}월 ${pts.first.at.day}일보다 '
                    '${diff.abs().toStringAsFixed(1)}kg ${diff < 0 ? '줄었어요' : '늘었어요'}',
            style: T.label.copyWith(color: warn ? T.stamp : T.soft)),
        const SizedBox(height: 14),
        SizedBox(
          height: 76,
          width: double.infinity,
          child: CustomPaint(painter: _Chart(pts, warn)),
        ),
      ]),
    );
  }
}

/// 시간 줄 위의 점 하나
class _Dot extends CustomPainter {
  final bool last;
  final Color fill;
  _Dot({required this.last, required this.fill});
  @override
  void paint(Canvas c, Size s) {
    const y = 23.0;
    final x = s.width / 2;
    c.drawLine(Offset(x, y), Offset(x, last ? y : s.height + y),
        Paint()
          ..color = T.ink
          ..strokeWidth = 3);
    c.drawCircle(Offset(x, y), 8.5, Paint()..color = T.ink);
    c.drawCircle(Offset(x, y), 5.5, Paint()..color = fill);
  }

  @override
  bool shouldRepaint(covariant _Dot o) => o.last != last || o.fill != fill;
}

class _Chart extends CustomPainter {
  final List<LogEntry> pts;
  final bool warn;
  _Chart(this.pts, this.warn);

  @override
  void paint(Canvas c, Size s) {
    if (pts.length < 2) return;
    final vals = pts.map((e) => e.num!).toList();
    final mn = vals.reduce((a, b) => a < b ? a : b);
    final mx = vals.reduce((a, b) => a > b ? a : b);
    // 작은 흔들림이 크게 보이지 않도록 세로 폭을 체중의 10% 이상으로 둔다.
    final rg = (mx - mn) < mx * 0.1 ? mx * 0.1 : (mx - mn);
    final mid = (mx + mn) / 2;
    final t0 = pts.first.at.millisecondsSinceEpoch;
    final t1 = pts.last.at.millisecondsSinceEpoch;
    final line = Paint()
      ..color = T.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final path = Path();
    final at = <Offset>[];
    for (var i = 0; i < vals.length; i++) {
      // 가로 위치는 실제 날짜 간격을 따른다.
      final f = t1 == t0
          ? i / (vals.length - 1)
          : (pts[i].at.millisecondsSinceEpoch - t0) / (t1 - t0);
      final o = Offset(8 + f * (s.width - 16),
          s.height / 2 - ((vals[i] - mid) / rg) * (s.height - 20));
      at.add(o);
      i == 0 ? path.moveTo(o.dx, o.dy) : path.lineTo(o.dx, o.dy);
    }
    c.drawPath(path, line);
    for (var i = 0; i < at.length; i++) {
      final end = i == at.length - 1;
      c.drawCircle(at[i], end ? 8 : 5, Paint()..color = T.ink);
      c.drawCircle(at[i], end ? 5 : 2.5,
          Paint()..color = end ? (warn ? T.stamp : T.yellow) : T.card);
    }
  }

  @override
  bool shouldRepaint(covariant _Chart o) => true;
}
