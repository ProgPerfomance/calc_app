import 'package:calc_app/presentation/widgets/glass_chart_card.dart';
import 'package:calc_app/view_models/graph_calculator_view_model.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class GraphCalculatorScreen extends StatefulWidget {
  const GraphCalculatorScreen({super.key});

  @override
  State<GraphCalculatorScreen> createState() => _GraphCalculatorScreenState();
}

class _GraphCalculatorScreenState extends State<GraphCalculatorScreen> {
  static const List<_FunctionTemplate> _templates = <_FunctionTemplate>[
    _FunctionTemplate(label: 'x', expression: 'x'),
    _FunctionTemplate(label: 'x²', expression: 'x^2'),
    _FunctionTemplate(label: 'x³', expression: 'x^3'),
    _FunctionTemplate(label: 'sin(x)', expression: 'sin(x)'),
    _FunctionTemplate(label: 'cos(x)', expression: 'cos(x)'),
    _FunctionTemplate(label: 'tan(x)', expression: 'tan(x)'),
    _FunctionTemplate(label: 'sqrt(x)', expression: 'sqrt(x)'),
    _FunctionTemplate(label: 'abs(x)', expression: 'abs(x)'),
    _FunctionTemplate(label: 'log(x)', expression: 'log(x)'),
    _FunctionTemplate(label: 'ln(x)', expression: 'ln(x)'),
  ];

  late final TextEditingController _expressionController;
  late final TextEditingController _minController;
  late final TextEditingController _maxController;

  FlSpot? _selected;

  @override
  void initState() {
    super.initState();
    final vm = context.read<GraphCalculatorViewModel>();
    _expressionController = TextEditingController(text: vm.expression);
    _minController = TextEditingController(text: vm.minX);
    _maxController = TextEditingController(text: vm.maxX);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<GraphCalculatorViewModel>().buildGraph();
    });
  }

  @override
  void dispose() {
    _expressionController.dispose();
    _minController.dispose();
    _maxController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Графический калькулятор')),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[
              Color(0xFFE9F2FF),
              Color(0xFFF7F1FF),
              Color(0xFFEFFAF6),
            ],
          ),
        ),
        child: Consumer<GraphCalculatorViewModel>(
          builder: (context, vm, _) {
            return ListView(
              padding: const EdgeInsets.all(16),
              children: <Widget>[
                TextField(
                  controller: _expressionController,
                  decoration: const InputDecoration(
                    labelText: 'f(x), например: x^3 - 4x',
                  ),
                  onChanged: vm.setExpression,
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _templates
                      .map(
                        (template) => ActionChip(
                          label: Text(template.label),
                          onPressed: () =>
                              _applyTemplate(vm, template.expression),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 10),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: TextField(
                        controller: _minController,
                        decoration: const InputDecoration(labelText: 'X min'),
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        onChanged: (value) => vm.minX = value,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _maxController,
                        decoration: const InputDecoration(labelText: 'X max'),
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        onChanged: (value) => vm.maxX = value,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                FilledButton(
                  onPressed: vm.buildGraph,
                  child: const Text('Построить график'),
                ),
                const SizedBox(height: 14),
                if (vm.error != null)
                  Text(
                    vm.error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                if (vm.points.isNotEmpty)
                  GlassChartCard(
                    height: 380,
                    child: InteractiveViewer(
                      minScale: 1,
                      maxScale: 5,
                      child: LineChart(
                        LineChartData(
                          lineTouchData: LineTouchData(
                            touchTooltipData: LineTouchTooltipData(
                              getTooltipItems: (spots) {
                                return spots
                                    .map(
                                      (spot) => LineTooltipItem(
                                        'x=${spot.x.toStringAsFixed(2)}\ny=${spot.y.toStringAsFixed(2)}',
                                        const TextStyle(color: Colors.white),
                                      ),
                                    )
                                    .toList();
                              },
                            ),
                            touchCallback: (_, response) {
                              final spots = response?.lineBarSpots;
                              final lineBarSpot =
                                  (spots != null && spots.isNotEmpty)
                                  ? spots.first
                                  : null;
                              setState(() {
                                _selected = lineBarSpot == null
                                    ? null
                                    : FlSpot(lineBarSpot.x, lineBarSpot.y);
                              });
                            },
                          ),
                          gridData: FlGridData(
                            show: true,
                            drawVerticalLine: true,
                            drawHorizontalLine: true,
                            getDrawingHorizontalLine: (_) => FlLine(
                              color: const Color(
                                0xFF94A3B8,
                              ).withValues(alpha: 0.25),
                              strokeWidth: 1,
                            ),
                            getDrawingVerticalLine: (_) => FlLine(
                              color: const Color(
                                0xFF94A3B8,
                              ).withValues(alpha: 0.2),
                              strokeWidth: 1,
                            ),
                          ),
                          borderData: FlBorderData(show: false),
                          titlesData: FlTitlesData(
                            rightTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            topTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            leftTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 44,
                                getTitlesWidget: (value, meta) => Text(
                                  value.toStringAsFixed(0),
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Color(0xFF475569),
                                  ),
                                ),
                              ),
                            ),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 28,
                                getTitlesWidget: (value, meta) => Text(
                                  value.toStringAsFixed(0),
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Color(0xFF475569),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          lineBarsData: <LineChartBarData>[
                            LineChartBarData(
                              spots: vm.points,
                              isCurved: true,
                              barWidth: 3,
                              gradient: const LinearGradient(
                                colors: <Color>[
                                  Color(0xFF0EA5E9),
                                  Color(0xFF14B8A6),
                                ],
                              ),
                              dotData: const FlDotData(show: false),
                              belowBarData: BarAreaData(
                                show: true,
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: <Color>[
                                    const Color(
                                      0xFF0EA5E9,
                                    ).withValues(alpha: 0.3),
                                    const Color(
                                      0xFF14B8A6,
                                    ).withValues(alpha: 0.05),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                if (_selected != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      'Точка: x=${_selected!.x.toStringAsFixed(3)}, y=${_selected!.y.toStringAsFixed(3)}',
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  void _applyTemplate(GraphCalculatorViewModel vm, String expression) {
    _expressionController.text = expression;
    _expressionController.selection = TextSelection.fromPosition(
      TextPosition(offset: expression.length),
    );
    vm.setExpression(expression);
    vm.buildGraph();
  }
}

class _FunctionTemplate {
  const _FunctionTemplate({required this.label, required this.expression});

  final String label;
  final String expression;
}
