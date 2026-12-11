import 'package:flutter/material.dart';
import '../main.dart';
import '../models.dart';
import '../theme.dart';
import 'assistant.dart';
import 'farewell.dart';
import 'guide.dart';
import 'legal.dart';
import 'links.dart';
import '../services/notification_service.dart';
import '../services/link_service.dart';

/// 더보기 탭. 도움말과 설정만 둔다.
/// 아이 정보는 "내 아이", 병원·진료비는 "병원", 미용·쇼핑·보험은 "서비스" 탭에 있다.
class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final p = store.pet!;

        return ListView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
          children: [
            const Text('더보기', style: T.h2),

            // ── 도움 ──
            _group('도움'),
            _tile(context, Icons.chat_bubble_outline, '무엇이든 물어보기',
                '${p.name}에 맞춰 답해드려요', const AssistantScreen()),
            _tile(
                context,
                Icons.menu_book_outlined,
                '품종 가이드',
                '잘 겪는 질환과 예방접종',
                const SubPage(title: '품종 가이드', child: GuideScreen())),
            _tile(context, Icons.link, '연계 사이트',
                '공공기관 · 쇼핑 · 지도 바로가기', const LinksScreen()),

            // ── 알림 ──
            _group('알림'),
            _toggle('접종 임박 알림', store.notifyVaccine, () async {
              if (!store.notifyVaccine) {
                final ok = await NotificationService.requestPermission();
                if (!ok) return;
              }
              store.notifyVaccine = !store.notifyVaccine;
              await store.save();
              await store.syncNotifications();
              store.notifyListeners();
            }),
            _toggle('기록 리마인더 (매일 21시)', store.notifyLog, () async {
              if (!store.notifyLog) {
                final ok = await NotificationService.requestPermission();
                if (!ok) return;
              }
              store.notifyLog = !store.notifyLog;
              await store.save();
              await store.syncNotifications();
              store.notifyListeners();
            }),

            // ── 화면 ──
            _group('화면'),
            NCard(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      const Icon(Icons.text_fields, size: 17, color: T.teal),
                      const SizedBox(width: 10),
                      const Text('글자 크기',
                          style: TextStyle(
                              fontFamily: T.body, fontSize: 15, color: T.ink)),
                    ]),
                    const SizedBox(height: 4),
                    Text('눈이 편한 크기로 맞춰보세요', style: T.sub),
                    const SizedBox(height: 12),
                    Row(children: [
                      _scaleBtn('보통', 1.0),
                      const SizedBox(width: 8),
                      _scaleBtn('크게', 1.15),
                      const SizedBox(width: 8),
                      _scaleBtn('아주 크게', 1.3),
                    ]),
                  ]),
            ),

            // ── 데이터 ──
            _group('데이터'),
            _row(context, '내 데이터 내보내기', () => _export(context)),
            if (p.status == PetStatus.active)
              _row(context, '${p.name}을 떠나보냈어요', () => _memorial(context),
                  color: T.soft),
            _row(context, '작별 안내',
                () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const FarewellScreen()))),
            _row(context, '계정 삭제', () => _delete(context), color: T.stamp),

            // ── 약관 ──
            _group('약관'),
            _row(
                context,
                '이용약관',
                () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const LegalScreen(doc: LegalDoc.terms)))),
            _row(
                context,
                '개인정보처리방침',
                () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) =>
                            const LegalScreen(doc: LegalDoc.privacy)))),

            const SizedBox(height: 22),
            const Center(child: Text('NOEV · 노에브 · v0.4', style: T.fine)),
          ],
        );
      },
    );
  }

  /// 섹션 제목
  Widget _group(String t) => Padding(
        padding: const EdgeInsets.only(top: 22, bottom: 8),
        child: Text(t, style: T.label),
      );

  /// 아이콘이 있는 메뉴 항목
  Widget _tile(BuildContext context, IconData icon, String title, String sub,
          Widget screen) =>
      Padding(
        padding: const EdgeInsets.only(bottom: T.cardGap),
        child: NCard(
          onTap: () => Navigator.push(
              context, MaterialPageRoute(builder: (_) => screen)),
          child: Row(children: [
            Container(
              width: 34,
              height: 34,
              decoration:
                  const BoxDecoration(color: T.wash, shape: BoxShape.circle),
              child: Icon(icon, size: 17, color: T.teal),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(
                            fontFamily: T.body, fontSize: 15, color: T.ink)),
                    const SizedBox(height: 2),
                    Text(sub, style: T.sub),
                  ]),
            ),
            const Icon(Icons.chevron_right, size: 18, color: T.faint),
          ]),
        ),
      );

  /// 아이콘 없는 단순 항목
  Widget _row(BuildContext context, String label, VoidCallback tap,
          {Color? color}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: T.cardGap),
        child: NCard(
          onTap: tap,
          child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(label,
                    style: TextStyle(
                        fontFamily: T.body,
                        fontSize: 15,
                        color: color ?? T.ink)),
                const Icon(Icons.chevron_right, size: 18, color: T.faint),
              ]),
        ),
      );

  Widget _scaleBtn(String label, double v) {
    final on = (store.textScale - v).abs() < 0.01;
    return Expanded(
      child: InkWell(
        onTap: () => store.setTextScale(v),
        borderRadius: BorderRadius.circular(T.radiusBtn),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: on ? T.teal : Colors.transparent,
            borderRadius: BorderRadius.circular(T.radiusBtn),
            border: Border.all(color: on ? T.teal : T.rule2),
          ),
          child: Text(label,
              style: TextStyle(
                  fontFamily: T.body,
                  fontSize: 13,
                  fontWeight: on ? FontWeight.w500 : FontWeight.w400,
                  color: on ? Colors.white : T.soft)),
        ),
      ),
    );
  }

  Widget _toggle(String label, bool on, Future<void> Function() tap) => Padding(
        padding: const EdgeInsets.only(bottom: T.cardGap),
        child: NCard(
          onTap: () => tap(),
          child: Row(children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                  color: on ? T.wash : T.appBg, shape: BoxShape.circle),
              child: Icon(
                  on
                      ? Icons.notifications_active_outlined
                      : Icons.notifications_off_outlined,
                  size: 17,
                  color: on ? T.teal : T.faint),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(label,
                  style: const TextStyle(
                      fontFamily: T.body, fontSize: 15, color: T.ink)),
            ),
            Text(on ? '켜짐' : '꺼짐',
                style: T.label.copyWith(color: on ? T.teal : T.faint)),
          ]),
        ),
      );

  void _export(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: T.appBg,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(18),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('내보내기', style: T.h2),
          const SizedBox(height: 12),
          Container(
            constraints: const BoxConstraints(maxHeight: 300),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
                color: T.card,
                borderRadius: BorderRadius.circular(T.radiusCard),
                border: Border.all(color: T.rule)),
            child: SingleChildScrollView(
              child: Text(store.exportText(),
                  style: const TextStyle(
                      fontFamily: T.mono, fontSize: 11, color: T.soft)),
            ),
          ),
          const SizedBox(height: 12),
          NButton('파일로 내보내기', onTap: () async {
            final msg = await LinkService.shareExport(
                store.exportText(), store.pet!.name);
            if (!ctx.mounted) return;
            Navigator.pop(ctx);
            if (msg.isNotEmpty) {
              ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text(msg)));
            }
          }),
          const SizedBox(height: 9),
          NButton('닫기', secondary: true, onTap: () => Navigator.pop(ctx)),
        ]),
      ),
    );
  }

  /// 가장 조심해서 만들어야 하는 기능이다.
  /// 확인을 최소로 하고, 삭제를 먼저 묻지 않으며, 되돌릴 수 있게 한다.
  void _memorial(BuildContext context) {
    final p = store.pet!;
    showModalBottomSheet(
      context: context,
      backgroundColor: T.appBg,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(18),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('${p.name}을 떠나보내셨군요', style: T.h2),
          const SizedBox(height: 10),
          Text('기록은 지우지 않고 그대로 보관할게요. 알림은 모두 끄고, 케어 일정도 멈춥니다. 언제든 되돌릴 수 있어요.',
              style: T.bodyS, textAlign: TextAlign.center),
          const SizedBox(height: 18),
          NButton('추모 모드로 전환', color: T.soft, onTap: () async {
            // setMemorial 안에서 예약된 알림까지 모두 취소한다.
            await store.setMemorial(true);
            if (ctx.mounted) Navigator.pop(ctx);
          }),
          const SizedBox(height: 9),
          NButton('장례 절차 안내 보기', secondary: true, onTap: () {
            Navigator.pop(ctx);
            Navigator.push(context,
                MaterialPageRoute(builder: (_) => const FarewellScreen()));
          }),
          const SizedBox(height: 9),
          NButton('닫기', secondary: true, onTap: () => Navigator.pop(ctx)),
        ]),
      ),
    );
  }

  void _delete(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: T.appBg,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(18),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('계정을 삭제할까요', style: T.h2),
          const SizedBox(height: 10),
          Text('기록과 사진이 모두 삭제되고 되돌릴 수 없어요. 필요하시면 먼저 데이터를 내보내 두세요.',
              style: T.bodyS, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          NButton('먼저 내보내기', secondary: true, onTap: () {
            Navigator.pop(ctx);
            _export(context);
          }),
          const SizedBox(height: 9),
          NButton('삭제할게요', color: T.stamp, onTap: () async {
            final left = await store.deleteAll();
            if (!ctx.mounted) return;
            Navigator.pop(ctx);
            // 사진이 남아 있으면 조용히 넘기지 않고 알린다.
            if (left > 0) {
              ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('사진 $left개가 삭제되지 않았어요')));
            }
          }),
        ]),
      ),
    );
  }
}
