import 'dart:math';

enum Direction { up, down, left, right }
enum GameState { idle, playing, paused, gameOver }

class SnakePoint {
  final int x;
  final int y;
  const SnakePoint(this.x, this.y);

  @override
  bool operator ==(Object other) =>
      other is SnakePoint && other.x == x && other.y == y;

  @override
  int get hashCode => Object.hash(x, y);
}

class SnakeModel {
  final int columns;
  final int rows;

  List<SnakePoint> snake = [];
  SnakePoint? food;
  Direction direction = Direction.right;
  Direction nextDirection = Direction.right;
  GameState state = GameState.idle;
  int score = 0;
  int highScore = 0;
  int level = 1;
  int _stepsSinceLastFood = 0;
  static const int _foodTimeout = 150;

  SnakeModel({required this.columns, required this.rows}) {
    _init();
  }

  void _init() {
    final sx = columns ~/ 2;
    final sy = rows ~/ 2;
    snake = [SnakePoint(sx, sy), SnakePoint(sx - 1, sy), SnakePoint(sx - 2, sy)];
    direction = Direction.right;
    nextDirection = Direction.right;
    score = 0;
    level = 1;
    _stepsSinceLastFood = 0;
    _spawnFood();
  }

  void _spawnFood() {
    final rng = Random();
    SnakePoint f;
    do {
      f = SnakePoint(rng.nextInt(columns), rng.nextInt(rows));
    } while (snake.contains(f));
    food = f;
    _stepsSinceLastFood = 0;
  }

  void start() { _init(); state = GameState.playing; }

  void togglePause() {
    if (state == GameState.playing) state = GameState.paused;
    else if (state == GameState.paused) state = GameState.playing;
  }

  void setDirection(Direction d) {
    if (d == Direction.up && direction == Direction.down) return;
    if (d == Direction.down && direction == Direction.up) return;
    if (d == Direction.left && direction == Direction.right) return;
    if (d == Direction.right && direction == Direction.left) return;
    nextDirection = d;
  }

  bool step() {
    if (state != GameState.playing) return false;
    direction = nextDirection;
    final head = snake.first;
    SnakePoint nh;
    switch (direction) {
      case Direction.up: nh = SnakePoint(head.x, head.y - 1); break;
      case Direction.down: nh = SnakePoint(head.x, head.y + 1); break;
      case Direction.left: nh = SnakePoint(head.x - 1, head.y); break;
      case Direction.right: nh = SnakePoint(head.x + 1, head.y); break;
    }
    if (nh.x < 0 || nh.x >= columns || nh.y < 0 || nh.y >= rows) {
      _end(); return false;
    }
    if (snake.sublist(0, snake.length - 1).contains(nh)) { _end(); return false; }
    snake.insert(0, nh);
    _stepsSinceLastFood++;
    if (nh == food) {
      score += 10 * level;
      level = (score ~/ 100) + 1;
      _spawnFood();
    } else {
      snake.removeLast();
      if (_stepsSinceLastFood >= _foodTimeout) _spawnFood();
    }
    return true;
  }

  void _end() {
    state = GameState.gameOver;
    if (score > highScore) highScore = score;
  }

  int get speed => max(80, 220 - (level - 1) * 20);
  double get foodProgress => _stepsSinceLastFood / _foodTimeout;
}
