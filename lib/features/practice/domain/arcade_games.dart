import 'dart:math';

typedef ArcadePoint = (int, int);

enum ArcadeDirection {
  up(0, -1),
  down(0, 1),
  left(-1, 0),
  right(1, 0);

  final int dx, dy;
  const ArcadeDirection(this.dx, this.dy);
  ArcadePoint step(ArcadePoint p) => (p.$1 + dx, p.$2 + dy);
  bool opposite(ArcadeDirection other) => dx == -other.dx && dy == -other.dy;
}

class ArcadeQuestion {
  final int left, right;
  const ArcadeQuestion(this.left, this.right);
  int get answer => left * right;
  String get text => '$left × $right = ?';

  factory ArcadeQuestion.random(Random random) =>
      ArcadeQuestion(2 + random.nextInt(8), 2 + random.nextInt(8));

  List<int> choices(Random random) {
    final values = <int>{answer};
    while (values.length < 3) {
      final offset = random.nextInt(15) - 7;
      if (answer + offset > 0) values.add(answer + offset);
    }
    return values.toList()..shuffle(random);
  }
}

/// A perfect maze carved between rooms. Coordinates include walls.
class MathMaze {
  static const width = 9;
  final int height;
  final List<List<bool>> walls;
  final Set<ArcadePoint> gates;
  static const start = (1, 1);
  ArcadePoint get exit => (width - 2, height - 2);
  MathMaze._(this.height, this.walls, this.gates);

  factory MathMaze.generate(Random random) {
    final height = 25 + 2 * random.nextInt(3);
    final exit = (width - 2, height - 2);
    final walls = List.generate(height, (_) => List.filled(width, true));
    void carve(int x, int y) {
      walls[y][x] = false;
      final directions = ArcadeDirection.values.toList()..shuffle(random);
      for (final d in directions) {
        final nx = x + d.dx * 2, ny = y + d.dy * 2;
        if (nx < 1 ||
            ny < 1 ||
            nx >= width - 1 ||
            ny >= height - 1 ||
            !walls[ny][nx]) continue;
        walls[y + d.dy][x + d.dx] = false;
        carve(nx, ny);
      }
    }

    carve(1, 1);
    final queue = <ArcadePoint>[start];
    final previous = <ArcadePoint, ArcadePoint?>{start: null};
    for (int i = 0; i < queue.length; i++) {
      final p = queue[i];
      if (p == exit) break;
      for (final d in ArcadeDirection.values) {
        final n = d.step(p);
        if (n.$1 < 0 ||
            n.$2 < 0 ||
            n.$1 >= width ||
            n.$2 >= height ||
            walls[n.$2][n.$1] ||
            previous.containsKey(n)) continue;
        previous[n] = p;
        queue.add(n);
      }
    }
    final path = <ArcadePoint>[];
    ArcadePoint? cursor = exit;
    while (cursor != null) {
      path.add(cursor);
      cursor = previous[cursor];
    }
    // Place doors on corridor cells along the unique route to the exit.
    final corridors = path.where((p) => p.$1.isEven || p.$2.isEven).toList();
    final count = 6 + random.nextInt(2);
    final gates = <ArcadePoint>{};
    for (var i = 0; i < count; i++) {
      final startIndex = i * corridors.length ~/ count;
      final endIndex = (i + 1) * corridors.length ~/ count;
      gates.add(corridors[startIndex + random.nextInt(endIndex - startIndex)]);
    }
    return MathMaze._(height, walls, gates);
  }

  bool canMove(ArcadePoint p) =>
      p.$1 >= 0 &&
      p.$2 >= 0 &&
      p.$1 < width &&
      p.$2 < height &&
      !walls[p.$2][p.$1];
}

enum SnakeStep { moved, correct, wrong, collision, won, lost }

class AnswerSnake {
  static const size = 12;
  static const goal = 8;
  static const minimumFoodDistance = 4;
  final Random random;
  List<ArcadePoint> body = [];
  Map<ArcadePoint, int> food = {};
  ArcadeDirection direction = ArcadeDirection.right;
  late ArcadeQuestion question;
  int score = 0, lives = 3;
  AnswerSnake(this.random) {
    _resetBody();
    _newFood();
  }

  void _resetBody() {
    body = [(4, 5), (3, 5), (2, 5)];
    direction = ArcadeDirection.right;
  }

  void _newFood() {
    question = ArcadeQuestion.random(random);
    final options = question.choices(random);
    // Measure walking distance through open cells from the head. This gives
    // the player time to steer before reaching any newly spawned answer.
    final occupied = body.toSet();
    final distance = <ArcadePoint, int>{body.first: 0};
    final queue = <ArcadePoint>[body.first];
    for (var i = 0; i < queue.length; i++) {
      final point = queue[i];
      for (final direction in ArcadeDirection.values) {
        final next = direction.step(point);
        if (next.$1 < 0 ||
            next.$2 < 0 ||
            next.$1 >= size ||
            next.$2 >= size ||
            occupied.contains(next) ||
            distance.containsKey(next)) continue;
        distance[next] = distance[point]! + 1;
        queue.add(next);
      }
    }
    final free = [
      for (final entry in distance.entries)
        if (entry.value >= minimumFoodDistance &&
            (entry.key.$1 - body.first.$1).abs() +
                    (entry.key.$2 - body.first.$2).abs() >=
                minimumFoodDistance)
          entry.key,
    ]..shuffle(random);
    food = {for (int i = 0; i < options.length; i++) free[i]: options[i]};
  }

  SnakeStep step(ArcadeDirection nextDirection) {
    if (lives <= 0) return SnakeStep.lost;
    if (score >= goal) return SnakeStep.won;
    if (!direction.opposite(nextDirection)) direction = nextDirection;
    final head = direction.step(body.first);
    final value = food[head];
    final grow = value == question.answer;
    final occupied = grow ? body : body.sublist(0, body.length - 1);
    if (head.$1 < 0 ||
        head.$2 < 0 ||
        head.$1 >= size ||
        head.$2 >= size ||
        occupied.contains(head)) {
      return _lose(SnakeStep.collision);
    }
    if (value != null && !grow) {
      lives = 0;
      return SnakeStep.wrong;
    }
    body.insert(0, head);
    if (!grow) body.removeLast();
    if (grow) {
      score++;
      if (score >= goal) return SnakeStep.won;
      _newFood();
      return SnakeStep.correct;
    }
    return SnakeStep.moved;
  }

  SnakeStep _lose(SnakeStep reason) {
    lives--;
    if (lives == 0) return SnakeStep.lost;
    _resetBody();
    _newFood();
    return reason;
  }
}
