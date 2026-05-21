import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'game_model.dart';
import 'game_painter.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin {
  static const int columns = 20;
  static const int rows = 20;

  late SnakeGame _game;
  Timer? _timer;
  final FocusNode _focusNode = FocusNode();

  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  Offset? _swipeStart;

  @override
  void initState() {
    super.initState();
    _game = SnakeGame(columns: columns, rows: rows);

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pulseController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _startGame() {
    setState(() {
      _game.start();
    });
    _scheduleStep();
  }

  void _scheduleStep() {
    _timer?.cancel();
    _timer = Timer(Duration(milliseconds: _game.speed), () {
      if (!mounted) return;
      setState(() {
        _game.step();
      });
      if (_game.state == GameState.playing) {
        _scheduleStep();
      }
    });
  }

  void _togglePause() {
    setState(() {
      _game.togglePause();
    });
    if (_game.state == GameState.playing) {
      _scheduleStep();
    } else {
      _timer?.cancel();
    }
  }

  void _handleKey(KeyEvent event) {
    if (event is! KeyDownEvent) return;
    switch (event.logicalKey) {
      case LogicalKeyboardKey.arrowUp:
      case LogicalKeyboardKey.keyW:
        _game.setDirection(Direction.up);
        break;
      case LogicalKeyboardKey.arrowDown:
      case LogicalKeyboardKey.keyS:
        _game.setDirection(Direction.down);
        break;
      case LogicalKeyboardKey.arrowLeft:
      case LogicalKeyboardKey.keyA:
        _game.setDirection(Direction.left);
        break;
      case LogicalKeyboardKey.arrowRight:
      case LogicalKeyboardKey.keyD:
        _game.setDirection(Direction.right);
        break;
      case LogicalKeyboardKey.space:
        if (_game.state == GameState.playing ||
            _game.state == GameState.paused) {
          _togglePause();
        } else if (_game.state == GameState.idle ||
            _game.state == GameState.gameOver) {
          _startGame();
        }
        break;
    }
  }

  void _handleSwipeStart(DragStartDetails details) {
    _swipeStart = details.globalPosition;
  }

  void _handleSwipeUpdate(DragUpdateDetails details) {
    if (_swipeStart == null) return;
    final delta = details.globalPosition - _swipeStart!;
    if (delta.distance < 20) return;

    if (delta.dx.abs() > delta.dy.abs()) {
      _game.setDirection(
          delta.dx > 0 ? Direction.right : Direction.left);
    } else {
      _game.setDirection(delta.dy > 0 ? Direction.down : Direction.up);
    }
    _swipeStart = details.globalPosition;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E1A),
      body: SafeArea(
        child: KeyboardListener(
          focusNode: _focusNode,
          onKeyEvent: _handleKey,
          child: Column(
            children: [
              _buildHeader(),
              Expanded(
                child: Center(
                  child: _buildGameArea(),
                ),
              ),
              _buildControls(),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Score
          _buildScoreBox('SCORE', _game.score.toString()),
          // Title
          Column(
            children: [
              Text(
                'SNAKE',
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 8,
                  color: const Color(0xFF00FF88),
                  shadows: [
                    Shadow(
                      color: const Color(0xFF00FF88).withOpacity(0.6),
                      blurRadius: 12,
                    ),
                  ],
                ),
              ),
              Text(
                'LVL ${_game.level}',
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 11,
                  letterSpacing: 4,
                  color: Color(0xFF00CCFF),
                ),
              ),
            ],
          ),
          // High Score
          _buildScoreBox('BEST', _game.highScore.toString()),
        ],
      ),
    );
  }

  Widget _buildScoreBox(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'monospace',
            fontSize: 10,
            letterSpacing: 3,
            color: Color(0xFF4A5568),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontFamily: 'monospace',
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Color(0xFFE2E8F0),
          ),
        ),
      ],
    );
  }

  Widget _buildGameArea() {
    return AspectRatio(
      aspectRatio: columns / rows,
      child: GestureDetector(
        onPanStart: _handleSwipeStart,
        onPanUpdate: _handleSwipeUpdate,
        onTap: () {
          if (_game.state == GameState.idle ||
              _game.state == GameState.gameOver) {
            _startGame();
          } else if (_game.state == GameState.playing ||
              _game.state == GameState.paused) {
            _togglePause();
          }
        },
        child: Container(
          decoration: BoxDecoration(
            border: Border.all(
              color: const Color(0xFF00FF88).withOpacity(0.3),
              width: 1.5,
            ),
            borderRadius: BorderRadius.circular(4),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: Stack(
              children: [
                // Game canvas
                CustomPaint(
                  painter: GamePainter(
                    game: _game,
                    columns: columns,
                    rows: rows,
                  ),
                  child: const SizedBox.expand(),
                ),
                // Overlay states
                if (_game.state == GameState.idle) _buildIdleOverlay(),
                if (_game.state == GameState.paused) _buildPausedOverlay(),
                if (_game.state == GameState.gameOver) _buildGameOverOverlay(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildIdleOverlay() {
    return Container(
      color: const Color(0xCC0A0E1A),
      child: Center(
        child: AnimatedBuilder(
          animation: _pulseAnimation,
          builder: (_, __) => Opacity(
            opacity: _pulseAnimation.value,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  '🐍',
                  style: TextStyle(fontSize: 48),
                ),
                const SizedBox(height: 12),
                const Text(
                  'PRESS START',
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 4,
                    color: Color(0xFF00FF88),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'TAP • SWIPE • WASD',
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 11,
                    letterSpacing: 2,
                    color: const Color(0xFF00CCFF).withOpacity(0.8),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPausedOverlay() {
    return Container(
      color: const Color(0xCC0A0E1A),
      child: const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('⏸', style: TextStyle(fontSize: 40)),
            SizedBox(height: 8),
            Text(
              'PAUSED',
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 20,
                fontWeight: FontWeight.bold,
                letterSpacing: 6,
                color: Color(0xFF00CCFF),
              ),
            ),
            SizedBox(height: 6),
            Text(
              'TAP TO RESUME',
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 11,
                letterSpacing: 3,
                color: Color(0xFF4A5568),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGameOverOverlay() {
    return Container(
      color: const Color(0xDD0A0E1A),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('💀', style: TextStyle(fontSize: 44)),
            const SizedBox(height: 10),
            const Text(
              'GAME OVER',
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 20,
                fontWeight: FontWeight.w900,
                letterSpacing: 4,
                color: Color(0xFFFF4444),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'SCORE: ${_game.score}',
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 16,
                letterSpacing: 2,
                color: Color(0xFFE2E8F0),
              ),
            ),
            if (_game.score == _game.highScore && _game.score > 0)
              const Padding(
                padding: EdgeInsets.only(top: 4),
                child: Text(
                  '⭐ NEW BEST!',
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 13,
                    letterSpacing: 2,
                    color: Color(0xFFFFCC00),
                  ),
                ),
              ),
            const SizedBox(height: 16),
            AnimatedBuilder(
              animation: _pulseAnimation,
              builder: (_, __) => Opacity(
                opacity: _pulseAnimation.value,
                child: const Text(
                  'TAP TO PLAY AGAIN',
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 12,
                    letterSpacing: 3,
                    color: Color(0xFF00FF88),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControls() {
    if (_game.state == GameState.idle || _game.state == GameState.gameOver) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
        child: _buildDPad(),
      );
    }
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Pause button
              _buildActionButton(
                icon: _game.state == GameState.paused
                    ? Icons.play_arrow_rounded
                    : Icons.pause_rounded,
                onTap: _togglePause,
                color: const Color(0xFF00CCFF),
              ),
              // D-pad in middle
              _buildDPad(),
              // Restart button
              _buildActionButton(
                icon: Icons.refresh_rounded,
                onTap: _startGame,
                color: const Color(0xFFFF8844),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required VoidCallback onTap,
    required Color color,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          border: Border.all(color: color.withOpacity(0.5), width: 1.5),
          borderRadius: BorderRadius.circular(12),
          color: color.withOpacity(0.1),
        ),
        child: Icon(icon, color: color, size: 24),
      ),
    );
  }

  Widget _buildDPad() {
    const size = 44.0;
    const color = Color(0xFF00FF88);

    return SizedBox(
      width: size * 3,
      height: size * 3,
      child: Stack(
        children: [
          // Up
          Positioned(
            top: 0,
            left: size,
            child: _dPadButton(Icons.keyboard_arrow_up, Direction.up, size),
          ),
          // Down
          Positioned(
            bottom: 0,
            left: size,
            child: _dPadButton(Icons.keyboard_arrow_down, Direction.down, size),
          ),
          // Left
          Positioned(
            top: size,
            left: 0,
            child: _dPadButton(Icons.keyboard_arrow_left, Direction.left, size),
          ),
          // Right
          Positioned(
            top: size,
            right: 0,
            child:
                _dPadButton(Icons.keyboard_arrow_right, Direction.right, size),
          ),
          // Center decoration
          Positioned(
            top: size,
            left: size,
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: color.withOpacity(0.05),
                border: Border.all(color: color.withOpacity(0.2)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dPadButton(IconData icon, Direction dir, double size) {
    const color = Color(0xFF00FF88);
    return GestureDetector(
      onTap: () => _game.setDirection(dir),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          border: Border.all(color: color.withOpacity(0.3), width: 1),
        ),
        child: Icon(icon, color: color.withOpacity(0.8), size: 22),
      ),
    );
  }
}
