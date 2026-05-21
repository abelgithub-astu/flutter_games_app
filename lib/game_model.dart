import 'dart:math';

enum Direction { up, down, left, right }

enum GameState { idle, playing, paused, gameOver }

class Point {
  final int x;
  final int y;

  const Point(this.x, this.y);

  @override
  bool operator ==(Object other) =>
      other is Point && other.x == x && other.y == y;

  @override
  int get hashCode => Object.hash(x, y);
}

class SnakeGame {
  final int columns;
  final int rows;

  List<Point> snake = [];
  Point? food;
  Direction direction = Direction.right;
  Direction nextDirection = Direction.right;
  GameState state = GameState.idle;
  int score = 0;
  int highScore = 0;
  int level = 1;
  int _stepsSinceLastFood = 0;

  static const int _foodTimeout = 150; // steps before food respawns

  SnakeGame({required this.columns, required this.rows}) {
    _init();
  }

  void _init() {
    final startX = columns ~/ 2;
    final startY = rows ~/ 2;
    snake = [
      Point(startX, startY),
      Point(startX - 1, startY),
      Point(startX - 2, startY),
    ];
    direction = Direction.right;
    nextDirection = Direction.right;
    score = 0;
    level = 1;
    _stepsSinceLastFood = 0;
    _spawnFood();
  }

  void _spawnFood() {
    final random = Random();
    Point newFood;
    do {
      newFood = Point(
        random.nextInt(columns),
        random.nextInt(rows),
      );
    } while (snake.contains(newFood));
    food = newFood;
    _stepsSinceLastFood = 0;
  }

  void start() {
    _init();
    state = GameState.playing;
  }

  void togglePause() {
    if (state == GameState.playing) {
      state = GameState.paused;
    } else if (state == GameState.paused) {
      state = GameState.playing;
    }
  }

  void setDirection(Direction newDir) {
    // Prevent reversing direction
    if (newDir == Direction.up && direction == Direction.down) return;
    if (newDir == Direction.down && direction == Direction.up) return;
    if (newDir == Direction.left && direction == Direction.right) return;
    if (newDir == Direction.right && direction == Direction.left) return;
    nextDirection = newDir;
  }

  // Returns true if game continues, false if game over
  bool step() {
    if (state != GameState.playing) return false;

    direction = nextDirection;

    final head = snake.first;
    Point newHead;

    switch (direction) {
      case Direction.up:
        newHead = Point(head.x, head.y - 1);
        break;
      case Direction.down:
        newHead = Point(head.x, head.y + 1);
        break;
      case Direction.left:
        newHead = Point(head.x - 1, head.y);
        break;
      case Direction.right:
        newHead = Point(head.x + 1, head.y);
        break;
    }

    // Wall collision
    if (newHead.x < 0 ||
        newHead.x >= columns ||
        newHead.y < 0 ||
        newHead.y >= rows) {
      _endGame();
      return false;
    }

    // Self collision (skip tail since it will move)
    if (snake.sublist(0, snake.length - 1).contains(newHead)) {
      _endGame();
      return false;
    }

    snake.insert(0, newHead);
    _stepsSinceLastFood++;

    if (newHead == food) {
      // Ate food
      score += 10 * level;
      level = (score ~/ 100) + 1;
      _spawnFood();
    } else {
      snake.removeLast();

      // Respawn food if it's been too long
      if (_stepsSinceLastFood >= _foodTimeout) {
        _spawnFood();
      }
    }

    return true;
  }

  void _endGame() {
    state = GameState.gameOver;
    if (score > highScore) {
      highScore = score;
    }
  }

  int get speed {
    // ms per tick — gets faster as level increases
    return max(80, 220 - (level - 1) * 20);
  }

  double get snakeProgress {
    // 0.0 to 1.0 — how long until food times out
    return _stepsSinceLastFood / _foodTimeout;
  }
}
