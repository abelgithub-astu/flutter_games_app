import 'dart:math';

enum FocusState { idle, showing, input, success, failure, gameOver }

class FocusModel {
  static const List<String> tileLabels = ['A', 'B', 'C', 'D'];

  List<int> sequence = [];
  int playerIndex = 0;
  FocusState state = FocusState.idle;
  int score = 0;
  int highScore = 0;
  int activeTile = -1; // currently lit tile (-1 = none)
  int mistakes = 0;
  static const int maxMistakes = 3;

  final Random _rng = Random();

  void start() {
    sequence = [];
    playerIndex = 0;
    score = 0;
    mistakes = 0;
    state = FocusState.showing;
    _addStep();
  }

  void _addStep() {
    sequence.add(_rng.nextInt(4));
    playerIndex = 0;
    state = FocusState.showing;
  }

  // Called by the UI to advance the show animation
  void setActiveTile(int tile) {
    activeTile = tile;
  }

  void clearActiveTile() {
    activeTile = -1;
  }

  // Called when showing is done — switch to input mode
  void beginInput() {
    state = FocusState.input;
    playerIndex = 0;
    activeTile = -1;
  }

  // Returns true if correct, false if wrong
  bool tap(int tile) {
    if (state != FocusState.input) return false;

    if (tile == sequence[playerIndex]) {
      activeTile = tile;
      playerIndex++;
      if (playerIndex >= sequence.length) {
        // Completed the sequence!
        score += sequence.length * 10;
        state = FocusState.success;
        if (score > highScore) highScore = score;
      }
      return true;
    } else {
      // Wrong tap
      activeTile = tile;
      mistakes++;
      state = FocusState.failure;
      return false;
    }
  }

  bool get isGameOver => mistakes >= maxMistakes;

  // After success animation, advance to next round
  void nextRound() {
    _addStep();
  }

  // After failure: if game over, set gameOver; else retry same sequence
  void afterFailure() {
    if (isGameOver) {
      state = FocusState.gameOver;
    } else {
      // Retry same sequence
      playerIndex = 0;
      state = FocusState.showing;
    }
  }

  int get round => sequence.length;
  int get remainingLives => maxMistakes - mistakes;

  // Speed increases with round: ms per tile
  int get showSpeed {
    if (round <= 3) return 700;
    if (round <= 6) return 550;
    if (round <= 10) return 420;
    if (round <= 15) return 320;
    return 260;
  }

  int get pauseBetween {
    if (round <= 3) return 300;
    if (round <= 6) return 220;
    return 160;
  }
}
