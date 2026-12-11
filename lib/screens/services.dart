import 'package:flutter/material.dart';
import '../theme.dart';
import '../data/links.dart';
import '../main.dart';
import '../models.dart';
import 'allergy.dart';
import 'dog_park.dart';
import 'walk.dart';
import 'farewell.dart';
import 'grooming.dart';
import 'insurance.dart';
import 'links.dart';
import 'shop_home.dart';
import 'sitter.dart';

/// 서비스 탭.
///
/// 병원 밖에서 필요한 것을 성격별로 묶는다.
///   동네  — 산책 친구, 반려견 놀이터 (강아지만)
///   돌봄  — 미용실, 펫시터
///   쇼핑  — 스토어, 알레르기에 맞춰 고르기
///   대비  — 보험, 작별 안내
///   연계 사이트 — 공공기관과 판매처 바로가기
class ServicesScreen extends StatelessWidget {
  const ServicesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Widget pair(Widget a, Widget b) => Padding(
          padding: const EdgeInsets.only(bottom: T.cardGap),
          child: IntrinsicHeight(
            child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: a),
                  const SizedBox(width: T.cardGap),
                  Expanded(child: b),
                ]),
          ),
        );

    final publicLinks = LinkData.of(LinkData.gPublic).take(3).toList();

    // 강아지를 새로 등록하면 '동네' 묶음이 바로 나타나도록 store 변화를 듣는다.
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) => ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
      children: [
        const Text('서비스', style: T.h2),
        const SizedBox(height: 4),
        const Text('병원 밖에서 필요한 것들을 모았어요', style: T.sub),

        // 산책 모임은 강아지 보호자에게만 보여준다.
        if (store.pets.any((x) => x.species == Species.dog)) ...[
          const SectionLabel('동네', top: 18),
          pair(
            SquareTile(
                icon: Icons.directions_walk,
                title: '산책 친구',
                sub: '동네에서 같이 걸을 친구 찾기',
                onTap: () => openPage(context, const WalkScreen())),
            SquareTile(
                icon: Icons.park_outlined,
                title: '반려견 놀이터',
                sub: '목줄 풀고 뛰어놀 곳',
                onTap: () => openPage(context, const DogParkScreen())),
          ),
        ],

        const SectionLabel('돌봄'),
        pair(
          SquareTile(
              icon: Icons.content_cut_outlined,
              title: '미용실',
              sub: '근처 미용실과 고를 때 볼 것',
              onTap: () => openPage(context, const GroomingScreen())),
          SquareTile(
              icon: Icons.volunteer_activism_outlined,
              title: '펫시터',
              sub: '집을 비울 때 돌봐줄 사람',
              onTap: () => openPage(context, const SitterScreen())),
        ),

        const SectionLabel('쇼핑'),
        pair(
          SquareTile(
              icon: Icons.storefront_outlined,
              title: '스토어',
              sub: '사료 · 간식 · 의류 · 용품',
              onTap: () => openPage(context, const ShopHomeScreen())),
          SquareTile(
              icon: Icons.healing_outlined,
              title: '알레르기 맞춤',
              sub: '조심할 재료를 빼고 고르기',
              onTap: () => openPage(context, const AllergyScreen())),
        ),

        const SectionLabel('대비'),
        pair(
          SquareTile(
              icon: Icons.shield_outlined,
              title: '보험',
              sub: '가입 전에 확인할 것들',
              onTap: () => openPage(context, const InsuranceScreen())),
          SquareTile(
              icon: Icons.spa_outlined,
              title: '작별 안내',
              sub: '장례 절차와 장묘업체 찾기',
              onTap: () => openPage(context, const FarewellScreen())),
        ),

        SectionLabel('연계 사이트',
            action: '전체 보기',
            onAction: () => openPage(context, const LinksScreen())),
        ...publicLinks.map((l) => LinkTile(link: l)),
        MenuTile(
            icon: Icons.link,
            title: '사이트 ${LinkData.all.length}곳 모두 보기',
            sub: '공공기관 · 쇼핑 · 지도 · 소비자 보호',
            onTap: () => openPage(context, const LinksScreen())),
      ],
      ),
    );
  }
}
