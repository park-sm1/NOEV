// 실제 화면을 사진으로 남긴다. shots/ 에 저장된다.
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noev/main.dart';
import 'package:noev/models.dart';
import 'package:noev/screens/log_entry.dart';
import 'package:noev/screens/medical_history.dart';
import 'package:noev/screens/more.dart';
import 'package:noev/screens/report.dart';
import 'package:noev/screens/care.dart';
import 'package:noev/screens/allergy.dart';
import 'package:noev/screens/guide.dart';
import 'package:noev/screens/legal.dart';
import 'package:noev/screens/shell.dart';
import 'package:noev/theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _fonts() async {
  Future<ByteData> f(String n) async =>
      ByteData.sublistView(await File('assets/fonts/$n').readAsBytes());
  final body = FontLoader('Noev')
    ..addFont(f('WantedSans-Regular.ttf'))
    ..addFont(f('WantedSans-SemiBold.ttf'))
    ..addFont(f('WantedSans-Bold.ttf'));
  await body.load();
  await (FontLoader('NoevDisp')..addFont(f('WantedSans-ExtraBold.ttf'))).load();
  final root = Platform.environment['FLUTTER_ROOT'];
  final icons = File(
      '$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
  if (icons.existsSync()) {
    await (FontLoader('MaterialIcons')
          ..addFont(Future.value(ByteData.sublistView(icons.readAsBytesSync()))))
        .load();
  }
}

Pet _bori() {
  final now = DateTime.now();
  DateTime ago(int d) => now.subtract(Duration(days: d, hours: 1));
  return Pet(
    id: 'p1',
    name: '보리',
    species: Species.cat,
    breedName: '코리안 숏헤어',
    breedConfidence: BreedConfidence.sure,
    birth: now.subtract(const Duration(days: 1200)),
    birthPrecision: BirthPrecision.day,
    vaxHistory: VaxHistory.known,
    sex: Sex.female,
    neutered: Tri.yes,
    vaccines: [
      VaccineRecord(
          id: 'v', at: ago(18), name: '종합백신 (FVRCP)', clinic: '다니는 병원', watchDone: true)
    ],
    tasks: [
      CareTask(id: 't1', type: CareType.checkup, name: '정기 건강검진', due: now.add(const Duration(days: 12, hours: 2))),
      CareTask(id: 't2', type: CareType.vaccine, name: '광견병 접종', due: now.add(const Duration(days: 34, hours: 2))),
    ],
    allergies: [
      AllergyRecord(id: 'a', trigger: '닭고기', kind: '식이', status: AllergyStatus.suspected, noticedAt: ago(60)),
    ],
    logs: [
      LogEntry(id: 'l1', at: ago(0), type: LogType.weight, num: 3.8, unit: 'kg'),
      LogEntry(id: 'l2', at: ago(6), type: LogType.symptom, text: '허리를 긁음'),
      LogEntry(id: 'l3', at: ago(11), type: LogType.symptom, text: '배를 핥음'),
      LogEntry(id: 'l4', at: ago(13), type: LogType.weight, num: 3.9, unit: 'kg'),
      LogEntry(id: 'l5', at: ago(15), type: LogType.symptom, text: '목을 긁음'),
      LogEntry(id: 'l6', at: ago(28), type: LogType.weight, num: 4.1, unit: 'kg'),
    ],
  );
}

