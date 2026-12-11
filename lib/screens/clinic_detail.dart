import 'package:flutter/material.dart';
import '../theme.dart';
import '../services/clinic_service.dart';
import '../services/link_service.dart';
import 'report.dart';

/// 병원 상세.
/// 지도에서 온 정보와 병원이 등록한 정보를 두 층으로 나눠 보여준다.
/// 빈 칸을 숨기지 않고 "미등록"으로 표시하면 병원이 등록할 이유가 화면에 드러난다.
class ClinicDetailScreen extends StatelessWidget {
  final Clinic clinic;
  const ClinicDetailScreen({super.key, required this.clinic});

  @override
  Widget build(BuildContext context) {
    final c = clinic;
    return Scaffold(
      backgroundColor: T.appBg,
      appBar: AppBar(
        backgroundColor: T.appBg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: T.soft, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(c.name,
            style: const TextStyle(
                fontFamily: T.body,
                fontSize: 14.5,
                fontWeight: FontWeight.w500,
                color: T.ink)),
        titleSpacing: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 4, 18, 28),
        children: [
          // ── 기본 정보 ──
          NCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(c.address, style: T.bodyS),
              if (c.hours != null) ...[
                const SizedBox(height: 6),
                Row(children: [
                  const Icon(Icons.schedule, size: 14, color: T.faint),
                  const SizedBox(width: 6),
                  Expanded(child: Text(c.hours!, style: T.sub)),
                ]),
              ],
              const SizedBox(height: 12),
              Row(children: [
                if (c.phone != null)
                  Expanded(
                      child: NButton('전화 걸기',
                          secondary: true,
                          onTap: () => LinkService.call(c.phone!))),
                if (c.phone != null) const SizedBox(width: 9),
                Expanded(
                    child: NButton('길찾기',
                        secondary: true,
                        onTap: () => LinkService.openMap(
                            name: c.name,
                            lat: c.lat,
                            lng: c.lng,
                            placeUrl: c.url))),
              ]),
            ]),
          ),

