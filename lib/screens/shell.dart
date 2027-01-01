import 'package:flutter/material.dart';
import '../theme.dart';
import 'home.dart';
import 'my_pet.dart';
import 'records.dart';
import 'report.dart';

/// 지금 열려 있는 탭. 홈 카드에서 다른 탭으로 보낼 때 쓴다.
final shellTab = ValueNotifier<int>(0);

/// 하단 탭 4개.
///
///   오늘     — 지금 챙길 것 하나와 한 줄 기록
///   기록     — 날짜순으로 이어 본 기록, 체중 변화
///   진료 준비 — 병원에 보여줄 한 장과 물어볼 것
///   내 아이  — 프로필, 접종·일정, 알레르기, 품종 가이드, 설정
class AppShell extends StatelessWidget {
  const AppShell({super.key});

  static const _tabs = [
    ('오늘', Icons.today_outlined),
    ('기록', Icons.timeline),
    ('진료 준비', Icons.assignment_outlined),
    ('내 아이', Icons.account_circle_outlined),
  ];

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
        valueListenable: shellTab,
        builder: (context, idx, _) => Scaffold(
          backgroundColor: T.appBg,
          body: SafeArea(
              bottom: false,
              child: IndexedStack(index: idx, children: const [
                HomeScreen(),
                RecordsScreen(),
                ReportScreen(),
                MyPetScreen(),
              ])),
          bottomNavigationBar: Container(
            decoration: const BoxDecoration(
              color: T.appBg,
              border: Border(top: BorderSide(color: T.rule)),
            ),
            child: SafeArea(
              top: false,
              child: SizedBox(
                height: 66,
                child: Row(children: [
                  for (var i = 0; i < _tabs.length; i++)
                    Expanded(child: _tab(i, idx == i)),
                ]),
              ),
            ),
          ),
        ),
      );

  Widget _tab(int i, bool on) => Semantics(
        selected: on,
        button: true,
        child: InkWell(
          onTap: () => shellTab.value = i,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
                decoration: BoxDecoration(
                    color: on ? T.yellow : Colors.transparent,
                    borderRadius: BorderRadius.circular(10)),
                child: Icon(_tabs[i].$2, size: 22, color: on ? T.ink : T.faint),
              ),
              const SizedBox(height: 3),
              Text(_tabs[i].$1,
                  style: TextStyle(
                      fontFamily: T.body,
                      fontSize: 13,
                      color: on ? T.ink : T.faint,
                      fontWeight: on ? FontWeight.w700 : FontWeight.w500)),
            ],
          ),
        ),
      );
}
