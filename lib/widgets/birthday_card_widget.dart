import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/birthday_model.dart';
import '../utils/constants.dart';
import '../utils/date_utils.dart';

class BirthdayCardWidget extends StatelessWidget {
  const BirthdayCardWidget({
    super.key,
    required this.birthday,
    required this.theme,
    required this.wish,
    required this.sender,
  });

  final Birthday birthday;
  final CardThemeOption theme;
  final String wish;
  final String sender;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(26),
    child: Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: theme.colors,
            ),
          ),
        ),
        CustomPaint(painter: _CardDecorationPainter(accent: theme.accent)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 25),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                children: [
                  Text(
                    '🎈  ✦  🎉',
                    style: TextStyle(
                      fontSize: 24,
                      color: Colors.white.withValues(alpha: .95),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Happy Birthday!',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.pacifico(
                      color: Colors.white,
                      fontSize: 35,
                      shadows: const [
                        Shadow(color: Color(0x66000000), blurRadius: 10),
                      ],
                    ),
                  ),
                ],
              ),
              Column(
                children: [
                  Text(
                    birthday.name,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 31,
                      fontWeight: FontWeight.w800,
                      height: 1.12,
                      shadows: [
                        Shadow(color: Color(0x55000000), blurRadius: 8),
                      ],
                    ),
                  ),
                  const SizedBox(height: 11),
                  Text(
                    'Wishing you a wonderful ${ordinal(ageOnNextBirthday(birthday.dateOfBirth))} birthday!',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 11),
                  Text(
                    wish,
                    textAlign: TextAlign.center,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: .95),
                      fontSize: 14,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
              Column(
                children: [
                  const Text('🎂', style: TextStyle(fontSize: 48)),
                  const SizedBox(height: 3),
                  Text(
                    sender.trim().isEmpty
                        ? 'With love ❤️'
                        : 'With love, ${sender.trim()} ❤️',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _CardDecorationPainter extends CustomPainter {
  const _CardDecorationPainter({required this.accent});

  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    for (var i = 0; i < 38; i++) {
      final x = ((i * 73 + 29) % 359) / 359 * size.width;
      final y = ((i * 97 + 41) % 449) / 449 * size.height;
      paint.color = i % 3 == 0
          ? accent.withValues(alpha: .8)
          : Colors.white.withValues(alpha: .42);
      if (i % 4 == 0) {
        canvas.drawCircle(Offset(x, y), 2.5 + i % 3, paint);
      } else {
        canvas.save();
        canvas.translate(x, y);
        canvas.rotate(i * .24);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: 4, height: 10),
            const Radius.circular(2),
          ),
          paint,
        );
        canvas.restore();
      }
    }

    for (final side in [0.0, size.width]) {
      final balloonCenter = Offset(side == 0 ? 34 : size.width - 34, 112);
      paint.color = accent.withValues(alpha: .72);
      canvas.drawOval(
        Rect.fromCenter(center: balloonCenter, width: 34, height: 45),
        paint,
      );
      final string = Path()
        ..moveTo(balloonCenter.dx, balloonCenter.dy + 23)
        ..quadraticBezierTo(
          balloonCenter.dx + (side == 0 ? 8 : -8),
          balloonCenter.dy + 38,
          balloonCenter.dx,
          balloonCenter.dy + 55,
        );
      canvas.drawPath(
        string,
        Paint()
          ..color = Colors.white.withValues(alpha: .65)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      );
    }

    final starPaint = Paint()..color = accent;
    for (final point in [
      Offset(size.width * .15, size.height * .44),
      Offset(size.width * .83, size.height * .38),
      Offset(size.width * .18, size.height * .75),
      Offset(size.width * .84, size.height * .72),
    ]) {
      _drawStar(canvas, point, 7, starPaint);
    }
  }

  void _drawStar(Canvas canvas, Offset center, double radius, Paint paint) {
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final angle = -math.pi / 2 + i * math.pi / 5;
      final distance = i.isEven ? radius : radius * .42;
      final point = Offset(
        center.dx + distance * math.cos(angle),
        center.dy + distance * math.sin(angle),
      );
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _CardDecorationPainter oldDelegate) =>
      oldDelegate.accent != accent;
}
