import 'package:calc_app/presentation/screens/history_screen.dart';
import 'package:calc_app/view_models/main_calculator_view_model.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class MainCalculatorScreen extends StatelessWidget {
  const MainCalculatorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const pageBg = Color(0xFFF3F5F8);

    return Scaffold(
      backgroundColor: pageBg,
      appBar: AppBar(
        title: const Text('Калькулятор'),
        backgroundColor: pageBg,
        surfaceTintColor: Colors.transparent,
        actions: <Widget>[
          IconButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const HistoryScreen()),
              );
            },
            icon: const Icon(Icons.history),
          ),
        ],
      ),
      body: Consumer<MainCalculatorViewModel>(
        builder: (context, vm, _) {
          return SafeArea(
            child: Column(
              children: <Widget>[
                Expanded(
                  flex: 3,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 6, 14, 8),
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: const <BoxShadow>[
                          BoxShadow(
                            color: Color(0x14000000),
                            blurRadius: 20,
                            offset: Offset(0, 10),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(16),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          return SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            reverse: true,
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                minWidth: constraints.maxWidth,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: <Widget>[
                                  Text(
                                    vm.expression.isEmpty ? '0' : vm.expression,
                                    style: const TextStyle(
                                      color: Color(0xFF64748B),
                                      fontSize: 24,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    vm.result,
                                    style: const TextStyle(
                                      color: Color(0xFF0F172A),
                                      fontSize: 44,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  if (vm.error != null) ...<Widget>[
                                    const SizedBox(height: 8),
                                    Text(
                                      vm.error!,
                                      style: const TextStyle(
                                        color: Color(0xFFDC2626),
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
                Expanded(
                  flex: 7,
                  child: GridView.builder(
                    padding: const EdgeInsets.fromLTRB(12, 2, 12, 12),
                    physics: const BouncingScrollPhysics(),
                    itemCount: _keys.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 5,
                          mainAxisSpacing: 9,
                          crossAxisSpacing: 9,
                          childAspectRatio: 1.02,
                        ),
                    itemBuilder: (context, index) {
                      final key = _keys[index];
                      return _CalcKeyButton(
                        label: key.label,
                        type: key.type,
                        onTap: () => _handleTap(key, vm),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _handleTap(_CalculatorKey key, MainCalculatorViewModel vm) {
    switch (key.label) {
      case 'C':
        vm.clear();
        return;
      case '⌫':
        vm.backspace();
        return;
      case '=':
        vm.evaluate();
        return;
      case 'sqrt':
        vm.applyUnary('sqrt');
        return;
      case 'x²':
        vm.applyUnary('square');
        return;
      case 'x³':
        vm.applyUnary('cube');
        return;
      case '1/x':
        vm.applyUnary('inverse');
        return;
      case 'abs':
        vm.applyUnary('abs');
        return;
      default:
        vm.append(key.value);
    }
  }
}

enum _KeyType { number, operator, function, utility, equal }

class _CalculatorKey {
  const _CalculatorKey({
    required this.label,
    required this.value,
    required this.type,
  });

  final String label;
  final String value;
  final _KeyType type;
}

class _CalcKeyButton extends StatelessWidget {
  const _CalcKeyButton({
    required this.label,
    required this.type,
    required this.onTap,
  });

  final String label;
  final _KeyType type;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final style = _styleFor(type);

    return Material(
      color: style.background,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        splashColor: Colors.black.withValues(alpha: 0.07),
        onTap: onTap,
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Text(
                label,
                style: TextStyle(
                  color: style.foreground,
                  fontSize: label.length > 2 ? 18 : 26,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  _ButtonStyle _styleFor(_KeyType type) {
    return switch (type) {
      _KeyType.utility => const _ButtonStyle(
        background: Color(0xFFE6EAF0),
        foreground: Color(0xFF334155),
      ),
      _KeyType.operator => const _ButtonStyle(
        background: Color(0xFFE5ECFF),
        foreground: Color(0xFF1D4ED8),
      ),
      _KeyType.equal => const _ButtonStyle(
        background: Color(0xFF0F766E),
        foreground: Colors.white,
      ),
      _KeyType.function => const _ButtonStyle(
        background: Color(0xFFE8F7F3),
        foreground: Color(0xFF0F766E),
      ),
      _KeyType.number => const _ButtonStyle(
        background: Colors.white,
        foreground: Color(0xFF0F172A),
      ),
    };
  }
}

class _ButtonStyle {
  const _ButtonStyle({required this.background, required this.foreground});

  final Color background;
  final Color foreground;
}

const List<_CalculatorKey> _keys = <_CalculatorKey>[
  _CalculatorKey(label: 'C', value: '', type: _KeyType.utility),
  _CalculatorKey(label: '⌫', value: '', type: _KeyType.utility),
  _CalculatorKey(label: '(', value: '(', type: _KeyType.utility),
  _CalculatorKey(label: ')', value: ')', type: _KeyType.utility),
  _CalculatorKey(label: '÷', value: '/', type: _KeyType.operator),
  _CalculatorKey(label: '7', value: '7', type: _KeyType.number),
  _CalculatorKey(label: '8', value: '8', type: _KeyType.number),
  _CalculatorKey(label: '9', value: '9', type: _KeyType.number),
  _CalculatorKey(label: '×', value: '*', type: _KeyType.operator),
  _CalculatorKey(label: '%', value: '%', type: _KeyType.operator),
  _CalculatorKey(label: '4', value: '4', type: _KeyType.number),
  _CalculatorKey(label: '5', value: '5', type: _KeyType.number),
  _CalculatorKey(label: '6', value: '6', type: _KeyType.number),
  _CalculatorKey(label: '-', value: '-', type: _KeyType.operator),
  _CalculatorKey(label: '^', value: '^', type: _KeyType.operator),
  _CalculatorKey(label: '1', value: '1', type: _KeyType.number),
  _CalculatorKey(label: '2', value: '2', type: _KeyType.number),
  _CalculatorKey(label: '3', value: '3', type: _KeyType.number),
  _CalculatorKey(label: '+', value: '+', type: _KeyType.operator),
  _CalculatorKey(label: '=', value: '', type: _KeyType.equal),
  _CalculatorKey(label: '0', value: '0', type: _KeyType.number),
  _CalculatorKey(label: '.', value: '.', type: _KeyType.number),
  _CalculatorKey(label: 'π', value: 'pi', type: _KeyType.function),
  _CalculatorKey(label: 'e', value: 'e', type: _KeyType.function),
  _CalculatorKey(label: 'pow', value: 'pow(', type: _KeyType.function),
  _CalculatorKey(label: 'sin', value: 'sin(', type: _KeyType.function),
  _CalculatorKey(label: 'cos', value: 'cos(', type: _KeyType.function),
  _CalculatorKey(label: 'tan', value: 'tan(', type: _KeyType.function),
  _CalculatorKey(label: 'log', value: 'log(', type: _KeyType.function),
  _CalculatorKey(label: 'ln', value: 'ln(', type: _KeyType.function),
  _CalculatorKey(label: 'sqrt', value: '', type: _KeyType.function),
  _CalculatorKey(label: 'x²', value: '', type: _KeyType.function),
  _CalculatorKey(label: 'x³', value: '', type: _KeyType.function),
  _CalculatorKey(label: '1/x', value: '', type: _KeyType.function),
  _CalculatorKey(label: 'abs', value: '', type: _KeyType.function),
];
