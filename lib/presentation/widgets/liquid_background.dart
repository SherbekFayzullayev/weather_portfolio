import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';

class LiquidBackground extends StatefulWidget {
  final LinearGradient gradient;

  const LiquidBackground({super.key, required this.gradient});

  @override
  State<LiquidBackground> createState() => _LiquidBackgroundState();
}

class _LiquidBackgroundState extends State<LiquidBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final List<Blob> _blobs = [];
  final int _blobCount = 5;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();

    final random = Random();
    for (int i = 0; i < _blobCount; i++) {
      _blobs.add(
        Blob(
          x: random.nextDouble(),
          y: random.nextDouble(),
          radius: 0.3 + random.nextDouble() * 0.3,
          dx: (random.nextDouble() - 0.5) * 0.002,
          dy: (random.nextDouble() - 0.5) * 0.002,
          colorIndex: i % 2,
        ),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant LiquidBackground oldWidget) {
    super.didUpdateWidget(oldWidget);
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(decoration: BoxDecoration(gradient: widget.gradient)),
        AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            for (var blob in _blobs) {
              blob.update();
            }
            return ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 80, sigmaY: 80),
              child: CustomPaint(
                painter: BlobPainter(
                  blobs: _blobs,
                  colors: widget.gradient.colors,
                ),
                child: Container(),
              ),
            );
          },
        ),
        IgnorePointer(
          child: CustomPaint(size: Size.infinite, painter: StarPainter()),
        ),
      ],
    );
  }
}

class StarPainter extends CustomPainter {
  static final List<Offset> _stars = List.generate(100, (index) {
    final random = Random(index);
    return Offset(random.nextDouble(), random.nextDouble());
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.3);

    for (var star in _stars) {
      canvas.drawCircle(
        Offset(star.dx * size.width, star.dy * size.height),
        1.5,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class Blob {
  double x;
  double y;
  double radius;
  double dx;
  double dy;
  int colorIndex;

  Blob({
    required this.x,
    required this.y,
    required this.radius,
    required this.dx,
    required this.dy,
    required this.colorIndex,
  });

  void update() {
    x += dx;
    y += dy;

    if (x < -0.2 || x > 1.2) dx *= -1;
    if (y < -0.2 || y > 1.2) dy *= -1;
  }
}

class BlobPainter extends CustomPainter {
  final List<Blob> blobs;
  final List<Color> colors;

  BlobPainter({required this.blobs, required this.colors});

  @override
  void paint(Canvas canvas, Size size) {
    for (var blob in blobs) {
      final paint = Paint()
        ..color = colors[blob.colorIndex % colors.length]
        ..style = PaintingStyle.fill;

      canvas.drawCircle(
        Offset(blob.x * size.width, blob.y * size.height),
        blob.radius * size.width,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant BlobPainter oldDelegate) {
    return oldDelegate.colors != colors;
  }
}
