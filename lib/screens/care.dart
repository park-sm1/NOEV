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
              icon: const Icon(Icons.arrow_back, color: T.ink, size: 24),
              onPressed: () => Navigator.pop(context),
            ),
            title: const KoText('케어 일정',
                style: TextStyle(
                    fontFamily: T.body,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: T.ink)),
            titleSpacing: 0,
            actions: [
              TextButton(
                onPressed: () => _addSheet(context),
                child: KoText('추가', style: T.label.copyWith(color: T.teal)),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
            children: [
              // 이력을 모르면 앱이 재접종 여부를 판단하지 않는다.
              if (p.vaxHistory == VaxHistory.unknown)
                NoticeBox(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const KoText(
                          '접종 이력 미상\n지난 접종 기록이 없어요. 다시 맞아야 하는지는 아이 상태를 본 수의사만 '
                          '판단할 수 있어서, NOEV는 시기를 계산하지 않고 그대로 두었어요.',
                          style: TextStyle(
                              fontFamily: T.body,
                              fontWeight: FontWeight.w400,
                              fontSize: 15,
                              height: 1.65,
                              color: T.stampInk),
                        ),
                        const SizedBox(height: 10),
                        NButton('이력을 알고 있어요',
                            onTap: () => store.setVaxHistory(VaxHistory.known)),
                      ]),
                ),
              if (open.isNotEmpty) ...[
                const SizedBox(height: 16),
                KoText('예정', style: T.label),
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
                                    KoText(t.name,
                                        style: const TextStyle(
                                            fontFamily: T.body,
                                            fontSize: 16,
                                            color: T.ink)),
                                    if (t.due != null)
                                      KoText(
                                          '${t.due!.year}.${t.due!.month}.${t.due!.day}',
                                          style: T.sub),
                                  ]),
                            ),
                            Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  if (d != null)
                                    KoText(d < 0 ? '${-d}일 지남' : (d == 0 ? '곧' : '$d일 뒤'),
                                        style: T.label.copyWith(
                                            color: d < 0 ? T.stamp : T.faint)),
                                  InkWell(
                                    onTap: () => store.completeTask(t.id),
                                    child: Padding(
                                      padding: const EdgeInsets.fromLTRB(16, 10, 0, 6),
                                      child: KoText('다 했어요',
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
                    child: KoText(
                        p.vaxHistory == VaxHistory.unknown
                            ? '접종 이력을 알려주시면 일정을 만들어 드려요.'
                            : '예정된 일정이 없어요.',
                        textAlign: TextAlign.center,
                        style: T.sub),
                  ),
                ),
              if (done.isNotEmpty) ...[
                const SizedBox(height: 20),
                KoText('완료', style: T.label),
                const SizedBox(height: 8),
                ...done.map((t) => Padding(
                      padding: const EdgeInsets.only(bottom: T.cardGap),
                      child: NCard(
                        child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              KoText(t.name,
                                  style: const TextStyle(
                                      fontFamily: T.body,
                                      fontSize: 16,
                                      color: T.soft)),
                              KoText('${t.doneAt!.month}.${t.doneAt!.day}',
                                  style: T.label),
                            ]),
                      ),
                    )),
              ],
              const SizedBox(height: 14),
              const KoText('접종 시기는 아이의 건강 상태에 따라 달라질 수 있어요. 실제 일정은 수의사와 정해 주세요.',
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
            const KoText('일정 추가', style: T.h2),
            const SizedBox(height: 14),
            TextField(
              controller: c,
              autofocus: true,
              style: T.bodyM,
              decoration: InputDecoration(
                hintText: '예: 종합백신 추가 접종',
                hintStyle: T.sub,
                filled: true,
                fillColor: T.appBg,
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
