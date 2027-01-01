import 'package:flutter/material.dart';
import '../theme.dart';

/// NOEV 로고.
///
/// 소문자 n 이 그대로 옆모습의 고양이다. 기둥 위가 귀, 오른쪽 끝이 꼬리다.
/// 강아지는 같은 몸에 접힌 귀와 짧은 꼬리를 단다.
/// 좌표는 로고 원본(SVG)과 같으므로 여기서 모양을 따로 고치지 않는다.
class PetMark extends StatelessWidget {
  final bool dog;
  final double height;
  final Color color;
  final Color eye;
  const PetMark(
      {super.key,
      this.dog = false,
      this.height = 48,
      this.color = T.ink,
      this.eye = T.yellow});
  @override
  Widget build(BuildContext context) => CustomPaint(
      size: Size(height * (dog ? 158 : 134) / 124, height),
      painter: _LogoPainter(false, dog, color, eye));
}

class NoevWordmark extends StatelessWidget {
  final double height;
  final Color color;
  const NoevWordmark({super.key, this.height = 30, this.color = T.ink});
  @override
  Widget build(BuildContext context) => Semantics(
      label: 'NOEV',
      child: CustomPaint(
          size: Size(height * 470 / 124, height),
          painter: _LogoPainter(true, false, color, T.yellow)));
}

/// 강아지의 늘어진 귀. 몸과 같은 계열에서 한 단계 밝은 색이다.
Color earOf(Color body) => Color.lerp(body, const Color(0xFFF0DEC8), 0.42)!;

class _LogoPainter extends CustomPainter {
  final bool word;
  final bool dog;
  final Color color;
  final Color eye;
  _LogoPainter(this.word, this.dog, this.color, this.eye);

