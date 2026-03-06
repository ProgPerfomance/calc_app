import 'package:calc_app/core/math_engine/math_engine.dart';
import 'package:calc_app/data/repositories/history_repository.dart';
import 'package:calc_app/domain/models/calculation_record.dart';
import 'package:flutter/material.dart';

class MainCalculatorViewModel extends ChangeNotifier {
  MainCalculatorViewModel(this._historyRepository) {
    _history = _historyRepository.load();
  }

  final HistoryRepository _historyRepository;
  final MathEngine _engine = MathEngine();

  String _expression = '';
  String _result = '0';
  String? _error;
  List<CalculationRecord> _history = <CalculationRecord>[];

  String get expression => _expression;
  String get result => _result;
  String? get error => _error;
  List<CalculationRecord> get history =>
      List<CalculationRecord>.unmodifiable(_history);

  bool get hasExpression => _expression.trim().isNotEmpty;

  void append(String value) {
    _error = null;
    _expression += value;
    notifyListeners();
  }

  void clear() {
    _expression = '';
    _result = '0';
    _error = null;
    notifyListeners();
  }

  void backspace() {
    if (_expression.isEmpty) {
      return;
    }

    _error = null;
    _expression = _expression.substring(0, _expression.length - 1);
    notifyListeners();
  }

  void applyUnary(String operation) {
    _error = null;

    if (_expression.trim().isEmpty) {
      return;
    }

    switch (operation) {
      case 'sqrt':
        _expression = 'sqrt($_expression)';
        break;
      case 'square':
        _expression = '($_expression)^2';
        break;
      case 'cube':
        _expression = '($_expression)^3';
        break;
      case 'inverse':
        _expression = '1/($_expression)';
        break;
      case 'abs':
        _expression = 'abs($_expression)';
        break;
      default:
        break;
    }

    notifyListeners();
  }

  void appendFunction(String fnName) {
    _error = null;
    _expression += '$fnName(';
    notifyListeners();
  }

  void appendConstant(String constant) {
    _error = null;
    _expression += constant;
    notifyListeners();
  }

  Future<void> evaluate() async {
    final value = _expression.trim();
    if (value.isEmpty) {
      return;
    }

    try {
      final evaluation = _engine.evaluate(value, trigInDegrees: true);
      _result = evaluation.formatted;
      _error = null;

      final record = CalculationRecord(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        expression: value,
        result: evaluation.formatted,
        timestamp: DateTime.now(),
        steps: evaluation.steps
            .map(
              (step) => CalculationStep(
                expression: step.expression,
                result: step.result,
              ),
            )
            .toList(),
        operationTree: evaluation.operationTree,
      );

      await _historyRepository.add(record);
      _history = _historyRepository.load();
    } on MathEngineException catch (e) {
      _error = e.message;
    } catch (_) {
      _error = 'Ошибка вычисления';
    }

    notifyListeners();
  }

  Future<void> clearHistory() async {
    await _historyRepository.clear();
    _history = _historyRepository.load();
    notifyListeners();
  }

  void restoreExpression(String value) {
    _expression = value;
    _error = null;
    notifyListeners();
  }
}
