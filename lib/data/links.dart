// 앱에서 바로 열 수 있는 외부 사이트 모음.
//
// 모두 실제 운영 중인 사이트의 대표 주소다.
// NOEV 와 제휴를 맺은 곳이 아니라 "바로가기" 이며, 화면에도 그렇게 적는다.
// 주소가 바뀌면 이 파일만 고치면 된다.
//
// 세부 페이지가 아니라 대표 주소를 쓰는 이유:
//   기관 사이트는 개편 때마다 세부 경로가 바뀌어 링크가 깨지기 쉽다.

import 'package:flutter/material.dart';

class SiteLink {
  final String group;
  final String name;
  final String desc;
  final String url;
  final IconData icon;
  const SiteLink(this.group, this.name, this.desc, this.url, this.icon);
}

class LinkData {
  static const gPublic = '공공 · 공식';
  static const gShop = '쇼핑';
  static const gMap = '지도 · 길찾기';
  static const gConsumer = '소비자 보호';

  static const animalGo = 'https://www.animal.go.kr';
  static const feeSystem = 'https://www.animalclinicfee.or.kr';

  static const all = <SiteLink>[
    // ── 공공 · 공식 ──
    SiteLink(gPublic, '국가동물보호정보시스템',
        '동물등록 조회와 변경, 유실·유기동물 공고, 동물 관련 영업장 확인',
        animalGo, Icons.account_balance_outlined),
    SiteLink(gPublic, '동물병원 진료비 조사·공개 시스템',
        '우리 시·군·구의 진료비 최저·최고·평균·중간값',
        feeSystem, Icons.receipt_long_outlined),
    SiteLink(gPublic, '정부24',
        '동물등록 변경신고 같은 민원을 온라인으로 신청',
        'https://www.gov.kr', Icons.assignment_outlined),
    SiteLink(gPublic, '동물사랑배움터',
        '입양 전 교육, 반려견·반려묘 돌봄 온라인 교육 (무료)',
        'https://apms.epis.or.kr/home/main/indexMain', Icons.school_outlined),
    SiteLink(gPublic, '농림축산식품부',
        '반려동물 정책과 제도, 조사 결과 보도자료',
        'https://www.mafra.go.kr', Icons.public_outlined),
    SiteLink(gPublic, '대한수의사회',
        '수의사 단체. 동물병원과 수의 제도 안내',
        'https://www.kvma.or.kr', Icons.medical_services_outlined),

    // ── 쇼핑 ──
    SiteLink(gShop, '펫프렌즈', '반려동물 용품 전문몰',
        'https://www.pet-friends.co.kr', Icons.storefront_outlined),
    SiteLink(gShop, '쿠팡', '사료·간식·용품 검색',
        'https://www.coupang.com', Icons.shopping_bag_outlined),
    SiteLink(gShop, '네이버쇼핑', '여러 판매처의 가격 비교',
        'https://shopping.naver.com', Icons.sell_outlined),

    // ── 지도 ──
    SiteLink(gMap, '카카오맵', '병원·미용실 위치와 길찾기',
        'https://map.kakao.com', Icons.map_outlined),
    SiteLink(gMap, '네이버 지도', '영업시간과 방문자 리뷰 확인',
        'https://map.naver.com', Icons.place_outlined),

    // ── 소비자 보호 ──
    SiteLink(gConsumer, '1372 소비자상담센터',
        '진료비·분양·용품 관련 분쟁 상담',
        'https://www.1372.go.kr', Icons.support_agent_outlined),
    SiteLink(gConsumer, '한국소비자원',
        '피해구제 신청과 소비자 정보',
        'https://www.kca.go.kr', Icons.gavel_outlined),
    SiteLink(gConsumer, '금융감독원 파인',
        '보험 등 금융상품 정보를 확인하는 금융소비자 포털',
        'https://fine.fss.or.kr', Icons.shield_outlined),
  ];

  static List<String> get groups {
    final out = <String>[];
    for (final l in all) {
      if (!out.contains(l.group)) out.add(l.group);
    }
    return out;
  }

  static List<SiteLink> of(String group) =>
      all.where((l) => l.group == group).toList();
}
