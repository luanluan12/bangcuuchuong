import 'dart:math' as math;

typedef CaroPoint = (int, int);

CaroPoint chooseCaroMove(Map<CaroPoint, bool> board) =>
    const CaroAi().chooseMove(board);

/// A tactical opponent for an unbounded five-in-a-row board.
class CaroAi {
  static const directions = [(1, 0), (0, 1), (1, 1), (1, -1)];
  static const winScore = 10000000;
  final int depth, width;
  const CaroAi({this.depth = 4, this.width = 10});

  bool wins(Map<CaroPoint, bool> board, CaroPoint p, bool side) {
    for (final (dx, dy) in directions) {
      int count = 1;
      for (final sign in [-1, 1]) {
        for (int n = 1;
            board[(p.$1 + dx * n * sign, p.$2 + dy * n * sign)] == side;
            n++) {
          count++;
        }
      }
      if (count >= 5) return true;
    }
    return false;
  }

  Set<CaroPoint> candidates(Map<CaroPoint, bool> board) {
    if (board.isEmpty) return {(0, 0)};
    final result = <CaroPoint>{};
    for (final p in board.keys) {
      for (int x = -2; x <= 2; x++) {
        for (int y = -2; y <= 2; y++) {
          final q = (p.$1 + x, p.$2 + y);
          if (!board.containsKey(q)) result.add(q);
        }
      }
    }
    return result;
  }

  // Evaluate all five-cell windows passing through a proposed move.
  int potential(Map<CaroPoint, bool> board, CaroPoint p, bool side) {
    const weights = [0, 2, 18, 170, 2400, winScore];
    int total = 0;
    for (final (dx, dy) in directions) {
      int best = 0, sum = 0;
      for (int start = -4; start <= 0; start++) {
        int count = 1;
        bool blocked = false;
        for (int k = start; k < start + 5; k++) {
          if (k == 0) continue;
          final value = board[(p.$1 + dx * k, p.$2 + dy * k)];
          if (value == !side) {
            blocked = true;
            break;
          }
          if (value == side) count++;
        }
        if (!blocked) {
          final score = weights[count];
          best = math.max(best, score);
          sum += score;
        }
      }
      total += best + sum ~/ 4;
    }
    return total;
  }

  List<CaroPoint> ordered(Map<CaroPoint, bool> board, bool side) {
    final scored = <(CaroPoint, int)>[];
    final winning = <CaroPoint>[], blocks = <CaroPoint>[];
    for (final p in candidates(board)) {
      if (wins(board, p, side)) {
        winning.add(p);
        continue;
      }
      if (wins(board, p, !side)) blocks.add(p);
      final attack = potential(board, p, side);
      final defense = potential(board, p, !side);
      scored.add((p, attack * 3 + defense * 2));
    }
    if (winning.isNotEmpty) return winning;
    if (blocks.isNotEmpty) return blocks;
    scored.sort((a, b) => b.$2.compareTo(a.$2));
    return [for (final entry in scored.take(width)) entry.$1];
  }

  int evaluate(Map<CaroPoint, bool> board, bool side) {
    const weights = [0, 1, 12, 130, 1900, winScore];
    int score = 0;
    for (final p in board.keys) {
      for (final (dx, dy) in directions) {
        for (int start = -4; start <= 0; start++) {
          int own = 0, other = 0;
          for (int k = start; k < start + 5; k++) {
            final v = board[(p.$1 + dx * k, p.$2 + dy * k)];
            if (v == side) own++;
            if (v == !side) other++;
          }
          if (other == 0) score += weights[own];
          if (own == 0) score -= weights[other];
        }
      }
    }
    return score;
  }

  int search(Map<CaroPoint, bool> board, bool side, int remaining, int alpha,
      int beta) {
    if (remaining == 0) return evaluate(board, side);
    int best = -winScore * 100;
    for (final p in ordered(board, side)) {
      if (wins(board, p, side)) return winScore + remaining;
      board[p] = side;
      final value = -search(board, !side, remaining - 1, -beta, -alpha);
      board.remove(p);
      best = math.max(best, value);
      alpha = math.max(alpha, value);
      if (alpha >= beta) break;
    }
    return best;
  }

  CaroPoint chooseMove(Map<CaroPoint, bool> position, {bool side = false}) {
    final board = Map<CaroPoint, bool>.of(position);
    final moves = ordered(board, side);
    if (moves.length == 1) return moves.first;
    if (wins(board, moves.first, side)) return moves.first;
    CaroPoint bestMove = moves.first;
    int best = -winScore * 100, alpha = -winScore * 100;
    for (final p in moves) {
      board[p] = side;
      final score = -search(board, !side, depth - 1, -winScore * 100, -alpha);
      board.remove(p);
      if (score > best) {
        best = score;
        bestMove = p;
      }
      alpha = math.max(alpha, score);
    }
    return bestMove;
  }
}