  static final _cat = Path()
    ..moveTo(0, 34)
    ..lineTo(1, 13)
    ..cubicTo(1.3, 7, 7, 6, 10, 10)
    ..lineTo(17, 21)
    ..lineTo(24, 21)
    ..lineTo(31, 10)
    ..cubicTo(34, 6, 40, 7, 40, 13)
    ..lineTo(40, 30)
    ..cubicTo(47, 24, 54, 22, 62, 22)
    ..cubicTo(88, 22, 106, 40, 106, 66)
    ..lineTo(106, 110)
    ..cubicTo(106, 119, 99, 124, 89, 124)
    ..cubicTo(79, 124, 72, 119, 72, 110)
    ..lineTo(72, 70)
    ..cubicTo(72, 60, 65, 53, 55, 53)
    ..cubicTo(44, 53, 35, 60, 35, 71)
    ..lineTo(35, 110)
    ..cubicTo(35, 119, 28, 124, 17.5, 124)
    ..cubicTo(7, 124, 0, 119, 0, 110)
    ..close();
  static final _dog = Path()
    ..moveTo(1, 57)
    ..cubicTo(-9, 58, -20, 55, -20, 45)
    ..cubicTo(-20, 37, -13, 33, -5, 32)
    ..lineTo(2, 30)
    ..cubicTo(3, 14, 13, 6, 26, 6)
    ..cubicTo(39, 6, 46, 15, 46, 28)
    ..cubicTo(50, 24, 56, 22, 62, 22)
    ..cubicTo(88, 22, 106, 40, 106, 66)
    ..lineTo(106, 110)
    ..cubicTo(106, 119, 99, 124, 89, 124)
    ..cubicTo(79, 124, 72, 119, 72, 110)
    ..lineTo(72, 70)
    ..cubicTo(72, 60, 65, 53, 55, 53)
    ..cubicTo(44, 53, 35, 60, 35, 71)
    ..lineTo(35, 110)
    ..cubicTo(35, 119, 28, 124, 17.5, 124)
    ..cubicTo(7, 124, 0, 119, 0, 110)
    ..lineTo(0, 64)
    ..close();
  static final _catTail = Path()
    ..moveTo(95, 61)
    ..cubicTo(117, 59, 127.5, 44, 125, 22);
  static final _dogTail = Path()
    ..moveTo(94, 46)
    ..cubicTo(108, 42, 114, 32, 116, 22);
  static final _ear = Path()
    ..moveTo(33, 11)
    ..cubicTo(46, 8, 57, 19, 55, 38)
    ..cubicTo(54, 50, 44, 52, 40, 43)
    ..cubicTo(36, 33, 29, 22, 33, 11)
    ..close();
  static final _o = Path()
    ..moveTo(52, 22)
    ..cubicTo(82, 22, 104, 44, 104, 73)
    ..cubicTo(104, 102, 82, 124, 52, 124)
    ..cubicTo(22, 124, 0, 102, 0, 73)
    ..cubicTo(0, 44, 22, 22, 52, 22)
    ..close()
    ..moveTo(52, 54)
    ..cubicTo(41, 54, 34, 62, 34, 73)
    ..cubicTo(34, 84, 41, 92, 52, 92)
    ..cubicTo(63, 92, 70, 84, 70, 73)
    ..cubicTo(70, 62, 63, 54, 52, 54)
    ..close()
    ..fillType = PathFillType.evenOdd;
  static final _e = Path()
    ..moveTo(52, 22)
    ..cubicTo(82, 22, 103, 43, 103, 72)
    ..cubicTo(103, 79, 99, 83, 92, 83)
    ..lineTo(35, 83)
    ..cubicTo(38, 92, 46, 96, 56, 96)
    ..cubicTo(63, 96, 69, 94, 74, 91)
    ..cubicTo(80, 87, 87, 88, 91, 94)
    ..cubicTo(95, 100, 94, 106, 88, 111)
    ..cubicTo(79, 119, 67, 124, 53, 124)
    ..cubicTo(22, 124, 0, 103, 0, 73)
    ..cubicTo(0, 44, 22, 22, 52, 22)
    ..close()
    ..moveTo(52, 48)
    ..cubicTo(43, 48, 37, 53, 35, 62)
    ..lineTo(69, 62)
    ..cubicTo(67, 53, 61, 48, 52, 48)
    ..close()
    ..fillType = PathFillType.evenOdd;
  static final _v = Path()
    ..moveTo(2, 42)
    ..cubicTo(-3, 31, 3, 22, 15, 22)
    ..cubicTo(23, 22, 29, 26, 32, 34)
    ..lineTo(53, 84)
    ..lineTo(74, 34)
    ..cubicTo(77, 26, 83, 22, 91, 22)
    ..cubicTo(103, 22, 109, 31, 104, 42)
    ..lineTo(74, 110)
    ..cubicTo(70, 119, 63, 124, 53, 124)
    ..cubicTo(43, 124, 36, 119, 32, 110)
    ..close();

  @override
  void paint(Canvas c, Size s) {
    final k = s.height / 124;
    c.scale(k);
    c.translate(dog ? 24 : 0, -2);
    final f = Paint()..color = color;
    c.drawPath(dog ? _dog : _cat, f);
    c.drawPath(
        dog ? _dogTail : _catTail,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = dog ? 15 : 14.5);
    if (dog) c.drawPath(_ear, Paint()..color = earOf(color));
    c.drawCircle(dog ? const Offset(15, 27) : const Offset(14, 39), 6,
        Paint()..color = eye);
    if (!word) return;
    for (final l in [(_o, 141.0), (_e, 256.0), (_v, 363.0)]) {
      c.save();
      c.translate(l.$2, 0);
      c.drawPath(l.$1, f);
      c.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _LogoPainter o) =>
      o.color != color || o.dog != dog || o.eye != eye;
}

/// 로고와 같은 선으로 그린 다른 자세. 빈 화면과 오늘 카드에서 쓴다.
enum Pose { sit, sleep }

class PetPose extends StatelessWidget {
  final Pose pose;
  final bool dog;
  final double height;
  final Color color;
  const PetPose(this.pose,
      {super.key, this.dog = false, this.height = 48, this.color = T.ink});

