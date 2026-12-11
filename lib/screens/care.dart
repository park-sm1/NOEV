import 'package:flutter/material.dart';
import '../main.dart';
import '../models.dart';
import '../theme.dart';

class CareScreen extends StatelessWidget {
  const CareScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final p = store.pet!;
        final open = p.tasks.where((t) => !t.done).toList()
          ..sort((a, b) => (a.due ?? DateTime(2100))
              .compareTo(b.due ?? DateTime(2100)));
        final done = p.tasks.where((t) => t.done).toList();

        return Scaffold(
          backgroundColor: T.appBg,
          appBar: AppBar(
            backgroundColor: T.appBg,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            scrolledUnderElevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: T.soft, size: 20),
              onPressed: () => Navigator.pop(context),
            ),
            title: const Text('케어 일정',
                style: TextStyle(
                    fontFamily: T.body,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w500,
                    color: T.ink)),
            titleSpacing: 0,
            actions: [
              TextButton(
                onPressed: () => _addSheet(context),
                child: Text('＋ 추가', style: T.label.copyWith(color: T.teal)),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(18, 4, 18, 28),
            children: [
              // 이력을 모르면 앱이 재접종 여부를 판단하지 않는다.
              if (p.vaxHistory == VaxHistory.unknown)
                NoticeBox(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          '접종 이력 미상\n지난 접종 기록이 없어요. 다시 맞아야 하는지는 아이 상태를 본 수의사만 '
                          '판단할 수 있어서, NOEV는 시기를 계산하지 않고 그대로 두었어요.',
                          style: TextStyle(
                              fontFamily: T.body,
                              fontWeight: FontWeight.w300,
                              fontSize: 12.5,
                              height: 1.65,
                              color: T.stampInk),
                        ),
                        const SizedBox(height: 10),
                        NButton('이력을 알고 있어요',
                            color: T.stamp,
                            onTap: () => store.setVaxHistory(VaxHistory.known)),
                      ]),
                ),
              if (open.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text('예정', style: T.label),
                const SizedBox(height: 8),
                ...open.map((t) {
                  final d = t.due == null
                      ? null
                      : t.due!.difference(DateTime.now()).inDays;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: T.cardGap),
                    child: NCard(
                      child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(t.name,
                                        style: const TextStyle(
                                            fontFamily: T.body,
                                            fontSize: 14,
                                            color: T.ink)),
                                    if (t.due != null)
                                      Text(
                                          '${t.due!.year}.${t.due!.month}.${t.due!.day}',
                                          style: T.sub),
                                  ]),
                            ),
                            Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  if (d != null)
                                    Text(d < 0 ? '${-d}일 지남' : 'D-$d',
                                        style: T.label.copyWith(
                                            color: d < 0 ? T.stamp : T.faint)),
                                  InkWell(
                                    onTap: () => store.completeTask(t.id),
                                    child: Padding(
                                      padding: const EdgeInsets.only(top: 4),
                                      child: Text('완료',
                                          style:
                                              T.label.copyWith(color: T.teal)),
                                    ),
                                  ),
                                ]),
                          ]),
                    ),
                  );
                }),
              ] else
                Padding(
                  padding: const EdgeInsets.only(top: 40),
                  child: Center(
                    child: Text(
                        p.vaxHistory == VaxHistory.unknown
                            ? '접종 이력을 알려주시면 일정을 만들어 드려요.'
                            : '예정된 일정이 없어요.',
                        textAlign: TextAlign.center,
                        style: T.sub),
                  ),
                ),
              if (done.isNotEmpty) ...[
                const SizedBox(height: 20),
                Text('완료', style: T.label),
                const SizedBox(height: 8),
                ...done.map((t) => Padding(
                      padding: const EdgeInsets.only(bottom: T.cardGap),
                      child: NCard(
                        child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(t.name,
                                  style: const TextStyle(
                                      fontFamily: T.body,
                                      fontSize: 14,
                                      color: T.soft)),
                              Text('${t.doneAt!.month}.${t.doneAt!.day}',
                                  style: T.label),
                            ]),
                      ),
                    )),
              ],
              const SizedBox(height: 14),
              const Text('접종 시기는 아이의 건강 상태에 따라 달라질 수 있어요. 실제 일정은 수의사와 정해 주세요.',
                  style: T.fine),
            ],
          ),
        );
      },
    );
  }

  void _addSheet(BuildContext context) {
    final c = TextEditingController();
    DateTime? due;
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
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('일정 추가', style: T.h2),
            const SizedBox(height: 14),
            TextField(
              controller: c,
              autofocus: true,
              style: T.bodyM,
              decoration: InputDecoration(
                hintText: '예: 종합백신 추가 접종',
                hintStyle: T.sub,
                filled: true,
                fillColor: T.card,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(T.radiusBtn),
                    borderSide: const BorderSide(color: T.rule2)),
              ),
            ),
            const SizedBox(height: 9),
            NButton(
                due == null ? '날짜 고르기' : '${due!.year}.${due!.month}.${due!.day}',
                secondary: true, onTap: () async {
              final d = await showDatePicker(
                context: ctx,
                initialDate: DateTime.now(),
                firstDate: DateTime.now().subtract(const Duration(days: 365)),
                lastDate: DateTime.now().add(const Duration(days: 365 * 3)),
              );
              if (d != null) setSheet(() => due = d);
            }),
            const SizedBox(height: 12),
            NButton('추가', onTap: () {
              if (c.text.trim().isEmpty) return;
              store.addTask(c.text.trim(), due);
              Navigator.pop(ctx);
            }),
          ]),
        ),
      ),
    );
  }
}
