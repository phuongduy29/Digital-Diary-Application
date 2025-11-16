import 'dart:math';

import 'package:flutter/material.dart';
import 'package:memorygarden/models/diary_entry.dart';
import 'package:memorygarden/theme/app_theme.dart';
import 'package:memorygarden/utils/constants.dart';

class PlantGrowthAnimation extends StatefulWidget {
  final DiaryEntry entry;
  final VoidCallback? onAnimationComplete;
  final bool isNew;

  const PlantGrowthAnimation({
    super.key,
    required this.entry,
    this.onAnimationComplete,
    this.isNew = false,
  });

  @override
  State<PlantGrowthAnimation> createState() => _PlantGrowthAnimationState();
}

class _PlantGrowthAnimationState extends State<PlantGrowthAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _rotateAnimation;
  late Animation<double> _opacityAnimation;
  late Animation<double> _bounceAnimation;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    if (widget.isNew) {
      _controller.forward();
    } else {
      _controller.value = 1.0;
    }
  }

  void _setupAnimations() {
    _controller = AnimationController(
      duration: AppTheme.slowAnimation,
      vsync: this,
    );

    // Scale animation with elastic effect
    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.0, end: 1.2)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 75,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.2, end: 1.0)
            .chain(CurveTween(curve: Curves.elasticOut)),
        weight: 25,
      ),
    ]).animate(_controller);

    // Rotation animation
    _rotateAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: -0.1, end: 0.1)
            .chain(CurveTween(curve: Curves.easeInOut)),
        weight: 50,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.1, end: 0.0)
            .chain(CurveTween(curve: Curves.easeInOut)),
        weight: 50,
      ),
    ]).animate(_controller);

    // Opacity animation
    _opacityAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.5, curve: Curves.easeIn),
      ),
    );

    // Bounce animation for hover effect
    _bounceAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.0, end: 1.05)
            .chain(CurveTween(curve: Curves.easeInOut)),
        weight: 50,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.05, end: 1.0)
            .chain(CurveTween(curve: Curves.easeInOut)),
        weight: 50,
      ),
    ]).animate(_controller);

    // Listen for animation completion
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed && widget.onAnimationComplete != null) {
        widget.onAnimationComplete!();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  EmotionData get emotionData {
    return AppConstants.emotions[widget.entry.emotion] ??
        AppConstants.emotions['neutral']!;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.scale(
          scale: widget.isNew ? _scaleAnimation.value : _bounceAnimation.value,
          child: Transform.rotate(
            angle: _rotateAnimation.value,
            child: Opacity(
              opacity: widget.isNew ? _opacityAnimation.value : 1.0,
              child: _buildPlantContainer(),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPlantContainer() {
    return Container(
      decoration: BoxDecoration(
        color: emotionData.color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: emotionData.color.withOpacity(0.3),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: emotionData.color.withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Background pattern
          _buildBackgroundPattern(),
          
          // Plant emoji
          Text(
            emotionData.plant,
            style: const TextStyle(
              fontSize: 40,
              shadows: [
                Shadow(
                  color: Colors.black26,
                  offset: Offset(2, 2),
                  blurRadius: 4,
                ),
              ],
            ),
          ),

          // Date indicator
          Positioned(
            bottom: 4,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 6,
                vertical: 2,
              ),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.5),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                _formatDate(widget.entry.createdAt),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                ),
              ),
            ),
          ),

          // Growth stage indicator
          if (_shouldShowGrowthStage())
            Positioned(
              top: 4,
              right: 4,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.9),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: emotionData.color.withOpacity(0.3),
                  ),
                ),
                child: Text(
                  _getGrowthStageEmoji(),
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBackgroundPattern() {
    return CustomPaint(
      painter: PlantPatternPainter(
        color: emotionData.color,
        progress: widget.isNew ? _scaleAnimation.value : 1.0,
      ),
      size: const Size.fromRadius(40),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}';
  }

  bool _shouldShowGrowthStage() {
    final daysSinceCreation = DateTime.now().difference(widget.entry.createdAt).inDays;
    return daysSinceCreation >= AppConstants.plantStages[1].daysRequired;
  }

  String _getGrowthStageEmoji() {
    final daysSinceCreation = DateTime.now().difference(widget.entry.createdAt).inDays;
    for (var i = AppConstants.plantStages.length - 1; i >= 0; i--) {
      if (daysSinceCreation >= AppConstants.plantStages[i].daysRequired) {
        return AppConstants.plantStages[i].emoji;
      }
    }
    return AppConstants.plantStages.first.emoji;
  }
}

class PlantPatternPainter extends CustomPainter {
  final Color color;
  final double progress;

  PlantPatternPainter({
    required this.color,
    required this.progress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withOpacity(0.1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = size.width / 2;

    // Draw circular patterns
    for (var i = 0; i < 3; i++) {
      final radius = maxRadius * (0.4 + (i * 0.2)) * progress;
      canvas.drawCircle(center, radius, paint);
    }

    // Draw radiating lines
    for (var i = 0; i < 8; i++) {
      final angle = (i * pi / 4);
      final dx = cos(angle) * maxRadius * progress;
      final dy = sin(angle) * maxRadius * progress;
      
      canvas.drawLine(
        center,
        Offset(center.dx + dx, center.dy + dy),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(PlantPatternPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.progress != progress;
  }
}