  @override
  Widget build(BuildContext context) {
    final sleep = pose == Pose.sleep;
    return ExcludeSemantics(
      child: CustomPaint(
          size: Size(height * (sleep ? 144 / 54 : (dog ? 142 : 122) / 118), height),
          painter: _PosePainter(pose, dog, color)),
    );
  }
}

class _PosePainter extends CustomPainter {
  final Pose pose;
  final bool dog;
  final Color color;
  _PosePainter(this.pose, this.dog, this.color);

  static final _catSit = Path()
    ..moveTo(0, 34)
    ..lineTo(1, 13)
    ..cubicTo(1.3, 7, 7, 6, 10, 10)
    ..lineTo(17, 21)
    ..lineTo(24, 21)
    ..lineTo(31, 10)
    ..cubicTo(34, 6, 40, 7, 40, 13)
    ..lineTo(40, 40)
    ..cubicTo(64, 50, 86, 78, 86, 106)
    ..cubicTo(86, 118, 80, 124, 68, 124)
    ..lineTo(14, 124)
    ..cubicTo(6, 124, 2, 119, 3, 111)
    ..lineTo(7, 72)
    ..cubicTo(2, 62, 0, 50, 0, 34)
    ..close();
  static final _dogSit = Path()
    ..moveTo(1, 57)
    ..cubicTo(-9, 58, -20, 55, -20, 45)
    ..cubicTo(-20, 37, -13, 33, -5, 32)
    ..lineTo(2, 30)
    ..cubicTo(3, 14, 13, 6, 26, 6)
    ..cubicTo(39, 6, 46, 15, 46, 28)
    ..lineTo(46, 42)
    ..cubicTo(68, 52, 88, 79, 88, 106)
    ..cubicTo(88, 118, 82, 124, 70, 124)
    ..lineTo(16, 124)
    ..cubicTo(8, 124, 4, 119, 5, 111)
    ..lineTo(8, 78)
    ..cubicTo(6, 70, 3, 64, 1, 57)
    ..close();
  static final _catSitTail = Path()
    ..moveTo(74, 115)
    ..cubicTo(98, 121, 116, 112, 112, 92);
  static final _dogSitTail = Path()
    ..moveTo(76, 114)
    ..cubicTo(94, 117, 106, 108, 108, 95);
  static final _sleep = Path()
    ..moveTo(2, 106)
    ..lineTo(3, 84)
    ..cubicTo(3, 78, 9, 77, 12, 81)
    ..lineTo(19, 92)
    ..lineTo(27, 92)
    ..lineTo(34, 81)
    ..cubicTo(37, 77, 43, 78, 43, 84)
    ..lineTo(44, 90)
    ..cubicTo(60, 74, 86, 69, 108, 76)
    ..cubicTo(134, 84, 148, 104, 141, 118)
    ..cubicTo(139, 123, 134, 124, 128, 124)
    ..lineTo(14, 124)
    ..cubicTo(6, 124, 2, 118, 2, 106)
    ..close();
  static final _sleepEye = Path()
    ..moveTo(9, 108)
    ..quadraticBezierTo(14, 113, 19, 108);

  @override
  void paint(Canvas c, Size s) {
    final sleep = pose == Pose.sleep;
    final k = s.height / (sleep ? 54 : 118);
    c.scale(k);
    c.translate(!sleep && dog ? 22 : 2, sleep ? -70 : -6);
    final f = Paint()..color = color;
    Paint line(Color col, double w) => Paint()
      ..color = col
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = w;
    if (sleep) {
      c.drawPath(_sleep, f);
      c.drawPath(_sleepEye, line(T.yellow, 4));
    } else {
      c.drawPath(dog ? _dogSit : _catSit, f);
      c.drawPath(dog ? _dogSitTail : _catSitTail, line(color, 14.5));
      if (dog) c.drawPath(_LogoPainter._ear, Paint()..color = earOf(color));
      c.drawCircle(Offset(dog ? 15 : 14, dog ? 27 : 39), 6,
          Paint()..color = T.yellow);
    }
  }

  @override
  bool shouldRepaint(covariant _PosePainter o) =>
      o.pose != pose || o.dog != dog || o.color != color;
}
