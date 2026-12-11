import 'package:flutter/material.dart';
import '../main.dart';
import '../models.dart';
import '../theme.dart';

/// 동물병원 등록 (수의사·병원 관계자용)
///
/// 병원 제휴는 아직 준비 단계다. 그래서 이 화면은 두 가지만 한다.
///   1. 등록하면 무엇이 달라지는지, 어떤 확인을 거치는지 알려준다.
///   2. 신청서를 받아 기기에 보관한다. 접수 창구가 열리면 그대로 제출한다.
///
/// 신청서를 냈다고 해서 병원 목록에 "등록 병원"으로 바로 표시하지 않는다.
/// 면허 확인 없이 표시하면 보호자가 확인되지 않은 정보를 믿게 된다.
class ClinicRegisterBody extends StatelessWidget {
  const ClinicRegisterBody({super.key});

  static const steps = [
    ['신청서 작성', '병원과 수의사 정보를 적어요. 5분 정도 걸립니다.'],
    ['면허 확인', '수의사 면허와 병원 개설 여부를 확인합니다.'],
    ['병원 정보 공개', '확인이 끝나면 소개·진료 분야·진료 시간이 보호자에게 보여요.'],
  ];

  static const benefits = [
    ['병원 소개를 직접 관리', '주 진료 분야, 진료 시간, 보유 장비를 병원이 직접 적고 고칩니다.'],
    ['후기에 답글', '보호자 후기에 병원 이름으로 답할 수 있어요.'],
    ['진료 준비 카드 받기', '보호자가 정리한 증상·접종·알레르기 기록을 진료 전에 볼 수 있어요.'],
  ];

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final apps = store.clinicApps;
        return ListView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
          children: [
            const Text('수의사 선생님이신가요', style: T.h2),
            const SizedBox(height: 6),
            const Text(
                '병원을 NOEV에 등록하면 근처 보호자에게 병원 소개와 진료 분야, '
                '진료 시간을 직접 알릴 수 있어요.',
                style: T.bodyS),

            const SizedBox(height: 14),
            const InfoBox(
              child: Text(
                  '병원 제휴는 지금 준비하고 있어요\n'
                  '신청서는 미리 작성해 둘 수 있습니다. 작성한 내용은 이 기기에 보관되고, '
                  '접수가 열리면 같은 내용으로 바로 제출할 수 있어요. 아직 외부로 전송되지 않습니다.',
                  style: TextStyle(
                      fontFamily: T.body,
                      fontSize: 13,
                      height: 1.7,
                      color: T.deep)),
            ),

            const SizedBox(height: 16),
            NButton('병원 등록 신청서 작성',
                onTap: () => openPage(context, const ClinicRegisterForm())),

            if (apps.isNotEmpty) ...[
              const SectionLabel('작성한 신청서'),
              ...apps.map((a) => Padding(
                    padding: const EdgeInsets.only(bottom: T.cardGap),
                    child: NCard(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(children: [
                              Expanded(
                                child: Text(a.clinicName,
                                    style: const TextStyle(
                                        fontFamily: T.body,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w500,
                                        color: T.ink)),
                              ),
                              Text(_status(a.status),
                                  style: T.label.copyWith(color: T.gold)),
                            ]),
                            const SizedBox(height: 4),
                            Text('${a.vetName} 수의사 · ${a.phone}', style: T.sub),
                            Text(a.address, style: T.sub),
                            if (a.fields.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Wrap(
                                  children:
                                      a.fields.map((f) => NTag(f)).toList()),
                            ],
                            const SizedBox(height: 6),
                            Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                      '${a.at.year}.${a.at.month}.${a.at.day} 작성',
                                      style: T.fine),
                                  InkWell(
                                    onTap: () => _confirmRemove(context, a),
                                    child: const Padding(
                                      padding: EdgeInsets.all(4),
                                      child: Text('신청 취소', style: T.fine),
                                    ),
                                  ),
                                ]),
                          ]),
                    ),
                  )),
            ],

            const SectionLabel('등록 절차'),
            NCard(
              child: Column(
                children: [
                  for (var i = 0; i < steps.length; i++)
                    Padding(
                      padding: EdgeInsets.only(
                          bottom: i == steps.length - 1 ? 0 : 12),
                      child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 22,
                              height: 22,
                              alignment: Alignment.center,
                              decoration: const BoxDecoration(
                                  color: T.wash, shape: BoxShape.circle),
                              child: Text('${i + 1}',
                                  style: const TextStyle(
                                      fontFamily: T.mono,
                                      fontSize: 11,
                                      color: T.deep)),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(steps[i][0],
                                        style: const TextStyle(
                                            fontFamily: T.body,
                                            fontSize: 14.5,
                                            color: T.ink)),
                                    Text(steps[i][1], style: T.sub),
                                  ]),
                            ),
                          ]),
                    ),
                ],
              ),
            ),

            const SectionLabel('등록하면 할 수 있는 것'),
            ...benefits.map((b) => Padding(
                  padding: const EdgeInsets.only(bottom: T.cardGap),
                  child: NCard(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(b[0],
                              style: const TextStyle(
                                  fontFamily: T.body,
                                  fontSize: 14.5,
                                  color: T.ink)),
                          const SizedBox(height: 2),
                          Text(b[1], style: T.sub),
                        ]),
                  ),
                )),

            const SectionLabel('NOEV가 지키는 것'),
            const NCard(
              dashed: true,
              child: Text(
                  '· 면허 확인을 마친 병원만 "등록 병원"으로 표시합니다.\n'
                  '· 국내에 법으로 정한 수의 전문의 제도가 없어 "전문의"라는 말 대신 "주 진료 분야"로 적습니다.\n'
                  '· 돈을 낸 병원을 목록 위로 올리지 않습니다. 정렬은 거리와 보호자가 고른 조건으로만 합니다.\n'
                  '· 후기는 이용 경험만 다루고, 진단과 치료가 옳았는지는 평가하지 않습니다.',
                  style: T.sub),
            ),
          ],
        );
      },
    );
  }

  static String _status(ClinicAppStatus s) => switch (s) {
        ClinicAppStatus.pending => '접수 대기',
        ClinicAppStatus.submitted => '확인 중',
        ClinicAppStatus.verified => '등록 완료',
      };

  void _confirmRemove(BuildContext context, ClinicApplication a) {
    showModalBottomSheet(
      context: context,
      backgroundColor: T.appBg,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(18),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('신청을 취소할까요', style: T.h2),
          const SizedBox(height: 10),
          Text('${a.clinicName} 신청서가 이 기기에서 지워져요.',
              style: T.bodyS, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          NButton('취소할게요', color: T.soft, onTap: () {
            store.removeClinicApp(a.id);
            Navigator.pop(ctx);
          }),
          const SizedBox(height: 9),
          NButton('닫기', secondary: true, onTap: () => Navigator.pop(ctx)),
        ]),
      ),
    );
  }
}

