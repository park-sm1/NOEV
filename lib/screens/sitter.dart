import 'package:flutter/material.dart';
import '../main.dart';
import '../models.dart';
import '../theme.dart';
import '../logic/cards.dart';
import 'report.dart';

/// 펫시터 게시판.
///
/// 현재는 기기 안에만 저장되는 게시판입니다.
/// NOEV가 신원을 확인하거나 중개하지 않으며, 결제도 다루지 않습니다.
/// 실제 매칭 서비스로 운영하려면 서버와 신원 확인, 사고 대응 체계가 필요하고
/// 가정집 돌봄은 별도의 법적 요건이 있습니다.
class SitterScreen extends StatefulWidget {
  const SitterScreen({super.key});
  @override
  State<SitterScreen> createState() => _SitterScreenState();
}

class _SitterScreenState extends State<SitterScreen> {
  int tab = 0; // 0 = 구해요, 1 = 지원해요, 2 = 맡기기 전에

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final owner = store.sitterPosts
            .where((x) => x.kind == SitterPostKind.owner)
            .toList();
        final sitter = store.sitterPosts
            .where((x) => x.kind == SitterPostKind.sitter)
            .toList();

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
            title: const Text('펫시터',
                style: TextStyle(
                    fontFamily: T.body,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w500,
                    color: T.ink)),
            titleSpacing: 0,
            actions: [
              if (tab < 2)
                TextButton(
                  onPressed: () => _writeSheet(
                      tab == 0 ? SitterPostKind.owner : SitterPostKind.sitter),
                  child: Text('＋ 글쓰기', style: T.label.copyWith(color: T.teal)),
                ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(18, 4, 18, 28),
            children: [
              Row(children: [
                Expanded(child: _tabBtn(0, '돌봄 구해요', owner.length)),
                const SizedBox(width: 8),
                Expanded(child: _tabBtn(1, '돌봐드려요', sitter.length)),
                const SizedBox(width: 8),
                Expanded(child: _tabBtn(2, '맡기기 전에', -1)),
              ]),
              const SizedBox(height: 16),
              if (tab == 2) ..._guide() else ..._list(tab == 0 ? owner : sitter),
            ],
          ),
        );
      },
    );
  }

  Widget _tabBtn(int i, String label, int count) {
    final on = tab == i;
    return InkWell(
      onTap: () => setState(() => tab = i),
      borderRadius: BorderRadius.circular(T.radiusBtn),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: on ? T.teal : Colors.transparent,
          borderRadius: BorderRadius.circular(T.radiusBtn),
          border: Border.all(color: on ? T.teal : T.rule2),
        ),
        child: Text(count >= 0 ? '$label $count' : label,
            style: TextStyle(
                fontFamily: T.body,
                fontSize: 12.5,
                fontWeight: on ? FontWeight.w500 : FontWeight.w300,
                color: on ? Colors.white : T.soft)),
      ),
    );
  }

  List<Widget> _list(List<SitterPost> posts) => [
        NCard(
          dashed: true,
          child: Text(
              'NOEV는 신원을 확인하거나 중개하지 않고, 결제도 다루지 않아요. '
              '지금은 글을 올리고 볼 수 있는 게시판이며, 연락과 약속은 직접 하셔야 합니다.',
              style: T.sub),
        ),
        const SizedBox(height: 14),
        if (posts.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 40),
            child: Center(
              child: Text('아직 올라온 글이 없어요.\n오른쪽 위에서 첫 글을 남겨보세요.',
                  textAlign: TextAlign.center, style: T.sub),
            ),
          )
        else
          ...posts.map((x) => Padding(
                padding: const EdgeInsets.only(bottom: T.cardGap),
                child: NCard(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(x.title,
                                    style: const TextStyle(
                                        fontFamily: T.body,
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w500,
                                        color: T.ink)),
                              ),
                              Text('${x.at.month}.${x.at.day}', style: T.label),
                            ]),
                        const SizedBox(height: 4),
                        Row(children: [
                          Text(x.region, style: T.sub),
                          if (x.pay != null) ...[
                            const SizedBox(width: 8),
                            Text(x.pay!,
                                style: const TextStyle(
                                    fontFamily: T.mono,
                                    fontSize: 12,
                                    color: T.teal)),
                          ],
                        ]),
                        if (x.tags.isNotEmpty) ...[
                          const SizedBox(height: 7),
                          Wrap(children: x.tags.map((t) => NTag(t)).toList()),
                        ],
                        const SizedBox(height: 7),
                        Text(x.body, style: T.bodyS),
                        const SizedBox(height: 6),
                        Align(
                          alignment: Alignment.centerRight,
                          child: InkWell(
                            onTap: () => store.removeSitterPost(x.id),
                            child: Text('삭제', style: T.fine),
                          ),
                        ),
                      ]),
                ),
              )),
      ];

  List<Widget> _guide() {
    final p = store.pet;
    return [
      NoticeBox(
        child: Text(
            '아이를 낯선 사람에게 맡기는 일이에요. 아래를 반드시 확인하고 진행하세요. '
            'NOEV는 사고에 대한 책임을 지지 않으며 보증도 하지 않습니다.',
            style: const TextStyle(
                fontFamily: T.body,
                fontWeight: FontWeight.w300,
                fontSize: 12.5,
                height: 1.65,
                color: T.stampInk)),
      ),
      const SizedBox(height: 18),
      Text('만나기 전에 확인할 것', style: T.label),
      const SizedBox(height: 8),
      ..._steps([
        ['자격과 경험을 물어보세요',
         '반려동물 관련 자격증이 있는지, 어떤 동물을 얼마나 돌봐봤는지 물어보세요. 자격증은 대부분 민간 자격이라 있다고 실력이 보장되는 건 아니지만, 최소한의 교육을 받았다는 근거는 됩니다.'],
        ['먼저 만나보세요',
         '맡기기 전에 한 번 만나 아이 반응을 보세요. 낯가림이 심하면 짧은 시간부터 시작하는 편이 안전합니다.'],
        ['집 안 어디까지 들어오는지 정하세요',
         '방문 돌봄이라면 어느 공간을 쓰는지, 언제 오고 가는지 미리 정해두면 서로 편합니다.'],
        ['사고가 났을 때를 정해두세요',
         '아이가 아프면 어느 병원에 데려갈지, 비용은 누가 먼저 내는지 미리 합의해 두세요. 이게 가장 자주 문제가 되는 지점입니다.'],
      ]),
      const SizedBox(height: 18),
      Text('꼭 전달할 정보', style: T.label),
      const SizedBox(height: 8),
      NCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (p != null) ...[
            Text('${p.name} · ${PetLogic.breedLabel(p)} · ${PetLogic.ageLabel(p)}',
                style: const TextStyle(
                    fontFamily: T.body,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: T.ink)),
            const SizedBox(height: 8),
          ],
          const Text('· 먹는 약이 있다면 이름과 시간', style: T.bodyS),
          const SizedBox(height: 4),
          const Text('· 알레르기가 있다면 절대 주면 안 되는 것', style: T.bodyS),
          const SizedBox(height: 4),
          const Text('· 하루 급여량과 시간', style: T.bodyS),
          const SizedBox(height: 4),
          const Text('· 다니는 병원 이름과 전화번호', style: T.bodyS),
          const SizedBox(height: 4),
          const Text('· 무서워하는 것과 좋아하는 놀이', style: T.bodyS),
        ]),
      ),
      const SizedBox(height: 10),
      NButton('진료 준비 카드로 전달하기', secondary: true, onTap: () {
        Navigator.push(context,
            MaterialPageRoute(builder: (_) => const ReportScreen()));
      }),
      const SizedBox(height: 6),
      Text('진료 준비 카드에 알레르기, 복용약, 병원 정보가 이미 정리되어 있어요. 그대로 공유하면 편합니다.',
          style: T.fine),
      const SizedBox(height: 18),
      NCard(
        dashed: true,
        child: Text(
            '참고로 가정집에서 맡아 돌보는 형태는 자격과 교육 요건이 따로 있습니다. '
            '보호자 집을 방문하는 돌봄과는 조건이 다르니, 어떤 형태인지 먼저 확인하세요.',
            style: T.sub),
      ),
    ];
  }

  List<Widget> _steps(List<List<String>> items) => items
      .asMap()
      .entries
      .map((e) => Padding(
            padding: const EdgeInsets.only(bottom: T.cardGap),
            child: NCard(
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(
                  width: 21,
                  height: 21,
                  alignment: Alignment.center,
                  decoration:
                      const BoxDecoration(color: T.teal, shape: BoxShape.circle),
                  child: Text('${e.key + 1}',
                      style: const TextStyle(
                          fontFamily: T.mono, fontSize: 11, color: Colors.white)),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(e.value[0],
                            style: const TextStyle(
                                fontFamily: T.body,
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: T.ink)),
                        const SizedBox(height: 4),
                        Text(e.value[1], style: T.bodyS),
                      ]),
                ),
              ]),
            ),
          ))
      .toList();

  void _writeSheet(SitterPostKind kind) {
    final title = TextEditingController();
    final region = TextEditingController();
    final body = TextEditingController();
    final pay = TextEditingController();
    final picked = <String>{};
    final options = kind == SitterPostKind.owner
        ? ['방문 돌봄', '산책', '화장실 정리', '약 급여', '주말', '평일 저녁']
        : ['방문 돌봄', '산책', '자격증 보유', '경험 1년 이상', '고양이 가능', '대형견 가능'];

    showModalBottomSheet(
      context: context,
      backgroundColor: T.appBg,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.fromLTRB(
              18, 20, 18, MediaQuery.of(ctx).viewInsets.bottom + 20),
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(kind == SitterPostKind.owner ? '돌봄 구하는 글' : '돌봐드리는 글',
                  style: T.h2),
              const SizedBox(height: 6),
              Text('연락처는 적지 마세요. 공개 게시판이라 그대로 노출됩니다.',
                  style: T.sub, textAlign: TextAlign.center),
              const SizedBox(height: 14),
              _f(title, '제목', autofocus: true),
              _f(region, '지역 (예: 부산 해운대구)'),
              _f(pay, kind == SitterPostKind.owner ? '희망 사례 (선택)' : '희망 금액 (선택)'),
              const SizedBox(height: 4),
              Wrap(
                children: options
                    .map((o) => NPill(o,
                        on: picked.contains(o),
                        onTap: () => setSheet(() => picked.contains(o)
                            ? picked.remove(o)
                            : picked.add(o))))
                    .toList(),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: body,
                maxLines: 4,
                style: T.bodyM,
                decoration: InputDecoration(
                  hintText: kind == SitterPostKind.owner
                      ? '아이 성격과 필요한 돌봄을 적어주세요'
                      : '경험과 가능한 시간대를 적어주세요',
                  hintStyle: T.sub,
                  filled: true,
                  fillColor: T.card,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(T.radiusBtn),
                      borderSide: const BorderSide(color: T.rule2)),
                ),
              ),
              const SizedBox(height: 12),
              NButton('올리기', onTap: () {
                if (title.text.trim().isEmpty || region.text.trim().isEmpty) {
                  return;
                }
                store.addSitterPost(SitterPost(
                  id: store.uid(),
                  kind: kind,
                  title: title.text.trim(),
                  region: region.text.trim(),
                  body: body.text.trim(),
                  pay: pay.text.trim().isEmpty ? null : pay.text.trim(),
                  tags: picked.toList(),
                  at: DateTime.now(),
                ));
                Navigator.pop(ctx);
              }),
              const SizedBox(height: 8),
              Text('올린 글은 이 기기에만 저장돼요. 다른 사람에게는 보이지 않습니다.',
                  style: T.fine, textAlign: TextAlign.center),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _f(TextEditingController c, String hint, {bool autofocus = false}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 9),
        child: TextField(
          controller: c,
          autofocus: autofocus,
          style: T.bodyM,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: T.sub,
            filled: true,
            fillColor: T.card,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 13, vertical: 13),
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(T.radiusBtn),
                borderSide: const BorderSide(color: T.rule2)),
          ),
        ),
      );
}
