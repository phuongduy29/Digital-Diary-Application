import 'dart:math';
import 'package:flutter/material.dart';
import 'package:memorygarden/theme/app_theme.dart';

class LoadingAnimation extends StatelessWidget {
  final String? message;
  final double size;

  const LoadingAnimation({
    super.key,
    this.message,
    this.size = 200,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Growing Plant Animation
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.green.withOpacity(0.1),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Rotating Petals
                _buildRotatingPetals(),
                
                // Growing Seedling
                _buildGrowingSeedling(),
              ],
            ),
          ),
          if (message != null) ...[
            const SizedBox(height: 16),
            Text(
              message!,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Colors.green.shade700,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRotatingPetals() {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 2 * 3.14159),
      duration: AppTheme.mediumAnimation * 2,
      builder: (context, value, child) {
        return Transform.rotate(
          angle: value,
          child: child,
        );
      },
      child: CustomPaint(
        size: Size(size * 0.8, size * 0.8),
        painter: PetalsPainter(),
      ),
    );
  }

  Widget _buildGrowingSeedling() {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: AppTheme.mediumAnimation,
      builder: (context, value, child) {
        return Transform.scale(
          scale: value,
          child: const Text(
            '🌱',
            style: TextStyle(fontSize: 40),
          ),
        );
      },
    );
  }
}

class PetalsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.green.withOpacity(0.2)
      ..style = PaintingStyle.fill;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    for (var i = 0; i < 8; i++) {
      final angle = (i * 3.14159 * 2) / 8;
      final path = Path();

      path.moveTo(center.dx, center.dy);
      path.quadraticBezierTo(
        center.dx + radius * 0.7 * cos(angle + 0.2),
        center.dy + radius * 0.7 * sin(angle + 0.2),
        center.dx + radius * cos(angle),
        center.dy + radius * sin(angle),
      );
      path.quadraticBezierTo(
        center.dx + radius * 0.7 * cos(angle - 0.2),
        center.dy + radius * 0.7 * sin(angle - 0.2),
        center.dx,
        center.dy,
      );

      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class GrowingLoadingIndicator extends StatelessWidget {
  final String? message;
  final Color color;
  final double size;

  const GrowingLoadingIndicator({
    super.key,
    this.message,
    this.color = Colors.green,
    this.size = 100,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: size,
            height: size,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Circular Progress Indicator
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.0, end: 1.0),
                  duration: const Duration(seconds: 1),
                  builder: (context, value, child) {
                    return CircularProgressIndicator(
                      value: value,
                      color: color,
                      strokeWidth: 4,
                    );
                  },
                ),
                
                // Growing Plant Emoji
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.0, end: 1.0),
                  duration: const Duration(milliseconds: 500),
                  curve: Curves.easeOut,
                  builder: (context, value, child) {
                    return Transform.scale(
                      scale: value,
                      child: const Text(
                        '🌱',
                        style: TextStyle(fontSize: 32),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          if (message != null) ...[
            const SizedBox(height: 16),
            Text(
              message!,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: color,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// Simple Loading Indicator for quick operations
class SimpleLoadingIndicator extends StatelessWidget {
  final String? message;
  final Color color;

  const SimpleLoadingIndicator({
    super.key,
    this.message,
    this.color = Colors.green,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: color),
          if (message != null) ...[
            const SizedBox(height: 16),
            Text(
              message!,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: color,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
