import 'package:flutter/material.dart';
import '../main.dart';
import '../models.dart';
import '../theme.dart';
import '../logic/cards.dart';
import 'dart:io';
import '../services/photo_service.dart';

/// 기록 입력. 10초 안에 끝나야 하므로 자유 입력보다 탭 선택을 우선한다.
class LogEntryScreen extends StatefulWidget {
  final LogType? initial;
  const LogEntryScreen({super.key, this.initial});
  @override
  State<LogEntryScreen> createState() => _LogEntryScreenState();
}

class _LogEntryScreenState extends State<LogEntryScreen> {
  late LogType type;
  double weight = 4.0;
  String text = '';
  bool addQuestion = false;
  DateTime day = DateTime.now();
  final List<String> photos = [];
  final ctrl = TextEditingController();

  static const labels = {
    LogType.weight: '체중',
    LogType.food: '밥',
    LogType.litter: '화장실',
    LogType.symptom: '증상',
    LogType.med: '약',
    LogType.note: '메모',
  };

  static const quick = {
    LogType.food: ['잘 먹음', '반만 먹음', '거부'],
    LogType.litter: ['평소와 같음', '횟수 늘어남', '소변 안 봄'],
    LogType.symptom: [
      '목을 긁음',
      '배를 핥음',
      '구토',
      '설사',
      '기침',
      '절뚝임',
      '기력 없음'
    ],
    LogType.med: ['처방약 투여'],
    LogType.note: <String>[],
  };

  @override
  void initState() {
    super.initState();
    type = widget.initial ?? LogType.weight;
    final lw = PetLogic.lastWeight(store.pet!);
    if (lw != null) weight = lw.num!;
  }

