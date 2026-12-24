import 'dart:math';

enum Operation { add, subtract, multiply, divide }

enum MissingPart { answer, leftFactor, rightFactor, divisor }

extension OperationLabel on Operation {
  String get symbol => switch (this) {
        Operation.add => '+',
        Operation.subtract => '−',
        Operation.multiply => '×',
        Operation.divide => '÷',
      };
}

class Problem {
  final int left, right, answer;
  final Operation operation;
  final MissingPart missing;
  const Problem(this.left, this.right, this.answer, this.operation,
      {this.missing = MissingPart.answer});
  String get text => '$left ${operation.symbol} $right';
  int get response => switch (missing) {
        MissingPart.answer => answer,
        MissingPart.leftFactor || MissingPart.divisor => left,
        MissingPart.rightFactor => right,
      };
  String get question => switch (missing) {
        MissingPart.answer => '$text = ?',
        MissingPart.leftFactor => '□ × $right = $answer',
        MissingPart.rightFactor => '$left × □ = $answer',
        MissingPart.divisor => '$answer ÷ □ = $right',
      };
  Problem withMissing(MissingPart part) =>
      Problem(left, right, answer, operation, missing: part);
}

class SessionResult {
  final int correct, total, seconds;
  final DateTime date;
  final bool daily;
  final int? table;
  final String? operation;
  const SessionResult(
    this.correct,
    this.total,
    this.seconds,
    this.date, {
    this.daily = false,
    this.table,
    this.operation,
  });
  Map<String, dynamic> toJson() => {
        'correct': correct,
        'total': total,
        'seconds': seconds,
        'date': date.toIso8601String(),
        'daily': daily,
        'table': table,
        'operation': operation,
      };
  factory SessionResult.fromJson(Map<String, dynamic> json) => SessionResult(
        json['correct'] as int,
        json['total'] as int,
        json['seconds'] as int,
        DateTime.parse(json['date'] as String),
        daily: json['daily'] as bool? ?? false,
        table: json['table'] as int?,
        operation: json['operation'] as String?,
      );
}

abstract interface class ProgressRepository {
  Future<List<SessionResult>> load();
  Future<void> save(SessionResult result);
}

class ProblemGenerator {
  final Random random;
  ProblemGenerator([Random? random]) : random = random ?? Random();
  Problem generate(Operation op, int limit) {
    final a = random.nextInt(limit) + 1;
    final b = random.nextInt(limit) + 1;
    return switch (op) {
      Operation.add => Problem(a, b, a + b, op),
      Operation.subtract => Problem(max(a, b), min(a, b), (a - b).abs(), op),
      Operation.multiply => Problem(a, b, a * b, op),
      Operation.divide => Problem(a * b, b, a, op),
    };
  }
}
