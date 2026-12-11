import 'package:flutter/material.dart';

/// NOEV 디자인 토큰
/// 색은 장식이 아니라 의미다. stamp 가 보이면 언제나 건강 위험 표시이므로
/// 강조나 삭제 버튼에 쓰지 않는다.
class T {
  static const appBg = Color(0xFFF7F9F4);
  static const card = Color(0xFFFFFFFF);
  static const ink = Color(0xFF1B2A2C);
  static const soft = Color(0xFF3D4E4F);
  static const faint = Color(0xFF74837F);
  static const teal = Color(0xFF0E6157);
  static const deep = Color(0xFF083F39);
  static const wash = Color(0xFFDDE8E2);
  static const stamp = Color(0xFFC6402B);
  static const stampWash = Color(0xFFF6E4DF);
  static const stampInk = Color(0xFF8B2C1C);
  static const gold = Color(0xFFA8791F);
  static const rule = Color(0x1F1B2A2C);
  static const rule2 = Color(0x401B2A2C);

  static const disp = 'SongMyung';
  static const body = 'PlexKR';
  static const mono = 'PlexMono';

  // 타이포 스케일
  static const h1 = TextStyle(
      fontFamily: disp, fontSize: 22, height: 1.4, color: ink);
  static const h2 = TextStyle(fontFamily: disp, fontSize: 19, color: ink);
  static const bodyM = TextStyle(
      fontFamily: body, fontWeight: FontWeight.w400, fontSize: 15, height: 1.75, color: ink);
  static const bodyS = TextStyle(
      fontFamily: body, fontWeight: FontWeight.w400, fontSize: 14, height: 1.75, color: soft);
  static const sub = TextStyle(
      fontFamily: body, fontWeight: FontWeight.w400, fontSize: 13, height: 1.65, color: soft);
  static const label = TextStyle(
      fontFamily: mono, fontSize: 11, letterSpacing: 1.1, color: soft);
  static const numStyle = TextStyle(fontFamily: mono, fontSize: 30, color: ink);
  static const fine = TextStyle(
      fontFamily: body, fontWeight: FontWeight.w400, fontSize: 12, height: 1.7, color: faint);

  // 레이아웃 토큰
  static const screenPad = EdgeInsets.symmetric(horizontal: 18);
  static const cardPad = EdgeInsets.all(14);
  static const cardGap = 9.0;
  static const radiusCard = 10.0;
  static const radiusBtn = 8.0;

  static ThemeData theme() => ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: appBg,
        fontFamily: body,
        colorScheme: ColorScheme.fromSeed(
          seedColor: teal,
          primary: teal,
          surface: appBg,
        ),
        splashFactory: InkRipple.splashFactory,
      );
}

/// 기본 카드
class NCard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final bool selected;
  final bool dashed;
  final Color? bg;
  final Color? border;
  final EdgeInsets? padding;
  const NCard({
    super.key,
    required this.child,
    this.onTap,
    this.selected = false,
    this.dashed = false,
    this.bg,
    this.border,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final w = Container(
      width: double.infinity,
      padding: padding ?? T.cardPad,
      decoration: BoxDecoration(
        color: bg ?? (dashed ? Colors.transparent : T.card),
        borderRadius: BorderRadius.circular(T.radiusCard),
        border: Border.all(
          color: border ?? (selected ? T.teal : T.rule),
          width: selected ? 1.5 : 1,
        ),
      ),
      child: child,
    );
    if (onTap == null) return w;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(T.radiusCard),
      child: w,
    );
  }
}

/// 주 액션 버튼. 화면당 하나만 둔다.
class NButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final bool secondary;
  final Color? color;
  final Color? fg;
  const NButton(this.label,
      {super.key, this.onTap, this.secondary = false, this.color, this.fg});

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return SizedBox(
      width: double.infinity,
      child: TextButton(
        onPressed: onTap,
        style: TextButton.styleFrom(
          backgroundColor: secondary
              ? Colors.transparent
              : (enabled ? (color ?? T.teal) : T.rule2),
          foregroundColor: secondary ? T.deep : (fg ?? const Color(0xFFF4F8F4)),
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(T.radiusBtn),
            side: secondary
                ? const BorderSide(color: T.rule2)
                : BorderSide.none,
          ),
        ),
        child: Text(label,
            style: const TextStyle(
                fontFamily: T.body, fontSize: 14.5, fontWeight: FontWeight.w500)),
      ),
    );
  }
}

