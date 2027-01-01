import 'package:flutter/material.dart';
import '../theme.dart';

/// 이용 안내와 개인정보 안내.
///
/// 지금 시험판이 실제로 하는 일만 적는다. 서버, 계정, 위치 검색, 후기, 제휴를
/// 열 때는 사업자 정보를 채운 정식 약관과 처리방침으로 바꾸고 법률 검토를 받는다.
enum LegalDoc { terms, privacy }

class LegalScreen extends StatelessWidget {
  final LegalDoc doc;
  const LegalScreen({super.key, required this.doc});

  static const _terms = [
    (
      '진단을 대신하지 않아요',
      'NOEV는 반려동물의 기록을 정리하고 예방 관리 일정을 알려주는 도구입니다. 병을 진단하거나 치료하지 않습니다. 아이가 아파 보이면 수의사에게 진료를 받으세요.'
    ),
    (
      '품종 정보는 일반적인 경향이에요',
      '품종 가이드는 그 품종에서 자주 보고되는 질환을 정리한 것이며, 우리 아이가 그 병에 걸렸거나 걸린다는 뜻이 아닙니다. 아직 수의사 감수를 받지 않은 자료입니다.'
    ),
    (
      '이어진 기록은 원인을 뜻하지 않아요',
      '접종 뒤에 비슷한 증상이 두 번 넘게 기록되면 알려드립니다. 날짜가 이어졌다는 사실만 보여주는 것이고, 관련이 있는지는 수의사가 판단합니다.'
    ),
    ('시험판이에요', '개인이 만들고 있는 시험판입니다. 기능이 바뀌거나 오류가 있을 수 있으니, 중요한 기록은 설정의 내보내기로 따로 보관해 주세요.'),
  ];

  static const _privacy = [
    (
      '기록은 이 휴대폰에만 있어요',
      '회원가입이 없고 서버도 없습니다. 아이 정보, 건강 기록, 사진은 모두 이 휴대폰 안에만 저장되며 NOEV를 만든 사람도 볼 수 없습니다.'
    ),
    (
      '밖으로 나가는 경우',
      '진료 준비의 글로 보내기나 설정의 내보내기를 직접 눌렀을 때, 고른 상대에게만 전달됩니다.'
    ),
    (
      '쓰는 권한',
      '사진을 붙일 때 카메라와 앨범, 일정을 알려드릴 때 알림을 씁니다. 허용하지 않아도 나머지 기능은 그대로 쓸 수 있습니다.'
    ),
    (
      '지우면 되살릴 수 없어요',
      '앱을 지우거나 휴대폰을 바꾸면 기록도 사라집니다. 설정의 모든 기록 지우기를 누르면 기록과 사진이 이 휴대폰에서 삭제됩니다.'
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final t = doc == LegalDoc.terms;
    return SubPage(
      title: t ? '이용 안내' : '개인정보 안내',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
        children: [
          for (final s in t ? _terms : _privacy) ...[
            const SizedBox(height: 24),
            KoText(s.$1, style: T.h3),
            const SizedBox(height: 6),
            KoText(s.$2, style: T.bodyM),
          ],
        ],
      ),
    );
  }
}
