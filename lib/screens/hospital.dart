import 'package:flutter/material.dart';
import '../theme.dart';
import 'clinic.dart';
import 'clinic_register.dart';
import 'fees.dart';

/// 병원 탭.
///
/// 병원에 관한 세 가지를 한곳에 모으되 서로 섞이지 않게 나눈다.
///   병원 찾기 — 지금 갈 곳
///   진료비   — 얼마쯤 드는지 (정부 조사값만)
///   병원 등록 — 수의사·병원 관계자용
///
/// 진료비를 병원 찾기 안에 넣지 않은 이유:
/// 병원 목록 옆에 평균값을 붙이면 "이 병원 가격"으로 읽힌다.
/// 조사값은 전국 통계이므로 화면을 따로 둔다.
class HospitalScreen extends StatefulWidget {
  const HospitalScreen({super.key});
  @override
  State<HospitalScreen> createState() => _HospitalScreenState();
}

class _HospitalScreenState extends State<HospitalScreen> {
  int seg = 0;
  static const labels = ['병원 찾기', '진료비', '병원 등록'];

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 6),
        child: Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
              color: T.wash, borderRadius: BorderRadius.circular(T.radiusBtn)),
          child: Row(children: [
            for (var i = 0; i < labels.length; i++)
              Expanded(
                child: InkWell(
                  onTap: () => setState(() => seg = i),
                  borderRadius: BorderRadius.circular(6),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: seg == i ? T.card : Colors.transparent,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(labels[i],
                        style: TextStyle(
                            fontFamily: T.body,
                            fontSize: 13.5,
                            fontWeight:
                                seg == i ? FontWeight.w500 : FontWeight.w400,
                            color: seg == i ? T.deep : T.soft)),
                  ),
                ),
              ),
          ]),
        ),
      ),
      // 탭을 오가도 병원 목록과 고른 진료비 항목이 유지되게 한다.
      Expanded(
        child: IndexedStack(index: seg, children: const [
          ClinicScreen(),
          FeesBody(),
          ClinicRegisterBody(),
        ]),
      ),
    ]);
  }
}
