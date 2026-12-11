import 'package:flutter/material.dart';
import '../theme.dart';
import '../data/links.dart';
import '../services/link_service.dart';

/// 연계 사이트 모음.
/// 누르면 휴대폰의 브라우저나 해당 앱으로 넘어간다.
class LinksScreen extends StatelessWidget {
  const LinksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SubPage(
      title: '연계 사이트',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 4, 18, 28),
        children: [
          const Text(
              '반려동물을 키우면서 실제로 쓰게 되는 사이트를 모았어요. '
              '누르면 해당 사이트로 이동합니다.',
              style: T.bodyS),
          for (final g in LinkData.groups) ...[
            SectionLabel(g),
            ...LinkData.of(g).map((l) => LinkTile(link: l)),
          ],
          const SizedBox(height: 12),
          const Text(
              '위 사이트는 각 기관과 회사가 운영하며 NOEV와 제휴 관계가 아닙니다. '
              '사이트 안의 내용과 거래는 해당 운영자의 책임 아래 이루어져요.',
              style: T.fine),
        ],
      ),
    );
  }
}

/// 외부 사이트 한 칸. 서비스 화면에서도 같이 쓴다.
class LinkTile extends StatelessWidget {
  final SiteLink link;
  const LinkTile({super.key, required this.link});

  String get _host => Uri.parse(link.url).host.replaceFirst('www.', '');

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: T.cardGap),
        child: NCard(
          onTap: () async {
            final ok = await LinkService.openUrl(link.url);
            if (!ok && context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text('사이트를 열지 못했어요. 주소: ${link.url}')));
            }
          },
          child: Row(children: [
            Container(
              width: 34,
              height: 34,
              decoration:
                  const BoxDecoration(color: T.wash, shape: BoxShape.circle),
              child: Icon(link.icon, size: 17, color: T.teal),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(link.name,
                        style: const TextStyle(
                            fontFamily: T.body, fontSize: 15, color: T.ink)),
                    const SizedBox(height: 2),
                    Text(link.desc, style: T.sub),
                    Text(_host,
                        style: const TextStyle(
                            fontFamily: T.mono, fontSize: 11, color: T.faint)),
                  ]),
            ),
            const Icon(Icons.open_in_new, size: 15, color: T.faint),
          ]),
        ),
      );
}
