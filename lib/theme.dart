import 'package:flutter/material.dart';

/// NOEV 디자인 토큰
/// 바탕은 흰색, 글자와 버튼은 남색, 강조는 노랑 하나다.
/// 강아지와 고양이가 잘 구분하는 두 색(파랑·노랑)에서 가져왔다.
/// stamp(붉은색)는 언제나 건강 신호이므로 강조나 장식에 쓰지 않는다.
class T {
  static const appBg = Color(0xFFFFFFFF);
  static const card = Color(0xFFF0F6FE);
  static const ink = Color(0xFF1B2559);
  static const soft = Color(0xFF465079);
  static const faint = Color(0xFF5F6890);
  static const teal = ink; // 예전 이름. 화면 코드가 함께 쓴다.
  static const deep = ink;
  static const wash = Color(0xFFCFE6FF);
  static const yellow = Color(0xFFFFC93C);
  static const yellowWash = Color(0xFFFFEDB8);
  static const stamp = Color(0xFFB93A1C);
  static const stampWash = Color(0xFFFDEBE4);
  static const stampInk = Color(0xFF8A2A13);
  static const gold = Color(0xFF7A5A00);
  static const rule = Color(0xFFDCE4F1);
  static const rule2 = Color(0xFFBECADF);
  static const onInk = Color(0xFFFFFFFF);
  static const onInkSoft = Color(0xFFD5DEF7);

  /// 제목 글꼴은 굵은 파일을 따로 등록해 둔 것이라 fontWeight 를 주지 않는다.
  static const disp = 'NoevDisp';
  static const body = 'Noev';
  static const mono = 'Noev';

  // 타이포 스케일. 본문 16, 보조 15, 가장 작은 글자 14.
  static const h1 = TextStyle(
      fontFamily: disp, fontSize: 26, height: 1.32, letterSpacing: -0.8, color: ink);
  static const h2 = TextStyle(
      fontFamily: disp, fontSize: 22, height: 1.35, letterSpacing: -0.6, color: ink);
  static const h3 = TextStyle(
      fontFamily: disp, fontSize: 18, height: 1.4, letterSpacing: -0.3, color: ink);
  static const bodyM = TextStyle(
      fontFamily: body, fontSize: 16.5, height: 1.6, color: ink);
  static const bodyS = TextStyle(
      fontFamily: body, fontSize: 16, height: 1.6, color: soft);
  static const sub = TextStyle(
      fontFamily: body, fontSize: 15, height: 1.55, color: soft);
  static const label = TextStyle(
      fontFamily: body, fontWeight: FontWeight.w700, fontSize: 15, color: soft);
  static const numStyle = TextStyle(
      fontFamily: disp, fontSize: 29, letterSpacing: -0.8, color: ink);
  static const fine = TextStyle(
      fontFamily: body, fontSize: 14, height: 1.55, color: faint);

  // 레이아웃 토큰
  static const screenPad = EdgeInsets.symmetric(horizontal: 20);
  static const cardPad = EdgeInsets.all(18);
  static const cardGap = 10.0;
  static const radiusCard = 20.0;
  static const radiusBtn = 14.0;

  static ThemeData theme() => ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: appBg,
        fontFamily: body,
        colorScheme: ColorScheme.fromSeed(
          seedColor: teal,
          primary: teal,
          onPrimary: onInk,
          surface: appBg,
        ),
        splashFactory: InkRipple.splashFactory,
        snackBarTheme: const SnackBarThemeData(
          backgroundColor: ink,
          behavior: SnackBarBehavior.floating,
          contentTextStyle: TextStyle(
              fontFamily: body,
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: onInk),
        ),
      );
}

/// 한글은 낱말 중간에서 줄이 바뀌면 읽기 어렵다.
/// 글자 사이에 보이지 않는 이음표를 넣어 띄어쓰기에서만 줄이 바뀌게 한다.
/// 아주 긴 낱말은 화면을 넘지 않도록 그대로 둔다.
String keepWords(String s) => s.splitMapJoin(RegExp(r'\S+'),
    onMatch: (m) => m[0]!.length > 12
        ? m[0]!
        : m[0]!.characters.join('\u2060'));

class KoText extends StatelessWidget {
  final String data;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;
  const KoText(this.data,
      {super.key, this.style, this.textAlign, this.maxLines, this.overflow});
  @override
  Widget build(BuildContext context) => Text(keepWords(data),
      semanticsLabel: data,
      style: style,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow);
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
        border: selected || border != null || dashed
            ? Border.all(
                color: border ?? (selected ? T.ink : T.rule),
                width: selected ? 2 : 1.5)
            : null,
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
          foregroundColor: secondary ? T.ink : (fg ?? T.onInk),
          disabledForegroundColor: T.onInk,
          padding: const EdgeInsets.symmetric(vertical: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(T.radiusBtn),
            side: secondary
                ? const BorderSide(color: T.rule2, width: 1.5)
                : BorderSide.none,
          ),
        ),
        child: Text(label,
            style: const TextStyle(
                fontFamily: T.body, fontSize: 16.5, fontWeight: FontWeight.w700)),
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
        margin: const EdgeInsets.only(right: 7, bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: on ? T.ink : T.appBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: on ? T.ink : T.rule2, width: 1.5),
        ),
        child: Text(label,
            style: TextStyle(
                fontFamily: T.body,
                fontSize: 15.5,
                fontWeight: FontWeight.w500,
                color: on ? T.onInk : T.ink)),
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
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
            color: T.wash, borderRadius: BorderRadius.circular(8)),
        child: Text(label,
            style: const TextStyle(
                fontFamily: T.body, fontSize: 14.5, fontWeight: FontWeight.w500, color: T.ink)),
      );
}

/// 진행률 링.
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
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: T.stampWash,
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
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: T.yellowWash,
          borderRadius: BorderRadius.circular(T.radiusCard),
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
          icon: const Icon(Icons.arrow_back, color: T.ink, size: 24),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(title,
            style: const TextStyle(
                fontFamily: T.body,
                fontSize: 18,
                fontWeight: FontWeight.w700,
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
      {super.key, this.action, this.onAction, this.top = 30});

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.only(top: top, bottom: 10),
        child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(text, style: T.h3),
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
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: T.rule))),
          child: Row(children: [
            Icon(icon, size: 24, color: T.ink),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(
                            fontFamily: T.body, fontSize: 17, fontWeight: FontWeight.w700, color: T.ink)),
                    if (sub != null) ...[
                      const SizedBox(height: 2),
                      KoText(sub!, style: T.sub),
                    ],
                  ]),
            ),
            if (badge != null) ...[
              Text(badge!, style: T.label.copyWith(color: T.teal)),
              const SizedBox(width: 6),
            ],
            const Icon(Icons.chevron_right, size: 22, color: T.faint),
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
      fillColor: T.appBg,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(T.radiusBtn),
          borderSide: const BorderSide(color: T.rule2, width: 1.5)),
      focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(T.radiusBtn),
          borderSide: const BorderSide(color: T.teal, width: 2)),
      border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(T.radiusBtn),
          borderSide: const BorderSide(color: T.rule2, width: 1.5)),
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
