class CalculationStep {
  const CalculationStep({required this.expression, required this.result});

  final String expression;
  final String result;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{'expression': expression, 'result': result};
  }

  factory CalculationStep.fromJson(Map<String, dynamic> json) {
    return CalculationStep(
      expression: (json['expression'] ?? '').toString(),
      result: (json['result'] ?? '').toString(),
    );
  }
}

class CalculationRecord {
  const CalculationRecord({
    required this.id,
    required this.expression,
    required this.result,
    required this.timestamp,
    required this.steps,
    required this.operationTree,
  });

  final String id;
  final String expression;
  final String result;
  final DateTime timestamp;
  final List<CalculationStep> steps;
  final Map<String, dynamic> operationTree;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'expression': expression,
      'result': result,
      'timestamp': timestamp.toIso8601String(),
      'steps': steps.map((step) => step.toJson()).toList(),
      'operationTree': operationTree,
    };
  }

  factory CalculationRecord.fromJson(Map<String, dynamic> json) {
    final rawSteps = (json['steps'] as List<dynamic>? ?? <dynamic>[])
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();

    return CalculationRecord(
      id: (json['id'] ?? '').toString(),
      expression: (json['expression'] ?? '').toString(),
      result: (json['result'] ?? '').toString(),
      timestamp:
          DateTime.tryParse((json['timestamp'] ?? '').toString()) ??
          DateTime.now(),
      steps: rawSteps.map(CalculationStep.fromJson).toList(),
      operationTree: Map<String, dynamic>.from(
        json['operationTree'] as Map? ?? <String, dynamic>{},
      ),
    );
  }
}
