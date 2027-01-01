import 'package:flutter_test/flutter_test.dart';
import 'package:noev/logic/cards.dart';
import 'package:noev/models.dart';

Pet _pet(DateTime vax, List<(int, String)> sym) => Pet(
      id: 'p',
      name: '보리',
      species: Species.cat,
      vaccines: [
        VaccineRecord(
            id: 'v', at: vax, name: '종합백신 (FVRCP)', clinic: '병원', watchDone: true)
      ],
      logs: [
        for (final (d, t) in sym)
          LogEntry(
              id: '$d$t',
              at: vax.add(Duration(days: d)),
              type: LogType.symptom,
              text: t)
      ],
    );

void main() {
  final now = DateTime(2026, 11, 20, 12);
  final vax = DateTime(2026, 11, 2, 10);

  test('접종 뒤 비슷한 증상이 두 번 이상이면 이어서 본다', () {
    final r = PetLogic.linkedPattern(
        _pet(vax, [(3, '목을 긁음'), (7, '배를 핥음'), (12, '허리를 긁음')]),
        now: now)!;
    expect(r.kind, '가려움');
    expect(r.logs.length, 3);
    expect(r.firstDay, 3);
    expect(r.question, contains('관련이 있을까요'));
  });

  test('한 번뿐이거나 서로 다른 증상이면 묶지 않는다', () {
    expect(PetLogic.linkedPattern(_pet(vax, [(3, '목을 긁음')]), now: now), isNull);
    expect(
        PetLogic.linkedPattern(_pet(vax, [(3, '목을 긁음'), (5, '구토')]), now: now),
        isNull);
  });

  test('접종 전 증상과 오래된 접종은 보지 않는다', () {
    expect(
        PetLogic.linkedPattern(_pet(vax, [(-4, '목을 긁음'), (-2, '배를 핥음')]),
            now: now),
        isNull);
    expect(
        PetLogic.linkedPattern(_pet(vax, [(3, '목을 긁음'), (7, '배를 핥음')]),
            now: DateTime(2027, 3, 1)),
        isNull);
  });

  test('질문에 담으면 같은 카드를 다시 띄우지 않는다', () {
    final t = DateTime.now();
    final p = _pet(t.subtract(const Duration(days: 20)),
        [(3, '목을 긁음'), (7, '배를 핥음')]);
    final c = PetLogic.buildCards(p, {}).first;
    expect(c.type, startsWith('linked'));
    p.questions.add(Question(id: 'q', text: c.payload!, at: t));
    expect(PetLogic.buildCards(p, {}).any((x) => x.type.startsWith('linked')),
        isFalse);
  });
}
