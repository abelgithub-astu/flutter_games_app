import 'dart:math';
import 'package:flutter/material.dart';
import 'game_model.dart';

class GamePainter extends CustomPainter {
  final SnakeGame game;
  final int columns;
  final int rows;

  GamePainter({
    required this.game,
    required this.columns,
    required this.rows,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cellW = size.width / columns;
    final cellH = size.height / rows;

    _drawBackground(canvas, size, cellW, cellH);
    _drawFood(canvas, cellW, cellH);
    _drawSnake(canvas, cellW, cellH);
  }

  void _drawBackground(Canvas canvas, Size size, double cellW, double cellH) {
    // Dark grid background
    final bgPaint = Paint()..color = const Color(0xFF0D1120);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    // Subtle grid lines
    final gridPaint = Paint()
      ..color = const Color(0xFF1A2035)
      ..strokeWidth = 0.5;

    for (int x = 0; x <= columns; x++) {
      canvas.drawLine(
        Offset(x * cellW, 0),
        Offset(x * cellW, size.height),
        gridPaint,
      );
    }
    for (int y = 0; y <= rows; y++) {
      canvas.drawLine(
        Offset(0, y * cellH),
        Offset(size.width, y * cellH),
        gridPaint,
      );
    }
  }

  void _drawSnake(Canvas canvas, double cellW, double cellH) {
    final snake = game.snake;
    if (snake.isEmpty) return;

    final padding = 1.5;

    for (int i = 0; i < snake.length; i++) {
      final segment = snake[i];
      final t = 1.0 - (i / snake.length);

      // Color gradient from head (bright) to tail (dim)
      final headColor = const Color(0xFF00FF88);
      final tailColor = const Color(0xFF005533);
      final color = Color.lerp(tailColor, headColor, t * t)!;

      final isHead = i == 0;

      final rect = Rect.fromLTWH(
        segment.x * cellW + padding,
        segment.y * cellH + padding,
        cellW - padding * 2,
        cellH - padding * 2,
      );

      // Glow for head
      if (isHead) {
        final glowPaint = Paint()
          ..color = const Color(0xFF00FF88).withOpacity(0.25)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            rect.inflate(3),
            const Radius.circular(4),
          ),
          glowPaint,
        );
      }

      // Segment body
      final bodyPaint = Paint()..color = color;
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(isHead ? 4 : 3)),
        bodyPaint,
      );

      // Eyes on head
      if (isHead) {
        _drawEyes(canvas, segment, game.direction, cellW, cellH);
      }
    }
  }

  void _drawEyes(Canvas canvas, Point head, Direction dir, double cellW,
      double cellH) {
    final eyePaint = Paint()..color = Colors.white;
    final pupilPaint = Paint()..color = const Color(0xFF0A0E1A);

    final cx = head.x * cellW + cellW / 2;
    final cy = head.y * cellH + cellH / 2;
    final er = cellW * 0.12;
    final offset = cellW * 0.2;

    List<Offset> eyePositions;
    switch (dir) {
      case Direction.right:
        eyePositions = [
          Offset(cx + offset, cy - offset),
          Offset(cx + offset, cy + offset),
        ];
        break;
      case Direction.left:
        eyePositions = [
          Offset(cx - offset, cy - offset),
          Offset(cx - offset, cy + offset),
        ];
        break;
      case Direction.up:
        eyePositions = [
          Offset(cx - offset, cy - offset),
          Offset(cx + offset, cy - offset),
        ];
        break;
      case Direction.down:
        eyePositions = [
          Offset(cx - offset, cy + offset),
          Offset(cx + offset, cy + offset),
        ];
        break;
    }

    for (final pos in eyePositions) {
      canvas.drawCircle(pos, er, eyePaint);
      canvas.drawCircle(pos, er * 0.5, pupilPaint);
    }
  }

  void _drawFood(Canvas canvas, double cellW, double cellH) {
    final food = game.food;
    if (food == null) return;

    final cx = food.x * cellW + cellW / 2;
    final cy = food.y * cellH + cellH / 2;
    final r = min(cellW, cellH) * 0.38;

    // Glow
    final glowPaint = Paint()
      ..color = const Color(0xFFFF4466).withOpacity(0.35)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawCircle(Offset(cx, cy), r * 1.8, glowPaint);

    // Outer ring
    final ringPaint = Paint()
      ..color = const Color(0xFFFF6680).withOpacity(0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawCircle(Offset(cx, cy), r * 1.3, ringPaint);

    // Food body
    final foodPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFFF6688),
          const Color(0xFFCC2244),
        ],
      ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: r));
    canvas.drawCircle(Offset(cx, cy), r, foodPaint);

    // Shine
    final shinePaint = Paint()
      ..color = Colors.white.withOpacity(0.5);
    canvas.drawCircle(Offset(cx - r * 0.3, cy - r * 0.3), r * 0.25, shinePaint);

    // Food timer warning — food blinks when about to respawn
    final progress = game.snakeProgress;
    if (progress > 0.7) {
      final warningPaint = Paint()
        ..color = const Color(0xFFFFCC00).withOpacity((progress - 0.7) / 0.3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;
      canvas.drawCircle(Offset(cx, cy), r * 1.6, warningPaint);
    }
  }

  @override
  bool shouldRepaint(GamePainter oldDelegate) => true;
}
