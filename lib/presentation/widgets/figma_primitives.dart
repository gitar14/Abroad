import 'package:flutter/material.dart';

class FigmaGradientScaffold extends StatelessWidget {
  const FigmaGradientScaffold({
    super.key,
    required this.child,
    this.showTopCircle = true,
    this.showBottomCircle = true,
  });

  final Widget child;
  final bool showTopCircle;
  final bool showBottomCircle;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFFF8FCFF),
                  Color(0xFFDFF0FF),
                  Color(0xFFA6CEF0)
                ],
                stops: [0, 0.48, 1],
              ),
            ),
            child: SizedBox.expand(),
          ),
          if (showTopCircle)
            const Positioned(
                top: -210,
                left: -220,
                child: _Circle(size: 620, color: Color(0x55FFFFFF))),
          if (showBottomCircle)
            const Positioned(
                bottom: -160,
                right: -230,
                child: _Circle(size: 640, color: Color(0x44FFFFFF))),
          SafeArea(child: child),
        ],
      ),
    );
  }
}

class _Circle extends StatelessWidget {
  const _Circle({required this.size, required this.color});
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }
}

class FigmaLogoPlaceholder extends StatelessWidget {
  const FigmaLogoPlaceholder({super.key, this.width = 229, this.height = 112});
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: Image.asset(
        'assets/images/abroad_logo.png',
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) =>
            CustomPaint(painter: _AbroadLogoPainter()),
      ),
    );
  }
}

class FigmaPanelCard extends StatelessWidget {
  const FigmaPanelCard({super.key, required this.child, this.width = 314});
  final Widget child;
  final double width;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.42),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white.withValues(alpha: 0.34)),
        boxShadow: const [
          BoxShadow(
              color: Color(0x14000000), blurRadius: 24, offset: Offset(0, 12)),
        ],
      ),
      child: Padding(padding: const EdgeInsets.all(24), child: child),
    );
  }
}

class FigmaSectionCard extends StatelessWidget {
  const FigmaSectionCard(
      {super.key,
      required this.title,
      required this.subtitle,
      this.trailing,
      this.onTap});
  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF6FF),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFB8DCF7)),
        boxShadow: const [
          BoxShadow(
              color: Color(0x0F000000), blurRadius: 10, offset: Offset(0, 4))
        ],
      ),
      child: ListTile(
        onTap: onTap,
        title: Text(title,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
        subtitle:
            Text(subtitle, style: const TextStyle(fontSize: 12, height: 1.35)),
        trailing: trailing,
      ),
    );
  }
}

class AbroadPageHeader extends StatelessWidget {
  const AbroadPageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(
                      fontSize: 24, fontWeight: FontWeight.w800)),
              if (subtitle != null) ...[
                const SizedBox(height: 4),
                Text(subtitle!,
                    style: const TextStyle(
                        fontSize: 12, color: Color(0xFF567184))),
              ],
            ],
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}

class FeaturePill extends StatelessWidget {
  const FeaturePill({super.key, required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: const Color(0xFF3D82E6)),
          const SizedBox(width: 6),
          Text(label,
              style:
                  const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class BlueLineIllustration extends StatelessWidget {
  const BlueLineIllustration(
      {super.key, required this.variant, this.height = 300});

  final int variant;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(painter: _BlueLineIllustrationPainter(variant)),
    );
  }
}

class _AbroadLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final ink = Paint()
      ..color = const Color(0xFF203D44)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    final fill = Paint()..color = const Color(0xFF85BBD7);
    final center = Offset(size.width * 0.33, size.height * 0.52);
    final radius = size.height * 0.25;

    canvas.drawCircle(center, radius, fill);
    canvas.drawCircle(center, radius, ink);
    canvas.drawArc(Rect.fromCircle(center: center, radius: radius * 1.22), 2.4,
        2.1, false, ink);
    canvas.drawLine(center.translate(-radius * 0.8, 0),
        center.translate(radius * 0.8, 0), ink);
    canvas.drawLine(
        center.translate(0, -radius), center.translate(0, radius), ink);
    canvas.drawOval(
        Rect.fromCenter(
            center: center, width: radius * 0.9, height: radius * 2),
        ink);

    final land = Paint()
      ..color = const Color(0xFF203D44).withValues(alpha: 0.86);
    canvas.drawOval(
        Rect.fromLTWH(center.dx - 20, center.dy - 13, 24, 16), land);
    canvas.drawOval(Rect.fromLTWH(center.dx + 2, center.dy + 1, 20, 13), land);
    canvas.drawOval(
        Rect.fromLTWH(center.dx - 10, center.dy + 13, 17, 11), land);

    final plane = Path()
      ..moveTo(center.dx + radius * 0.35, center.dy - radius * 1.1)
      ..lineTo(center.dx + radius * 1.2, center.dy - radius * 1.65)
      ..lineTo(center.dx + radius * 0.92, center.dy - radius * 0.7)
      ..close();
    canvas.drawPath(plane, Paint()..color = const Color(0xFF203D44));