/// 병원 등록 신청서 작성 화면
class ClinicRegisterForm extends StatefulWidget {
  const ClinicRegisterForm({super.key});
  @override
  State<ClinicRegisterForm> createState() => _ClinicRegisterFormState();
}

class _ClinicRegisterFormState extends State<ClinicRegisterForm> {
  final clinic = TextEditingController();
  final vet = TextEditingController();
  final license = TextEditingController();
  final phone = TextEditingController();
  final address = TextEditingController();
  final hours = TextEditingController();
  final intro = TextEditingController();
  final Set<String> fields = {};
  bool agree = false;
  String? error;

  static const fieldOptions = [
    '일반 진료', '내과', '외과', '정형외과', '피부과', '치과',
    '안과', '영상진단', '고양이 진료', '특수동물', '응급 · 야간', '재활',
  ];

  @override
  void dispose() {
    for (final c in [clinic, vet, license, phone, address, hours, intro]) {
      c.dispose();
    }
    super.dispose();
  }

  void _submit() {
    String? miss;
    if (clinic.text.trim().isEmpty) {
      miss = '병원 이름';
    } else if (vet.text.trim().isEmpty) {
      miss = '수의사 이름';
    } else if (license.text.trim().isEmpty) {
      miss = '수의사 면허번호';
    } else if (phone.text.trim().length < 8) {
      miss = '병원 전화번호';
    } else if (address.text.trim().isEmpty) {
      miss = '병원 주소';
    }
    if (miss != null) {
      setState(() => error = '$miss을(를) 적어 주세요.');
      return;
    }
    if (!agree) {
      setState(() => error = '아래 확인 항목에 동의해 주세요.');
      return;
    }
    store.addClinicApp(ClinicApplication(
      id: store.uid(),
      clinicName: clinic.text.trim(),
      vetName: vet.text.trim(),
      licenseNo: license.text.trim(),
      phone: phone.text.trim(),
      address: address.text.trim(),
      fields: fields.toList(),
      hours: hours.text.trim().isEmpty ? null : hours.text.trim(),
      intro: intro.text.trim().isEmpty ? null : intro.text.trim(),
      at: DateTime.now(),
    ));
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('신청서를 보관했어요. 접수가 열리면 이 화면에서 제출할 수 있어요.'),
        duration: Duration(seconds: 3)));
  }

  @override
  Widget build(BuildContext context) {
    return SubPage(
      title: '병원 등록 신청',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 4, 18, 28),
        children: [
          const Text('별표(*)가 있는 칸은 꼭 적어 주세요.', style: T.fine),

          const SectionLabel('병원', top: 14),
          _field('병원 이름 *', clinic, '예: 노에브동물병원'),
          _field('전화번호 *', phone, '예: 051-000-0000',
              type: TextInputType.phone),
          _field('주소 *', address, '도로명 주소'),
          _field('진료 시간', hours, '예: 평일 9~19시 · 토 9~14시 · 일 휴진'),

          const SectionLabel('수의사'),
          _field('이름 *', vet, '대표 수의사 이름'),
          _field('수의사 면허번호 *', license, '면허증에 적힌 번호',
              type: TextInputType.number),
          const Text('면허번호는 본인 확인에만 쓰고 보호자에게 보여주지 않아요.', style: T.fine),

          const SectionLabel('주 진료 분야'),
          Wrap(
            children: fieldOptions
                .map((f) => NPill(f,
                    on: fields.contains(f),
                    onTap: () => setState(() {
                          fields.contains(f)
                              ? fields.remove(f)
                              : fields.add(f);
                        })))
                .toList(),
          ),
          const Text('여러 개를 고를 수 있어요. 병원이 주로 보는 진료를 골라 주세요.', style: T.fine),

          const SectionLabel('병원 소개'),
          TextField(
            controller: intro,
            maxLines: 4,
            maxLength: 300,
            style: T.bodyM,
            decoration: nInput('보호자에게 전하고 싶은 말, 보유 장비, 주차 안내 등'),
          ),

          const SizedBox(height: 8),
          NCard(
            selected: agree,
            onTap: () => setState(() => agree = !agree),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(agree ? Icons.check_circle : Icons.circle_outlined,
                  size: 20, color: agree ? T.teal : T.faint),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                    '적은 내용이 사실이고, 등록을 위해 수의사 면허와 병원 개설 여부를 확인하는 데 동의합니다.',
                    style: T.bodyS),
              ),
            ]),
          ),

          if (error != null) ...[
            const SizedBox(height: 10),
            Text(error!,
                style: const TextStyle(
                    fontFamily: T.body, fontSize: 13, color: T.stamp)),
          ],

          const SizedBox(height: 16),
          NButton('신청서 보관하기', onTap: _submit),
          const SizedBox(height: 8),
          const Text(
              '병원 제휴 접수는 준비 중이에요. 지금은 신청서가 이 기기에만 보관되고 외부로 전송되지 않습니다.',
              style: T.fine),
        ],
      ),
    );
  }

  Widget _field(String label, TextEditingController c, String hint,
          {TextInputType? type}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: T.sub),
          const SizedBox(height: 5),
          TextField(
            controller: c,
            keyboardType: type,
            style: T.bodyM,
            decoration: nInput(hint),
          ),
        ]),
      );
}