Pet _kong() {
  final now = DateTime.now();
  DateTime ago(int d) => now.subtract(Duration(days: d, hours: 1));
  return Pet(
    id: 'p2',
    name: '콩이',
    species: Species.dog,
    breedName: '말티즈',
    breedConfidence: BreedConfidence.sure,
    birth: now.subtract(const Duration(days: 1900)),
    birthPrecision: BirthPrecision.day,
    vaxHistory: VaxHistory.known,
    sex: Sex.male,
    neutered: Tri.yes,
    vaccines: [
      VaccineRecord(
          id: 'v', at: ago(18), name: '종합백신 (DHPPL)', clinic: '다니는 병원', watchDone: true)
    ],
    tasks: [
      CareTask(id: 't1', type: CareType.vaccine, name: '광견병 접종', due: now.add(const Duration(days: 20, hours: 2))),
    ],
    allergies: [
      AllergyRecord(id: 'a', trigger: '닭고기', kind: '식이', status: AllergyStatus.suspected, noticedAt: ago(60)),
    ],
    logs: [
      LogEntry(id: 'l1', at: ago(0), type: LogType.food, text: '반만 먹음'),
      LogEntry(id: 'l2', at: ago(6), type: LogType.symptom, text: '허리를 긁음'),
      LogEntry(id: 'l3', at: ago(11), type: LogType.symptom, text: '배를 핥음'),
      LogEntry(id: 'l5', at: ago(15), type: LogType.symptom, text: '목 뒤를 긁음'),
      LogEntry(id: 'l4', at: ago(20), type: LogType.weight, num: 3.4, unit: 'kg'),
      LogEntry(id: 'l6', at: ago(40), type: LogType.weight, num: 3.3, unit: 'kg'),
    ],
  );
}

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await _fonts();
    Directory('shots').createSync();
  });

  final key = GlobalKey();

  Future<void> shot(WidgetTester t, String name, Widget child,
      {double w = 390, double h = 844}) async {
    t.view.physicalSize = Size(w * 2, h * 2);
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    await t.pumpWidget(RepaintBoundary(key: key, child: child));
    await t.pump(const Duration(milliseconds: 600));
    final err = t.takeException();
    await t.runAsync(() async {
      final b = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final img = await b.toImage(pixelRatio: 2);
      final d = await img.toByteData(format: ui.ImageByteFormat.png);
      File('shots/$name.png').writeAsBytesSync(d!.buffer.asUint8List());
    });
    expect(err, isNull, reason: name);
  }

  Widget wrap(Widget c) =>
      MaterialApp(debugShowCheckedModeBanner: false, theme: T.theme(), home: c);

  void seed() {
    store.pets = [_bori()];
    store.currentPetId = 'p1';
    store.loaded = true;
    store.textScale = 1.0;
  }

  testWidgets('처음 등록한 강아지', (t) async {
    store.pets = [
      Pet(id: 'd', name: '콩이', species: Species.dog, breedName: '말티즈', breedConfidence: BreedConfidence.sure)
    ];
    store.currentPetId = 'd';
    store.loaded = true;
    shellTab.value = 0;
    await shot(t, '05_dog_today', const NoevApp());
    shellTab.value = 1;
    await shot(t, '06_dog_empty', const NoevApp());
  });

  testWidgets('첫 화면', (t) async {
    store.pets = [];
    store.loaded = true;
    await shot(t, '00_onboarding', const NoevApp());
  });

  for (final (i, n) in const ['today', 'records', 'visit', 'pet'].indexed) {
    testWidgets('탭 $n', (t) async {
      seed();
      shellTab.value = i;
      await shot(t, '0${i + 1}_$n', const NoevApp());
      await shot(t, '0${i + 1}_${n}_long', const NoevApp(), h: 1500);
    });
  }

  testWidgets('좁고 글자가 큰 휴대폰', (t) async {
    seed();
    store.textScale = 1.2;
    for (var i = 0; i < 4; i++) {
      shellTab.value = i;
      await shot(t, '1${i}_small_big', const NoevApp(), w: 340, h: 720);
    }
    store.textScale = 1.0;
  });

  testWidgets('진료실에서 크게 보기', (t) async {
    seed();
    store.addQuestion('긁는 게 접종과 관련이 있을까요?');
    shellTab.value = 2;
    await t.pumpWidget(const NoevApp());
    await t.pump();
    await t.tap(find.text('진료실에서 크게 보기'));
    await t.pumpAndSettle();
    final ctx = t.element(find.bySemanticsLabel('닫기').first);
    final page = ctx.findAncestorWidgetOfExactType<Scaffold>()!;
    await shot(t, '20_bigview', wrap(page), h: 1100);
  });

  // 홈페이지에 그대로 쓰는 사진
  testWidgets('홈페이지용', (t) async {
    seed();
    shellTab.value = 0;
    await shot(t, '40_today', const NoevApp());
    shellTab.value = 1;
    await shot(t, '41_records', const NoevApp());
    store.addQuestion('긁는 게 접종과 관련이 있을까요?');
    store.addQuestion('체중이 줄었는데 어떤 검사가 필요한가요?');
    await shot(t, '42_bigview', wrap(const BigView()));
    await shot(t, '43_guide',
        wrap(const SubPage(title: '품종 가이드', child: GuideScreen())));
  });

  testWidgets('홈페이지용 강아지', (t) async {
    store.pets = [_kong()];
    store.currentPetId = 'p2';
    store.loaded = true;
    shellTab.value = 1;
    await shot(t, '51_dog_records', const NoevApp());
    store.addQuestion('긁는 게 접종과 관련이 있을까요?');
    store.addQuestion('밥을 반만 먹는데 어떤 검사가 필요한가요?');
    await shot(t, '52_dog_bigview', wrap(const BigView()));
    await shot(t, '53_dog_guide',
        wrap(const SubPage(title: '품종 가이드', child: GuideScreen())));
  });

  final subs = <String, Widget Function()>{
    '21_log_symptom': () => const LogEntryScreen(initial: LogType.symptom),
    '22_log_weight': () => const LogEntryScreen(initial: LogType.weight),
    '23_history': () => const MedicalHistoryScreen(),
    '24_care': () => const CareScreen(),
    '25_allergy': () => const AllergyScreen(),
    '26_guide': () => const SubPage(title: '품종 가이드', child: GuideScreen()),
    '27_settings': () => const SubPage(title: '설정', child: MoreScreen()),
    '28_privacy': () => const LegalScreen(doc: LegalDoc.privacy),
  };
  for (final e in subs.entries) {
    testWidgets(e.key, (t) async {
      seed();
      await shot(t, e.key, wrap(e.value()), h: 1100);
    });
  }
}