    final textPainter = TextPainter(
      text: const TextSpan(
        text: 'abroad',
        style: TextStyle(
            color: Color(0xFF203D44),
            fontSize: 36,
            fontWeight: FontWeight.w500),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(canvas, Offset(size.width * 0.43, size.height * 0.34));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _BlueLineIllustrationPainter extends CustomPainter {
  const _BlueLineIllustrationPainter(this.variant);
  final int variant;

  @override
  void paint(Canvas canvas, Size size) {
    final blue = Paint()
      ..color = const Color(0xFF3D82E6)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final lightBlue = Paint()
      ..color = const Color(0x663D82E6)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final fill = Paint()..color = const Color(0x263D82E6);
    final solid = Paint()..color = const Color(0xFF3D82E6);
    final cx = size.width / 2;
    final base = size.height * 0.62;

    void person(double x, double y, {bool bag = false}) {
      canvas.drawCircle(Offset(x, y - 92), 22, blue);
      canvas.drawLine(Offset(x, y - 70), Offset(x, y - 8), blue);
      canvas.drawLine(Offset(x - 44, y - 45), Offset(x + 43, y - 45), blue);
      canvas.drawLine(Offset(x, y - 8), Offset(x - 28, y + 56), blue);
      canvas.drawLine(Offset(x, y - 8), Offset(x + 34, y + 52), blue);
      canvas.drawOval(
          Rect.fromCenter(
              center: Offset(x - 31, y + 61), width: 34, height: 14),
          blue);
      canvas.drawOval(
          Rect.fromCenter(
              center: Offset(x + 38, y + 57), width: 34, height: 14),
          blue);
      if (bag) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(x + 38, y - 35, 52, 42), const Radius.circular(6)),
          blue,
        );
      }
    }

    void robot(double x, double y) {
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(x - 28, y - 76, 56, 58), const Radius.circular(12)),
          fill);
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(x - 28, y - 76, 56, 58), const Radius.circular(12)),
          blue);
      canvas.drawCircle(Offset(x - 10, y - 48), 3, solid);
      canvas.drawCircle(Offset(x + 10, y - 48), 3, solid);
      canvas.drawLine(Offset(x - 10, y - 34), Offset(x + 10, y - 34), blue);
      canvas.drawLine(Offset(x, y - 82), Offset(x, y - 100), blue);
      canvas.drawCircle(Offset(x, y - 104), 4, solid);
      canvas.drawLine(Offset(x - 28, y - 38), Offset(x - 52, y - 20), blue);
      canvas.drawLine(Offset(x + 28, y - 38), Offset(x + 52, y - 20), blue);
    }

    if (variant == 0) {
      person(cx, base, bag: false);
      canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(cx - 82, base - 165, 48, 62),
              const Radius.circular(4)),
          blue);
      canvas.drawLine(
          Offset(cx + 56, base - 150), Offset(cx + 120, base - 175), lightBlue);
      canvas.drawCircle(Offset(cx - 102, base + 45), 13, fill);
      canvas.drawCircle(Offset(cx + 112, base + 34), 15, fill);
    } else if (variant == 1) {
      person(cx - 75, base + 30);
      robot(cx + 80, base - 10);
      canvas.drawLine(
          Offset(cx - 35, base - 88), Offset(cx + 43, base - 88), lightBlue);
      canvas.drawCircle(Offset(cx + 26, base - 125), 4, solid);
      canvas.drawCircle(Offset(cx + 42, base - 135), 4, solid);
      canvas.drawCircle(Offset(cx + 58, base - 124), 4, solid);
    } else if (variant == 2) {
      canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(cx - 130, base - 135, 120, 86),
              const Radius.circular(8)),
          fill);
      canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(cx - 130, base - 135, 120, 86),
              const Radius.circular(8)),
          blue);
      canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(cx + 8, base - 128, 122, 96),
              const Radius.circular(8)),
          fill);
      canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(cx + 8, base - 128, 122, 96),
              const Radius.circular(8)),
          blue);
      person(cx - 72, base + 35);
      person(cx + 64, base + 25);
      canvas.drawPath(
          Path()
            ..moveTo(cx - 4, base + 18)
            ..lineTo(cx + 52, base + 35)
            ..lineTo(cx + 8, base + 52)
            ..close(),
          blue);
    } else if (variant == 3) {
      person(cx, base + 15);
      canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(cx - 120, base + 28, 52, 42),
              const Radius.circular(4)),
          blue);
      canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(cx + 85, base + 35, 46, 36),
              const Radius.circular(18)),
          blue);
      canvas.drawCircle(Offset(cx - 95, base + 49), 8, blue);
      canvas.drawCircle(Offset(cx - 76, base + 49), 8, blue);
    } else {
      person(cx - 6, base + 12, bag: true);
      canvas.drawLine(
          Offset(cx + 70, base - 125), Offset(cx + 128, base - 156), lightBlue);
      canvas.drawPath(
          Path()
            ..moveTo(cx + 128, base - 156)
            ..lineTo(cx + 108, base - 154)
            ..lineTo(cx + 122, base - 140),
          solid);
      canvas.drawCircle(Offset(cx - 94, base - 65), 7, fill);
      canvas.drawCircle(Offset(cx - 118, base - 42), 5, fill);
    }
  }

  @override
  bool shouldRepaint(covariant _BlueLineIllustrationPainter oldDelegate) {
    return oldDelegate.variant != variant;
  }
}
