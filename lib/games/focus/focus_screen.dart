import 'dart:async';
import 'package:flutter/material.dart';
import 'focus_model.dart';

// Tile color definitions
const _tileColors = [
  Color(0xFF9B8BFF), // purple — A (top-left)
  Color(0xFF00E5FF), // cyan — B (top-right)
  Color(0xFFFF6B9B), // pink — C (bottom-left)
  Color(0xFFFFD166), // amber — D (bottom-right)
];

const _tileDimColors = [
  Color(0xFF1E1830),
  Color(0xFF001A20),
  Color(0xFF200010),
  Color(0xFF201800),
];

class FocusScreen extends StatefulWidget {
  const FocusScreen({super.key});

  @override
  State<FocusScreen> createState() => _FocusScreenState();
}

class _FocusScreenState extends State<FocusScreen>
    with TickerProviderStateMixin {
  final FocusModel _game = FocusModel();

  late AnimationController _pulseCtrl;
  late Animation<double> _pulse;

  // Per-tile flash controllers
  late List<AnimationController> _tileCtrl;
  late List<Animation<double>> _tileAnim;

  Timer? _seqTimer;
  bool _inputEnabled = false;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800))
      ..repeat(reverse: true);
    _pulse =
        Tween<double>(begin: 0.5, end: 1.0).animate(_pulseCtrl);

    _tileCtrl = List.generate(
      4,
      (_) => AnimationController(
          vsync: this, duration: const Duration(milliseconds: 200)),
    );
    _tileAnim = _tileCtrl
        .map((c) =>
            Tween<double>(begin: 0.0, end: 1.0).animate(c))
        .toList();
  }

  @override
  void dispose() {
    _seqTimer?.cancel();
    _pulseCtrl.dispose();
    for (final c in _tileCtrl) {
      c.dispose();
    }
    super.dispose();
  }

  void _startGame() {
    setState(() => _game.start());
    _playSequence();
  }

  void _playSequence() {
    _inputEnabled = false;
    _seqTimer?.cancel();
    int step = 0;

    void showNext() {
      if (!mounted) return;
      if (step >= _game.sequence.length) {
        // Done showing; allow input
        Future.delayed(Duration(milliseconds: _game.pauseBetween), () {
          if (!mounted) return;
          setState(() {
            _game.beginInput();
            _inputEnabled = true;
          });
        });
        return;
      }
      final tile = _game.sequence[step];
      // Light up
      setState(() => _game.setActiveTile(tile));
      _tileCtrl[tile].forward(from: 0);

      Future.delayed(Duration(milliseconds: _game.showSpeed - _game.pauseBetween), () {
        if (!mounted) return;
        // Dim
        _tileCtrl[tile].reverse();
        setState(() => _game.clearActiveTile());
        step++;
        Future.delayed(Duration(milliseconds: _game.pauseBetween), () {
          showNext();
        });
      });
    }

    // Small delay before starting sequence
    Future.delayed(const Duration(milliseconds: 400), () {
      showNext();
    });
  }

  void _onTileTap(int tile) {
    if (!_inputEnabled || _game.state != FocusState.input) return;
    _inputEnabled = false;

    final correct = _game.tap(tile);
    _tileCtrl[tile].forward(from: 0);

    if (_game.state == FocusState.success) {
      // Correct — flash all tiles green then advance
      Future.delayed(const Duration(milliseconds: 300), () {
        _tileCtrl[tile].reverse();
        Future.delayed(const Duration(milliseconds: 500), () {
          if (!mounted) return;
          setState(() => _game.nextRound());
          _playSequence();
        });
      });
    } else if (_game.state == FocusState.failure) {
      // Wrong tap — flash red briefly
      Future.delayed(const Duration(milliseconds: 400), () {
        _tileCtrl[tile].reverse();
        Future.delayed(const Duration(milliseconds: 300), () {
          if (!mounted) return;
          setState(() => _game.afterFailure());
          if (_game.state == FocusState.showing) {
            _playSequence();
          }
        });
      });
    } else {
      // Partially correct, still in input
      Future.delayed(const Duration(milliseconds: 180), () {
        _tileCtrl[tile].reverse();
        if (mounted) {
          _inputEnabled = true;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0616),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildStatus(),
                    const SizedBox(height: 32),
                    _buildGrid(),
                    const SizedBox(height: 28),
                    _buildLives(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {
              _seqTimer?.cancel();
              Navigator.pop(context);
            },
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                border: Border.all(
                    color: const Color(0xFF9B8BFF).withOpacity(0.3)),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.arrow_back_ios_new_rounded,
                  color: Color(0xFF9B8BFF), size: 16),
            ),
          ),
          const Spacer(),
          Column(
            children: [
              const Text('FOCUS',
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 6,
                    color: Color(0xFF9B8BFF),
                  )),
              Text('MEMORY SEQUENCE',
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 9,
                    letterSpacing: 2,
                    color: const Color(0xFF9B8BFF).withOpacity(0.5),
                  )),
            ],
          ),
          const Spacer(),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            const Text('BEST',
                style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 9,
                    letterSpacing: 2,
                    color: Color(0xFF4A3A6A))),
            Text('${_game.highScore}',
                style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFBBABFF))),
          ]),
        ],
      ),
    );
  }

  Widget _buildStatus() {
    if (_game.state == FocusState.idle) {
      return _idleWidget();
    }
    if (_game.state == FocusState.gameOver) {
      return _gameOverWidget();
    }

    final stateText = switch (_game.state) {
      FocusState.showing => '👁  WATCH THE SEQUENCE',
      FocusState.input => '👆  YOUR TURN',
      FocusState.success => '✅  CORRECT!',
      FocusState.failure => '❌  WRONG!',
      _ => '',
    };

    final stateColor = switch (_game.state) {
      FocusState.input => const Color(0xFF9B8BFF),
      FocusState.success => const Color(0xFF00FF88),
      FocusState.failure => const Color(0xFFFF4466),
      _ => const Color(0xFF5A4A7A),
    };

    return Column(
      children: [
        // Round & score
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _statChip('ROUND', '${_game.round}'),
            const SizedBox(width: 20),
            _statChip('SCORE', '${_game.score}'),
          ],
        ),
        const SizedBox(height: 20),
        // State label
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: Text(
            stateText,
            key: ValueKey(stateText),
            style: TextStyle(
              fontFamily: 'monospace',
              fontSize: 13,
              letterSpacing: 2,
              color: stateColor,
            ),
          ),
        ),
        const SizedBox(height: 8),
        // Progress dots
        if (_game.state == FocusState.input || _game.state == FocusState.success)
          _buildProgressDots(),
      ],
    );
  }

  Widget _statChip(String label, String value) {
    return Column(
      children: [
        Text(label,
            style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 9,
                letterSpacing: 3,
                color: Color(0xFF4A3A6A))),
        Text(value,
            style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Color(0xFFBBABFF))),
      ],
    );
  }

  Widget _buildProgressDots() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(_game.sequence.length, (i) {
        final done = i < _game.playerIndex;
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 2),
          width: 6,
          height: 6,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: done
                ? const Color(0xFF9B8BFF)
                : const Color(0xFF2A1A4A),
          ),
        );
      }),
    );
  }

  Widget _buildGrid() {
    return SizedBox(
      width: 280,
      height: 280,
      child: GridView.count(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        physics: const NeverScrollableScrollPhysics(),
        children: List.generate(4, (i) => _buildTile(i)),
      ),
    );
  }

  Widget _buildTile(int index) {
    final isActive = _game.activeTile == index;
    final isFailure = _game.state == FocusState.failure && isActive;
    final col = _tileColors[index];
    final dimCol = _tileDimColors[index];

    return AnimatedBuilder(
      animation: _tileAnim[index],
      builder: (_, __) {
        final t = _tileAnim[index].value;
        final bgColor = Color.lerp(dimCol, col, t)!;
        final glowOpacity = t * (isFailure ? 0.0 : 0.6);

        return GestureDetector(
          onTap: () => _onTileTap(index),
          child: Container(
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: t > 0.1
                    ? (isFailure
                        ? const Color(0xFFFF4466)
                        : col.withOpacity(0.8))
                    : col.withOpacity(0.2),
                width: 1.5,
              ),
              boxShadow: t > 0.1
                  ? [
                      BoxShadow(
                        color: (isFailure
                                ? const Color(0xFFFF4466)
                                : col)
                            .withOpacity(glowOpacity),
                        blurRadius: 24,
                        spreadRadius: 4,
                      )
                    ]
                  : [],
            ),
            child: Center(
              child: Text(
                FocusModel.tileLabels[index],
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2,
                  color: Color.lerp(
                      col.withOpacity(0.2), Colors.white, t * 0.9),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildLives() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text('LIVES  ',
            style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 10,
                letterSpacing: 3,
                color: Color(0xFF4A3A6A))),
        ...List.generate(FocusModel.maxMistakes, (i) {
          final alive = i < _game.remainingLives;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: Text(alive ? '❤️' : '🖤',
                style: const TextStyle(fontSize: 16)),
          );
        }),
      ],
    );
  }

  Widget _idleWidget() {
    return AnimatedBuilder(
      animation: _pulse,
      builder: (_, __) => Column(
        children: [
          const Text('🧠', style: TextStyle(fontSize: 52)),
          const SizedBox(height: 16),
          const Text('FOCUS',
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 22,
                fontWeight: FontWeight.w900,
                letterSpacing: 8,
                color: Color(0xFF9B8BFF),
              )),
          const SizedBox(height: 8),
          Text('Watch the sequence. Repeat it.',
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 12,
                letterSpacing: 1,
                color: const Color(0xFF6A5A8A).withOpacity(_pulse.value),
              )),
          const SizedBox(height: 4),
          Text('Each round adds one more step.',
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 11,
                letterSpacing: 1,
                color: const Color(0xFF4A3A6A).withOpacity(_pulse.value),
              )),
          const SizedBox(height: 28),
          GestureDetector(
            onTap: _startGame,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
              decoration: BoxDecoration(
                color: const Color(0xFF9B8BFF).withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: const Color(0xFF9B8BFF).withOpacity(0.5 * _pulse.value),
                    width: 1.5),
              ),
              child: const Text('BEGIN',
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 6,
                    color: Color(0xFF9B8BFF),
                  )),
            ),
          ),
        ],
      ),
    );
  }

  Widget _gameOverWidget() {
    return Column(
      children: [
        const Text('💀', style: TextStyle(fontSize: 48)),
        const SizedBox(height: 12),
        const Text('GAME OVER',
            style: TextStyle(
              fontFamily: 'monospace',
              fontSize: 20,
              fontWeight: FontWeight.w900,
              letterSpacing: 4,
              color: Color(0xFFFF4466),
            )),
        const SizedBox(height: 10),
        Text('SCORE: ${_game.score}',
            style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 16,
                letterSpacing: 2,
                color: Color(0xFFBBABFF))),
        Text('ROUNDS: ${_game.round - 1}',
            style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 13,
                letterSpacing: 2,
                color: Color(0xFF6A5A8A))),
        if (_game.score > 0 && _game.score == _game.highScore)
          const Padding(
            padding: EdgeInsets.only(top: 6),
            child: Text('⭐ NEW BEST!',
                style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 13,
                    color: Color(0xFFFFD166))),
          ),
        const SizedBox(height: 24),
        AnimatedBuilder(
          animation: _pulse,
          builder: (_, __) => GestureDetector(
            onTap: _startGame,
            child: Opacity(
              opacity: _pulse.value,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFF9B8BFF).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: const Color(0xFF9B8BFF).withOpacity(0.4), width: 1.5),
                ),
                child: const Text('PLAY AGAIN',
                    style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 4,
                        color: Color(0xFF9B8BFF))),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
