import 'package:calc_app/core/math_engine/math_engine.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class GraphCalculatorViewModel extends ChangeNotifier {
  final MathEngine _engine = MathEngine();

  String expression = 'x^2';
  String minX = '-10';
  String maxX = '10';

  List<FlSpot> points = <FlSpot>[];
  String? error;

  void setExpression(String value) {
    expression = value;
  }

  void buildGraph() {
    final left = double.tryParse(minX.replaceAll(',', '.')) ?? -10;
    final right = double.tryParse(maxX.replaceAll(',', '.')) ?? 10;

    if (left >= right) {
      error = 'Некорректный диапазон';
      points = <FlSpot>[];
      notifyListeners();
      return;
    }

    final step = (right - left) / 300;
    final generated = <FlSpot>[];
    var hadInvalidPoints = false;

    try {
      _engine.parse(expression);
    } on MathEngineException catch (e) {
      points = <FlSpot>[];
      error = e.message;
      notifyListeners();
      return;
    } catch (_) {
      points = <FlSpot>[];
      error = 'Ошибка построения графика';
      notifyListeners();
      return;
    }

    for (var i = 0; i <= 300; i++) {
      final x = left + step * i;

      try {
        final eval = _engine.evaluate(
          expression,
          variables: <String, double>{'x': x},
          trigInDegrees: false,
        );

        if (eval.value.isFinite && eval.value.abs() <= 1e6) {
          generated.add(FlSpot(x, eval.value));
        } else {
          hadInvalidPoints = true;
        }
      } on MathEngineException {
        hadInvalidPoints = true;
      } catch (_) {
        hadInvalidPoints = true;
      }
    }

    if (generated.isEmpty) {
      points = <FlSpot>[];
      error = 'На выбранном диапазоне нет допустимых значений функции';
    } else {
      points = generated;
      error = hadInvalidPoints
          ? 'Часть точек вне области определения и была пропущена'
          : null;
    }

    notifyListeners();
  }
}
