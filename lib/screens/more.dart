import 'package:flutter/material.dart';
import '../main.dart';
import '../models.dart';
import '../theme.dart';
import 'farewell.dart';
import 'legal.dart';
import '../services/notification_service.dart';
import '../services/link_service.dart';

/// 설정. 내 아이 탭에서 연다.
class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final p = store.pet!;

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            // ── 알림 ──
            _group('알림'),
            _toggle('일정 알림 (하루 전 아침 9시)', store.notifyVaccine, () async {
              if (!store.notifyVaccine) {
                final ok = await NotificationService.requestPermission();
                if (!ok) return;
              }
              store.notifyVaccine = !store.notifyVaccine;
              await store.save();
              await store.syncNotifications();
              store.notifyListeners();
            }),
            _toggle('기록 알림 (매일 밤 9시)', store.notifyLog, () async {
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
                      const KoText('글자 크기',
                          style: TextStyle(
                              fontFamily: T.body, fontSize: 17, color: T.ink)),
                    ]),
                    const SizedBox(height: 4),
                    KoText('눈이 편한 크기로 맞춰보세요', style: T.sub),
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
            _row(context, '모든 기록 지우기', () => _delete(context), color: T.stamp),

            // ── 약관 ──
            _group('안내'),
            _row(
                context,
                '이용 안내',
                () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const LegalScreen(doc: LegalDoc.terms)))),
            _row(
                context,
                '개인정보 안내',
                () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) =>
                            const LegalScreen(doc: LegalDoc.privacy)))),

            const SizedBox(height: 22),
            const Center(child: KoText('NOEV 0.5 시험판', style: T.fine)),
          ],
        );
      },
    );
  }

  /// 섹션 제목
  Widget _group(String t) => Padding(
        padding: const EdgeInsets.only(top: 22, bottom: 8),
        child: KoText(t, style: T.h3),
      );

  /// 아이콘 없는 단순 항목
  Widget _row(BuildContext context, String label, VoidCallback tap,
          {Color? color}) =>
      InkWell(
        onTap: tap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 56),
          decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: T.rule))),
          child: Row(children: [
            Expanded(
              child: KoText(label,
                  style: TextStyle(
                      fontFamily: T.body,
                      fontSize: 17,
                      fontWeight: FontWeight.w500,
                      color: color ?? T.ink)),
            ),
            const Icon(Icons.chevron_right, size: 22, color: T.faint),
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
          child: KoText(label,
              style: TextStyle(
                  fontFamily: T.body,
                  fontSize: 15,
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
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                  color: on ? T.yellow : T.appBg, shape: BoxShape.circle),
              child: Icon(
                  on
                      ? Icons.notifications_active_outlined
                      : Icons.notifications_off_outlined,
                  size: 17,
                  color: on ? T.teal : T.faint),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: KoText(label,
                  style: const TextStyle(
                      fontFamily: T.body, fontSize: 17, color: T.ink)),
            ),
            KoText(on ? '켜짐' : '꺼짐',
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
          const KoText('내보내기', style: T.h2),
          const SizedBox(height: 12),
          Container(
            constraints: const BoxConstraints(maxHeight: 300),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
                color: T.card,
                borderRadius: BorderRadius.circular(T.radiusCard),
                border: Border.all(color: T.rule)),
            child: SingleChildScrollView(
              child: KoText(store.exportText(),
                  style: const TextStyle(
                      fontFamily: T.mono, fontSize: 14, color: T.soft)),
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
                  .showSnackBar(SnackBar(content: KoText(msg)));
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
          KoText('${p.name}을 떠나보내셨군요', style: T.h2),
          const SizedBox(height: 10),
          KoText('기록은 지우지 않고 그대로 보관할게요. 알림은 모두 끄고, 케어 일정도 멈춥니다. 언제든 되돌릴 수 있어요.',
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
          const KoText('모든 기록을 지울까요?', style: T.h2),
          const SizedBox(height: 10),
          KoText('기록과 사진이 모두 삭제되고 되돌릴 수 없어요. 필요하시면 먼저 데이터를 내보내 두세요.',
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
                  SnackBar(content: KoText('사진 $left개가 삭제되지 않았어요')));
            }
          }),
        ]),
      ),
    );
  }
}
