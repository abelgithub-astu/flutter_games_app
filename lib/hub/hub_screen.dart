import 'package:flutter/material.dart';
import 'game_info.dart';
import '../games/snake/snake_screen.dart';
import '../games/focus/focus_screen.dart';

class HubScreen extends StatefulWidget {
  const HubScreen({super.key});

  @override
  State<HubScreen> createState() => _HubScreenState();
}

class _HubScreenState extends State<HubScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _entryController;

  final List<GameInfo> _games = [
    GameInfo(
      id: 'snake',
      title: 'SNAKE',
      subtitle: 'Classic Arcade',
      emoji: '🐍',
      description: 'Eat, grow, survive.\nDon\'t bite yourself.',
      skill: 'Reflexes · Planning',
      accentColor: const Color(0xFF00FF88),
      bgColor: const Color(0xFF001A0D),
      unlocked: true,
      screenBuilder: (_) => const SnakeScreen(),
    ),
    GameInfo(
      id: 'focus',
      title: 'FOCUS',
      subtitle: 'Memory Sequence',
      emoji: '🧠',
      description: 'Watch. Remember.\nRepeat the pattern.',
      skill: 'Memory · Attention',
      accentColor: const Color(0xFF9B8BFF),
      bgColor: const Color(0xFF0A0616),
      unlocked: true,
      screenBuilder: (_) => const FocusScreen(),
    ),
    GameInfo(
      id: 'coming1',
      title: 'REFLEX',
      subtitle: 'Coming Soon',
      emoji: '⚡',
      description: 'Test your reaction\nspeed under pressure.',
      skill: 'Speed · Precision',
      accentColor: const Color(0xFFFFB800),
      bgColor: const Color(0xFF100A00),
      unlocked: false,
      screenBuilder: (_) => const SizedBox(),
    ),
    GameInfo(
      id: 'coming2',
      title: 'CIPHER',
      subtitle: 'Coming Soon',
      emoji: '🔐',
      description: 'Decode patterns\nbefore time runs out.',
      skill: 'Logic · Speed',
      accentColor: const Color(0xFF00CCFF),
      bgColor: const Color(0xFF000D1A),
      unlocked: false,
      screenBuilder: (_) => const SizedBox(),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
  }

  @override
  void dispose() {
    _entryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF08090F),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            _buildTagline(),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                itemCount: _games.length,
                itemBuilder: (context, i) {
                  return _buildGameCard(_games[i], i);
                },
              ),
            ),
            _buildFooter(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: Color(0xFF00FF88),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'MIND',
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 6,
                      color: Color(0xFFE8D5B7),
                    ),
                  ),
                  const Text(
                    'ARCADE',
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 6,
                      color: Color(0xFF3A3A4A),
                    ),
                  ),
                ],
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFF2A2A3A), width: 1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '${_games.where((g) => g.unlocked).length} GAMES',
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 11,
                letterSpacing: 2,
                color: Color(0xFF4A4A5A),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTagline() {
    return const Padding(
      padding: EdgeInsets.fromLTRB(24, 8, 24, 0),
      child: Text(
        'Train your brain, one game at a time.',
        style: TextStyle(
          fontFamily: 'monospace',
          fontSize: 12,
          color: Color(0xFF3A3A5A),
          letterSpacing: 1,
        ),
      ),
    );
  }

  Widget _buildGameCard(GameInfo game, int index) {
    final delay = index * 0.15;
    return AnimatedBuilder(
      animation: _entryController,
      builder: (context, child) {
        final t = Curves.easeOutCubic.transform(
          ((_entryController.value - delay).clamp(0.0, 1.0 - delay) /
              (1.0 - delay)),
        );
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, 30 * (1 - t)),
            child: child,
          ),
        );
      },
      child: _GameCardWidget(
        game: game,
        onTap: game.unlocked
            ? () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: game.screenBuilder),
                )
            : null,
      ),
    );
  }

  Widget _buildFooter() {
    return const Padding(
      padding: EdgeInsets.all(20),
      child: Text(
        '● MORE GAMES COMING SOON',
        style: TextStyle(
          fontFamily: 'monospace',
          fontSize: 10,
          letterSpacing: 3,
          color: Color(0xFF2A2A3A),
        ),
      ),
    );
  }
}

class _GameCardWidget extends StatefulWidget {
  final GameInfo game;
  final VoidCallback? onTap;

  const _GameCardWidget({required this.game, this.onTap});

  @override
  State<_GameCardWidget> createState() => _GameCardWidgetState();
}

class _GameCardWidgetState extends State<_GameCardWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _hoverCtrl;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _hoverCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _scaleAnim = Tween<double>(begin: 1.0, end: 0.97).animate(
      CurvedAnimation(parent: _hoverCtrl, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _hoverCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final game = widget.game;
    final locked = widget.onTap == null;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: GestureDetector(
        onTapDown: (_) => _hoverCtrl.forward(),
        onTapUp: (_) {
          _hoverCtrl.reverse();
          widget.onTap?.call();
        },
        onTapCancel: () => _hoverCtrl.reverse(),
        child: ScaleTransition(
          scale: _scaleAnim,
          child: Container(
            height: 130,
            decoration: BoxDecoration(
              color: game.bgColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: locked
                    ? const Color(0xFF1E1E2A)
                    : game.accentColor.withOpacity(0.25),
                width: 1.5,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: Stack(
                children: [
                  // Accent glow blob
                  if (!locked)
                    Positioned(
                      right: -20,
                      top: -20,
                      child: Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              game.accentColor.withOpacity(0.15),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                    ),
                  // Content
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        // Emoji badge
                        Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            color: locked
                                ? const Color(0xFF151520)
                                : game.accentColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: locked
                                  ? const Color(0xFF2A2A3A)
                                  : game.accentColor.withOpacity(0.3),
                              width: 1,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              locked ? '🔒' : game.emoji,
                              style: TextStyle(
                                fontSize: locked ? 24 : 30,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 18),
                        // Info
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    game.title,
                                    style: TextStyle(
                                      fontFamily: 'monospace',
                                      fontSize: 18,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 3,
                                      color: locked
                                          ? const Color(0xFF2A2A3A)
                                          : game.accentColor,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: locked
                                          ? const Color(0xFF1A1A2A)
                                          : game.accentColor.withOpacity(0.12),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      game.subtitle,
                                      style: TextStyle(
                                        fontFamily: 'monospace',
                                        fontSize: 8,
                                        letterSpacing: 1,
                                        color: locked
                                            ? const Color(0xFF2A2A3A)
                                            : game.accentColor.withOpacity(0.7),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                game.description,
                                style: TextStyle(
                                  fontFamily: 'monospace',
                                  fontSize: 11,
                                  height: 1.5,
                                  color: locked
                                      ? const Color(0xFF2A2A3A)
                                      : const Color(0xFF6A6A8A),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Icon(
                                    Icons.psychology_outlined,
                                    size: 11,
                                    color: locked
                                        ? const Color(0xFF2A2A3A)
                                        : game.accentColor.withOpacity(0.5),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    game.skill,
                                    style: TextStyle(
                                      fontFamily: 'monospace',
                                      fontSize: 10,
                                      letterSpacing: 1,
                                      color: locked
                                          ? const Color(0xFF2A2A3A)
                                          : game.accentColor.withOpacity(0.5),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        // Arrow
                        if (!locked)
                          Icon(
                            Icons.chevron_right_rounded,
                            color: game.accentColor.withOpacity(0.4),
                            size: 22,
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