/// 선택 칩. "모름" 선택지도 다른 것과 같은 크기를 쓴다.
class NPill extends StatelessWidget {
  final String label;
  final bool on;
  final VoidCallback onTap;
  const NPill(this.label, {super.key, this.on = false, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        margin: const EdgeInsets.only(right: 5, bottom: 6),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
        decoration: BoxDecoration(
          color: on ? T.deep : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: on ? T.deep : T.rule2),
        ),
        child: Text(label,
            style: TextStyle(
                fontFamily: T.body,
                fontSize: 12.5,
                fontWeight: FontWeight.w300,
                color: on ? const Color(0xFFF4F8F4) : T.soft)),
      ),
    );
  }
}

/// 읽기 전용 분류 태그
class NTag extends StatelessWidget {
  final String label;
  const NTag(this.label, {super.key});
  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(right: 4, bottom: 4),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
            color: T.wash, borderRadius: BorderRadius.circular(2)),
        child: Text(label,
            style: const TextStyle(
                fontFamily: T.body, fontSize: 11, color: T.deep)),
      );
}

/// 진행률 링. 로고와 같은 도형이다.
///
/// 세로 공간을 링과 인식표가 나눠 쓰기 때문에, 지름을 높이 기준으로 계산해야
/// 둘이 겹치지 않는다. 이전에 가로 기준으로 계산해 점과 링이 붙어 보이는 문제가 있었다.
class ProgressRing extends StatelessWidget {
  final double value;
  final double size;
  final bool quiet;   // 추모 화면 등에서 조용한 회색으로
  final String? label; // 링 안에 표시할 짧은 글자 (예: 0/3)
  const ProgressRing(
      {super.key,
      required this.value,
      this.size = 46,
      this.quiet = false,
      this.label});

  @override
  Widget build(BuildContext context) {
    final v = value.clamp(0.0, 1.0);
    return SizedBox(
      width: size,
      height: size,
      child: Stack(alignment: Alignment.topCenter, children: [
        Positioned.fill(child: CustomPaint(painter: _RingPainter(v, quiet))),
        if (label != null)
          // 링 중심에 맞춘다. 링은 위 74% 영역을 쓴다.
          Positioned(
            top: size * 0.20,
            child: SizedBox(
              width: size * 0.62,
              child: Text(
                label!,
                textAlign: TextAlign.center,
                maxLines: 1,
                style: TextStyle(
                  fontFamily: T.mono,
                  fontSize: size * 0.24,
                  height: 1.0,
                  color: quiet ? T.faint : (v > 0 ? T.deep : T.faint),
                ),
              ),
            ),
          ),
      ]),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double v;
  final bool quiet;
  _RingPainter(this.v, this.quiet);

  @override
  void paint(Canvas c, Size s) {
    final d = s.shortestSide;

    // 세로를 링(위 74%)과 인식표(아래 26%)로 나눈다
    final stroke = d * 0.10;
    final r = d * 0.30;
    final ctr = Offset(s.width / 2, r + stroke / 2 + d * 0.02);
    final dotR = d * 0.075;
    final dotY = s.height - dotR - d * 0.02;

    // 값이 0이면 배경 링만 보이므로, 그때는 조금 더 진하게 그려
    // 고장 난 것처럼 보이지 않게 한다.
    final ringBg = quiet
        ? const Color(0x33000000)
        : (v <= 0 ? const Color(0xFFCBDCD3) : T.wash);
    final ringFg = quiet ? T.faint : T.teal;

    c.drawCircle(
        ctr,
        r,
        Paint()
          ..color = ringBg
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke);

    // 아주 작은 값에서 둥근 끝이 점처럼 보이는 것을 막는다
    if (v >= 0.02) {
      c.drawArc(
          Rect.fromCircle(center: ctr, radius: r),
          -1.5708,
          6.2832 * v,
          false,
          Paint()
            ..color = ringFg
            ..style = PaintingStyle.stroke
            ..strokeWidth = stroke
            ..strokeCap = StrokeCap.round);
    }

    c.drawCircle(Offset(s.width / 2, dotY), dotR,
        Paint()..color = quiet ? T.faint : T.stamp);
  }

  @override
  bool shouldRepaint(covariant _RingPainter o) => o.v != v || o.quiet != quiet;
}

/// 경고 박스. 내용은 반드시 질문으로 끝나야 한다.
class NoticeBox extends StatelessWidget {
  final Widget child;
  const NoticeBox({super.key, required this.child});
  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: T.stampWash,
          border: Border.all(color: T.stamp),
          borderRadius: BorderRadius.circular(T.radiusCard),
        ),
        child: child,
      );
}