          // ── 미등록 병원 안내 ──
          if (!c.registered) ...[
            const SizedBox(height: T.cardGap),
            NCard(
              dashed: true,
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('아직 NOEV에 등록하지 않은 병원이에요', style: T.bodyM),
                    const SizedBox(height: 7),
                    Text('지도에서 가져온 기본 정보만 보여드릴 수 있어요. '
                        '병원이 등록하면 주 진료 분야, 수의사 소개, 야간 진료 여부를 함께 확인할 수 있어요.',
                        style: T.sub),
                  ]),
            ),
            const SizedBox(height: T.cardGap),
            _emptyRow('주 진료 분야'),
            _emptyRow('수의사 소개'),
            _emptyRow('보호자 후기'),
          ],

          // ── 등록 병원 정보 ──
          if (c.registered) ...[
            if (c.intro != null) ...[
              const SizedBox(height: T.cardGap),
              NCard(child: Text(c.intro!, style: T.bodyS)),
            ],
            if (c.fields.isNotEmpty) ...[
              const SizedBox(height: 18),
              Text('주 진료 분야', style: T.label),
              const SizedBox(height: 8),
              Wrap(children: c.fields.map((f) => NTag(f)).toList()),
            ],
            if (c.facilities.isNotEmpty) ...[
              const SizedBox(height: 14),
              Text('보유 장비와 시설', style: T.label),
              const SizedBox(height: 8),
              Wrap(children: c.facilities.map((f) => NTag(f)).toList()),
            ],

            // ── 평점 ──
            if (c.score != null) ...[
              const SizedBox(height: 20),
              Text('보호자 평가', style: T.label),
              const SizedBox(height: 8),
              NCard(
                child: Column(children: [
                  Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                    Text('★ ${c.score!.total.toStringAsFixed(1)}',
                        style: const TextStyle(
                            fontFamily: T.mono, fontSize: 22, color: T.gold)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text('후기 ${c.score!.count} · 방문 인증된 후기만',
                          style: T.sub),
                    ),
                  ]),
                  const Divider(color: T.rule, height: 22),
                  _bar('설명이 충분한가', c.score!.explain),
                  _bar('응대', c.score!.service),
                  _bar('시설과 청결', c.score!.facility),
                  _bar('대기 시간', c.score!.wait),
                ]),
              ),
              if (c.externalRating != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text('지도 서비스 평점 ${c.externalRating} · 별도 집계',
                      style: T.fine),
                ),
            ],

            // ── 수의사 ──
            if (c.vets.isNotEmpty) ...[
              const SizedBox(height: 20),
              Text('진료하는 수의사', style: T.label),
              const SizedBox(height: 8),
              ...c.vets.map(_vetCard),
              const SizedBox(height: 4),
              const Text(
                  '수의사 소개는 병원이 등록하고 NOEV가 면허 정보를 확인한 내용입니다. '
                  '국내에는 아직 법정 수의전문의 제도가 시행되지 않아 학회 인정 자격과 진료 경력을 구분해 표기합니다.',
                  style: T.fine),
            ],

            // ── 후기 ──
            if (c.reviews.isNotEmpty) ...[
              const SizedBox(height: 20),
              Text('보호자 후기', style: T.label),
              const SizedBox(height: 8),
              ...c.reviews.map(_reviewCard),
              const SizedBox(height: 4),
              const Text(
                  '후기는 응대와 시설 같은 이용 경험에 대한 내용이며 '
                  '진단이나 치료의 적절성에 대한 평가는 다루지 않습니다.',
                  style: T.fine),
            ],
          ],

          const SizedBox(height: 18),
          NButton('진료 준비 카드 챙기기',
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const ReportScreen()))),
        ],
      ),
    );
  }

  Widget _emptyRow(String label) => Padding(
        padding: const EdgeInsets.only(bottom: T.cardGap),
        child: NCard(
          child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(label,
                    style: const TextStyle(
                        fontFamily: T.body, fontSize: 14, color: T.faint)),
                Text('미등록', style: T.label),
              ]),
        ),
      );

  Widget _bar(String label, double v) => Padding(
        padding: const EdgeInsets.only(bottom: 9),
        child: Row(children: [
          SizedBox(
              width: 88,
              child: Text(label,
                  style: const TextStyle(
                      fontFamily: T.body,
                      fontWeight: FontWeight.w300,
                      fontSize: 12.5,
                      color: T.soft))),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: LinearProgressIndicator(
                value: v / 5,
                minHeight: 6,
                backgroundColor: T.wash,
                valueColor: const AlwaysStoppedAnimation(T.teal),
              ),
            ),
          ),
          const SizedBox(width: 9),
          SizedBox(
            width: 26,
            child: Text(v.toStringAsFixed(1),
                textAlign: TextAlign.right,
                style: const TextStyle(
                    fontFamily: T.mono, fontSize: 11.5, color: T.ink)),
          ),
        ]),
      );

  Widget _vetCard(Vet v) => Padding(
        padding: const EdgeInsets.only(bottom: T.cardGap),
        child: NCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(
                width: 42,
                height: 42,
                alignment: Alignment.center,
                decoration:
                    const BoxDecoration(color: T.wash, shape: BoxShape.circle),
                child: Text(v.name.characters.first,
                    style: const TextStyle(
                        fontFamily: T.disp, fontSize: 18, color: T.deep)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Text('${v.name} ${v.title}',
                            style: const TextStyle(
                                fontFamily: T.body,
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                                color: T.ink)),
                        if (v.licenseVerified) ...[
                          const SizedBox(width: 6),
                          const Icon(Icons.verified_outlined,
                              size: 14, color: T.teal),
                        ],
                      ]),
                      if (v.licenseVerified)
                        Text('면허 확인 완료', style: T.fine),
                    ]),
              ),
            ]),
            const SizedBox(height: 10),
            Wrap(children: v.fields.map((f) => NTag(f)).toList()),
            const SizedBox(height: 6),
            ...v.career.map((line) => Padding(
                  padding: const EdgeInsets.only(top: 5),
                  child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(top: 6, right: 8),
                          child: SizedBox(
                            width: 3,
                            height: 3,
                            child: DecoratedBox(
                                decoration: BoxDecoration(
                                    color: T.faint, shape: BoxShape.circle)),
                          ),
                        ),
                        Expanded(child: Text(line, style: T.bodyS)),
                      ]),
                )),
          ]),
        ),
      );

  Widget _reviewCard(ClinicReview r) => Padding(
        padding: const EdgeInsets.only(bottom: T.cardGap),
        child: NCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Text('★ ${r.score.toStringAsFixed(1)}',
                  style: const TextStyle(
                      fontFamily: T.mono, fontSize: 12.5, color: T.gold)),
              const SizedBox(width: 9),
              Text('${r.author} · ${r.month}', style: T.sub),
            ]),
            const SizedBox(height: 7),
            Text(r.body, style: T.bodyS),
            if (r.reply != null) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(11, 9, 11, 9),
                decoration: const BoxDecoration(
                  color: T.appBg,
                  border: Border(left: BorderSide(color: T.teal, width: 2)),
                ),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('병원 답변',
                          style: T.label.copyWith(color: T.teal)),
                      const SizedBox(height: 4),
                      Text(r.reply!, style: T.sub.copyWith(color: T.soft)),
                    ]),
              ),
            ],
          ]),
        ),
      );
}
