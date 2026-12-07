import 'package:flutter/material.dart';

class ParrotMascot extends StatelessWidget {
  const ParrotMascot({super.key, this.size = 156});

  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'English Buddy green parrot mascot',
    image: true,
    child: SizedBox.square(
      dimension: size,
      child: CustomPaint(painter: _ParrotPainter()),
    ),
  );
}

class _ParrotPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 160;
    canvas.save();
    canvas.scale(scale);
    final green = Paint()..color = const Color(0xFF58CC02);
    final darkGreen = Paint()..color = const Color(0xFF238B00);
    final white = Paint()..color = Colors.white;
    final orange = Paint()..color = const Color(0xFFFFA726);
    final dark = Paint()..color = const Color(0xFF263238);

    canvas.drawOval(const Rect.fromLTWH(30, 30, 100, 116), green);
    canvas.drawOval(const Rect.fromLTWH(45, 48, 74, 68), white);
    canvas.drawOval(const Rect.fromLTWH(24, 72, 32, 70), darkGreen);
    canvas.drawOval(const Rect.fromLTWH(83, 88, 22, 22), dark);
    canvas.drawCircle(const Offset(106, 70), 5, dark);
    canvas.drawCircle(const Offset(108, 68), 1.6, white);
    final beak = Path()
      ..moveTo(116, 72)
      ..quadraticBezierTo(145, 77, 120, 94)
      ..close();
    canvas.drawPath(beak, orange);
    canvas.drawOval(const Rect.fromLTWH(58, 136, 22, 7), orange);
    canvas.drawOval(const Rect.fromLTWH(91, 136, 22, 7), orange);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