class InfoBox extends StatelessWidget {
  final Widget child;
  const InfoBox({super.key, required this.child});
  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        decoration: const BoxDecoration(
          color: T.wash,
          border: Border(left: BorderSide(color: T.teal, width: 2)),
        ),
        child: child,
      );
}

/// 다른 화면으로 넘어간다. 화면마다 같은 코드를 반복하지 않으려고 둔다.
void openPage(BuildContext context, Widget page) {
  Navigator.push(context, MaterialPageRoute(builder: (_) => page));
}

/// 뒤로 가기와 제목이 달린 기본 화면 틀.
///
/// 탭 안에서 쓰는 화면(가이드, 기록, 병원 찾기)은 자체 Scaffold 가 없다.
/// 이런 화면을 다른 곳에서 열 때 이 틀로 감싸지 않으면 배경 없이 그려진다.
class SubPage extends StatelessWidget {
  final String title;
  final Widget child;
  final List<Widget>? actions;
  const SubPage(
      {super.key, required this.title, required this.child, this.actions});

  @override
  Widget build(BuildContext context) {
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
        title: Text(title,
            style: const TextStyle(
                fontFamily: T.body,
                fontSize: 14.5,
                fontWeight: FontWeight.w500,
                color: T.ink)),
        titleSpacing: 0,
        actions: actions,
      ),
      body: SafeArea(top: false, child: child),
    );
  }
}

/// 묶음 제목. 화면 안에서 같은 성격의 항목을 나눌 때 쓴다.
class SectionLabel extends StatelessWidget {
  final String text;
  final String? action;
  final VoidCallback? onAction;
  final double top;
  const SectionLabel(this.text,
      {super.key, this.action, this.onAction, this.top = 22});

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.only(top: top, bottom: 8),
        child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(text, style: T.label),
              if (action != null)
                InkWell(
                  onTap: onAction,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 4, vertical: 2),
                    child:
                        Text(action!, style: T.label.copyWith(color: T.teal)),
                  ),
                ),
            ]),
      );
}

/// 아이콘 · 제목 · 한 줄 설명으로 된 메뉴 한 칸.
class MenuTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? sub;
  final VoidCallback onTap;
  final String? badge;
  const MenuTile(
      {super.key,
      required this.icon,
      required this.title,
      required this.onTap,
      this.sub,
      this.badge});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: T.cardGap),
        child: NCard(
          onTap: onTap,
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
                    if (sub != null) ...[
                      const SizedBox(height: 2),
                      Text(sub!, style: T.sub),
                    ],
                  ]),
            ),
            if (badge != null) ...[
              Text(badge!, style: T.label.copyWith(color: T.teal)),
              const SizedBox(width: 6),
            ],
            const Icon(Icons.chevron_right, size: 18, color: T.faint),
          ]),
        ),
      );
}

/// 두 칸씩 놓는 네모 메뉴. 서비스 화면처럼 고를 것이 여럿일 때 쓴다.
class SquareTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String sub;
  final VoidCallback onTap;
  const SquareTile(
      {super.key,
      required this.icon,
      required this.title,
      required this.sub,
      required this.onTap});

  @override
  Widget build(BuildContext context) => NCard(
        onTap: onTap,
        padding: const EdgeInsets.fromLTRB(14, 14, 12, 14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 34,
            height: 34,
            decoration:
                const BoxDecoration(color: T.wash, shape: BoxShape.circle),
            child: Icon(icon, size: 17, color: T.teal),
          ),
          const SizedBox(height: 10),
          Text(title,
              style: const TextStyle(
                  fontFamily: T.body,
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: T.ink)),
          const SizedBox(height: 2),
          Text(sub, style: T.sub, maxLines: 2, overflow: TextOverflow.ellipsis),
        ]),
      );
}

/// 입력칸 공통 모양
InputDecoration nInput(String hint) => InputDecoration(
      hintText: hint,
      hintStyle: T.sub,
      filled: true,
      fillColor: T.card,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
      enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(T.radiusBtn),
          borderSide: const BorderSide(color: T.rule2)),
      focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(T.radiusBtn),
          borderSide: const BorderSide(color: T.teal, width: 1.4)),
      border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(T.radiusBtn),
          borderSide: const BorderSide(color: T.rule2)),
    );

/// 금액을 1,000원 형태로
String won(int v) {
  final s = v.toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
    b.write(s[i]);
  }
  return '${b.toString()}원';
}
