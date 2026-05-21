import 'dart:math';
import 'package:flutter/material.dart';
import 'snake_model.dart';

class SnakePainter extends CustomPainter {
  final SnakeModel game;
  final int columns;
  final int rows;

  SnakePainter({required this.game, required this.columns, required this.rows});

  @override
  void paint(Canvas canvas, Size size) {
    final cw = size.width / columns;
    final ch = size.height / rows;
    _drawBg(canvas, size, cw, ch);
    _drawFood(canvas, cw, ch);
    _drawSnake(canvas, cw, ch);
  }

  void _drawBg(Canvas canvas, Size size, double cw, double ch) {
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height),
        Paint()..color = const Color(0xFF0D1120));
    final gp = Paint()..color = const Color(0xFF1A2035)..strokeWidth = 0.5;
    for (int x = 0; x <= columns; x++) {
      canvas.drawLine(Offset(x * cw, 0), Offset(x * cw, size.height), gp);
    }
    for (int y = 0; y <= rows; y++) {
      canvas.drawLine(Offset(0, y * ch), Offset(size.width, y * ch), gp);
    }
  }

  void _drawSnake(Canvas canvas, double cw, double ch) {
    const pad = 1.5;
    for (int i = 0; i < game.snake.length; i++) {
      final seg = game.snake[i];
      final t = 1.0 - (i / game.snake.length);
      final color = Color.lerp(const Color(0xFF005533), const Color(0xFF00FF88), t * t)!;
      final isHead = i == 0;
      final rect = Rect.fromLTWH(seg.x * cw + pad, seg.y * ch + pad, cw - pad * 2, ch - pad * 2);
      if (isHead) {
        canvas.drawRRect(RRect.fromRectAndRadius(rect.inflate(3), const Radius.circular(4)),
            Paint()..color = const Color(0xFF00FF88).withOpacity(0.25)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6));
      }
      canvas.drawRRect(RRect.fromRectAndRadius(rect, Radius.circular(isHead ? 4 : 3)),
          Paint()..color = color);
      if (isHead) _drawEyes(canvas, seg, game.direction, cw, ch);
    }
  }

  void _drawEyes(Canvas canvas, SnakePoint head, Direction dir, double cw, double ch) {
    final ep = Paint()..color = Colors.white;
    final pp = Paint()..color = const Color(0xFF0A0E1A);
    final cx = head.x * cw + cw / 2;
    final cy = head.y * ch + ch / 2;
    final er = cw * 0.12;
    final off = cw * 0.2;
    final List<Offset> eyes;
    switch (dir) {
      case Direction.right: eyes = [Offset(cx + off, cy - off), Offset(cx + off, cy + off)]; break;
      case Direction.left: eyes = [Offset(cx - off, cy - off), Offset(cx - off, cy + off)]; break;
      case Direction.up: eyes = [Offset(cx - off, cy - off), Offset(cx + off, cy - off)]; break;
      case Direction.down: eyes = [Offset(cx - off, cy + off), Offset(cx + off, cy + off)]; break;
    }
    for (final e in eyes) {
      canvas.drawCircle(e, er, ep);
      canvas.drawCircle(e, er * 0.5, pp);
    }
  }

  void _drawFood(Canvas canvas, double cw, double ch) {
    final f = game.food;
    if (f == null) return;
    final cx = f.x * cw + cw / 2;
    final cy = f.y * ch + ch / 2;
    final r = min(cw, ch) * 0.38;
    canvas.drawCircle(Offset(cx, cy), r * 1.8,
        Paint()..color = const Color(0xFFFF4466).withOpacity(0.35)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8));
    canvas.drawCircle(Offset(cx, cy), r * 1.3,
        Paint()..color = const Color(0xFFFF6680).withOpacity(0.5)..style = PaintingStyle.stroke..strokeWidth = 1);
    canvas.drawCircle(Offset(cx, cy), r,
        Paint()..shader = RadialGradient(colors: [const Color(0xFFFF6688), const Color(0xFFCC2244)])
            .createShader(Rect.fromCircle(center: Offset(cx, cy), radius: r)));
    canvas.drawCircle(Offset(cx - r * 0.3, cy - r * 0.3), r * 0.25,
        Paint()..color = Colors.white.withOpacity(0.5));
    final prog = game.foodProgress;
    if (prog > 0.7) {
      canvas.drawCircle(Offset(cx, cy), r * 1.6,
          Paint()..color = const Color(0xFFFFCC00).withOpacity((prog - 0.7) / 0.3)..style = PaintingStyle.stroke..strokeWidth = 2);
    }
  }

  @override
  bool shouldRepaint(SnakePainter old) => true;
}