  @override
  void dispose() {
    ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = store.pet!;
    final lw = PetLogic.lastWeight(p);
    final canSave =
        type == LogType.weight || text.trim().isNotEmpty || photos.isNotEmpty;

    return Scaffold(
      backgroundColor: T.appBg,
      appBar: _bar(context, '오늘 기록'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          Text('무엇을 남길까요?', style: T.h2),
          const SizedBox(height: 10),
          Wrap(
            children: labels.entries
                .map((e) => NPill(e.value,
                    on: type == e.key,
                    onTap: () => setState(() {
                          type = e.key;
                          text = '';
                          ctrl.clear();
                        })))
                .toList(),
          ),
          const SizedBox(height: 14),
          if (type == LogType.weight) _weightInput(lw) else _textInput(),
          if (type == LogType.weight && lw != null) _warnBox(lw),
          const SizedBox(height: 20),
          _daySection(),
          const SizedBox(height: 20),
          _photoSection(),
          const SizedBox(height: 14),
          NButton('한 줄 남기기', onTap: canSave ? _save : null),
        ],
      ),
    );
  }

  Widget _weightInput(LogEntry? lw) {
    final diff = lw == null ? 0.0 : weight - lw.num!;
    return NCard(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Column(children: [
        Text('체중', style: T.label),
        const SizedBox(height: 12),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          _stepBtn('−', () => setState(() => weight = (weight - 0.1).clamp(0.1, 120))),
          SizedBox(
            width: 150,
            child: Text('${weight.toStringAsFixed(1)} kg',
                textAlign: TextAlign.center, style: T.numStyle),
          ),
          _stepBtn('＋', () => setState(() => weight = (weight + 0.1).clamp(0.1, 120))),
        ]),
        const SizedBox(height: 8),
        Text(
          lw == null
              ? '첫 기록이에요'
              : '지난 기록 ${lw.num!.toStringAsFixed(1)}kg 대비 '
                  '${diff >= 0 ? '+' : ''}${diff.toStringAsFixed(1)}kg',
          style: T.sub.copyWith(color: diff < -0.05 ? T.stamp : T.faint),
        ),
      ]),
    );
  }

  Widget _textInput() {
    final q = quick[type] ?? const <String>[];
    return NCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (q.isNotEmpty)
          Wrap(
            children: q
                .map((s) => NPill(s, onTap: () {
                      setState(() {
                        text = text.isEmpty ? s : '$text, $s';
                        ctrl.text = text;
                      });
                    }))
                .toList(),
          ),
        TextField(
          controller: ctrl,
          decoration: InputDecoration(
            hintText: '내용을 적어주세요',
            hintStyle: T.sub,
            border: InputBorder.none,
            contentPadding: EdgeInsets.zero,
          ),
          style: T.bodyM,
          onChanged: (v) => setState(() => text = v),
        ),
      ]),
    );
  }

  /// 경고는 반드시 질문으로 끝난다. "검사를 받으세요"는 쓰지 않는다.
  /// 이 규칙은 컴포넌트 정의에 포함되며 예외가 없다.
  Widget _warnBox(LogEntry lw) {
    final pct = ((weight - lw.num!) / lw.num!) * 100;
    if (pct > -3) return const SizedBox();
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: NoticeBox(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(
            '지난 기록보다 ${pct.abs().toStringAsFixed(1)}% 줄었어요. '
            '다음 진료 때 물어볼 질문에 담아둘까요?',
            style: const TextStyle(
                fontFamily: T.body,
                fontWeight: FontWeight.w400,
                fontSize: 15,
                height: 1.65,
                color: T.stampInk),
          ),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(
                child: NButton('담기',
                    color: T.stamp,
                    onTap: () => setState(() => addQuestion = true))),
            const SizedBox(width: 9),
            Expanded(
                child: NButton('괜찮아요',
                    secondary: true,
                    onTap: () => setState(() => addQuestion = false))),
          ]),
          if (addQuestion)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text('저장하면 함께 담을게요', style: T.fine),
            ),
        ]),
      ),
    );
  }

  bool _same(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  /// 언제 있었던 일인지. 깜빡한 날의 기록도 제 날짜에 남아야 이어서 볼 수 있다.
  Widget _daySection() {
    final now = DateTime.now();
    final yday = now.subtract(const Duration(days: 1));
    final other = !_same(day, now) && !_same(day, yday);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('언제였나요', style: T.label),
      const SizedBox(height: 8),
      Wrap(children: [
        NPill('오늘', on: _same(day, now), onTap: () => setState(() => day = now)),
        NPill('어제',
            on: _same(day, yday), onTap: () => setState(() => day = yday)),
        NPill(other ? '${day.month}월 ${day.day}일' : '다른 날',
            on: other, onTap: () async {
          final d = await showDatePicker(
            context: context,
            initialDate: day,
            firstDate: DateTime(now.year - 5),
            lastDate: now,
          );
          if (d != null && mounted) {
            setState(() => day = DateTime(d.year, d.month, d.day, 12));
          }
        }),
      ]),
    ]);
  }

  /// 사진 첨부. 갤러리에서 고른 원본 경로를 그대로 쓰지 않고
  /// 앱 폴더로 복사한다. 원본을 지웠을 때 사진이 사라지지 않게 하기 위해서다.
  Widget _photoSection() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('사진 (선택)', style: T.label),
          const SizedBox(height: 8),
          Row(children: [
            _photoBtn(Icons.camera_alt_outlined, '촬영', true),
            const SizedBox(width: 9),
            _photoBtn(Icons.photo_library_outlined, '앨범', false),
          ]),
          if (photos.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: SizedBox(
                height: 74,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: photos.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (ctx, i) => Stack(children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.file(File(photos[i]),
                          width: 74, height: 74, fit: BoxFit.cover),
                    ),
                    Positioned(
                      top: 2,
                      right: 2,
                      child: InkWell(
                        onTap: () async {
                          await PhotoService.delete(photos[i]);
                          setState(() => photos.removeAt(i));
                        },
                        child: Container(
                          padding: const EdgeInsets.all(3),
                          decoration: const BoxDecoration(
                              color: Color(0xCC1B2559), shape: BoxShape.circle),
                          child: const Icon(Icons.close,
                              size: 12, color: Colors.white),
                        ),
                      ),
                    ),
                  ]),
                ),
              ),
            ),
        ],
      );

  Widget _photoBtn(IconData icon, String label, bool camera) => Expanded(
        child: NCard(
          onTap: () async {
            final path = await PhotoService.pick(fromCamera: camera);
            if (path != null) setState(() => photos.add(path));
          },
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(icon, size: 16, color: T.teal),
            const SizedBox(width: 7),
            Text(label,
                style: const TextStyle(
                    fontFamily: T.body, fontSize: 15, color: T.teal)),
          ]),
        ),
      );

  Widget _stepBtn(String s, VoidCallback tap) => InkWell(
        onTap: tap,
        borderRadius: BorderRadius.circular(26),
        child: Container(
          width: 52,
          height: 52,
          alignment: Alignment.center,
          decoration: BoxDecoration(
              color: T.appBg,
              shape: BoxShape.circle,
              border: Border.all(color: T.rule2)),
          child: Text(s, style: const TextStyle(fontSize: 19, color: T.teal)),
        ),
      );

  void _save() {
    final p = store.pet!;
    if (type == LogType.weight) {
      final lw = PetLogic.lastWeight(p);
      store.addLog(LogType.weight,
          num: weight, unit: 'kg', photos: photos, at: day);
      if (addQuestion && lw != null) {
        final pct = ((weight - lw.num!) / lw.num!) * 100;
        store.addQuestion(
            '최근 체중이 ${pct.abs().toStringAsFixed(1)}% 줄었는데 검사가 필요한가요?');
      }
    } else {
      store.addLog(type, text: text.trim(), photos: photos, at: day);
    }
    Navigator.pop(context);
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('기록했어요')));
  }
}

PreferredSizeWidget _bar(BuildContext context, String title) => AppBar(
      backgroundColor: T.appBg,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: T.ink, size: 24),
        onPressed: () => Navigator.pop(context),
      ),
      title: Text(title,
          style: const TextStyle(
              fontFamily: T.body,
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: T.ink)),
      centerTitle: false,
      titleSpacing: 0,
    );
