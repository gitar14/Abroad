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
          Container(color: Colors.white),
          if (showTopCircle)
            const Positioned(
              top: -170,
              left: -154,
              child: _Circle(size: 731, color: Color(0xFFC6E7FF)),
            ),
          if (showBottomCircle)
            const Positioned(
              bottom: -180,
              left: -175,
              child: _Circle(size: 729, color: Color(0xFFE4F3FF)),
            ),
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
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFF0E79C9).withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF0E79C9).withValues(alpha: 0.24)),
      ),
      alignment: Alignment.center,
      child: const Icon(Icons.flight_takeoff, size: 44, color: Color(0xFF0E79C9)),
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
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Color(0x22000000), blurRadius: 18, offset: Offset(0, 10)),
        ],
      ),
      child: Padding(padding: const EdgeInsets.all(24), child: child),
    );
  }
}

class FigmaSectionCard extends StatelessWidget {
  const FigmaSectionCard({super.key, required this.title, required this.subtitle, this.trailing});
  final String title;
  final String subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F8F8),
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [BoxShadow(color: Color(0x11000000), blurRadius: 8, offset: Offset(0, 3))],
      ),
      child: ListTile(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12, height: 1.35)),
        trailing: trailing,
      ),
    );
  }
}

