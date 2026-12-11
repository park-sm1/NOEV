import 'package:flutter/material.dart';
import '../theme.dart';
import 'home.dart';
import 'my_pet.dart';
import 'hospital.dart';
import 'services.dart';
import 'more.dart';

/// 하단 탭 5개를 담는 껍데기.
///
///   홈     — 오늘 챙길 것 하나
///   내 아이 — 프로필과 건강 수첩 (진료·접종·알레르기·일정·기록)
///   병원   — 병원 찾기 · 진료비 · 병원 등록
///   서비스 — 미용 · 펫시터 · 스토어 · 보험 · 장례 · 연계 사이트
///   더보기 — 도움말과 설정
///
/// 탭마다 맡은 일이 하나씩이라, 같은 기능이 두 군데에 나오지 않는다.
class AppShell extends StatefulWidget {
  const AppShell({super.key});
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int idx = 0;

  @override
  Widget build(BuildContext context) {
    const pages = [
      HomeScreen(),
      MyPetScreen(),
      HospitalScreen(),
      ServicesScreen(),
      MoreScreen(),
    ];
    return Scaffold(
      backgroundColor: T.appBg,
      body: SafeArea(
          bottom: false, child: IndexedStack(index: idx, children: pages)),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: T.card,
          border: Border(top: BorderSide(color: T.rule)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 58,
            child: Row(
              children: [
                _tab(0, '홈', Icons.home_outlined),
                _tab(1, '내 아이', Icons.pets),
                _tab(2, '병원', Icons.local_hospital_outlined),
                _tab(3, '서비스', Icons.grid_view_outlined),
                _tab(4, '더보기', Icons.more_horiz),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _tab(int i, String label, IconData icon) {
    final on = idx == i;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => idx = i),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 21, color: on ? T.teal : T.faint),
            const SizedBox(height: 3),
            Text(label,
                style: TextStyle(
                    fontFamily: T.mono,
                    fontSize: 10.5,
                    color: on ? T.teal : T.faint,
                    fontWeight: on ? FontWeight.w500 : FontWeight.w400)),
          ],
        ),
      ),
    );
  }
}
