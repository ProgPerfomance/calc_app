import 'dart:math' as math;

class MathEngineException implements Exception {
  MathEngineException(this.message);

  final String message;

  @override
  String toString() => message;
}

enum TokenType {
  number,
  identifier,
  plus,
  minus,
  multiply,
  divide,
  modulo,
  power,
  leftParen,
  rightParen,
  comma,
  eof,
}

class Token {
  const Token(this.type, this.lexeme);

  final TokenType type;
  final String lexeme;
}

abstract class Expr {
  const Expr();
}

class NumberExpr extends Expr {
  const NumberExpr(this.value);

  final double value;
}

class VariableExpr extends Expr {
  const VariableExpr(this.name);

  final String name;
}

class UnaryExpr extends Expr {
  const UnaryExpr(this.op, this.operand);

  final String op;
  final Expr operand;
}

class BinaryExpr extends Expr {
  const BinaryExpr(this.left, this.op, this.right);

  final Expr left;
  final String op;
  final Expr right;
}

class FunctionExpr extends Expr {
  const FunctionExpr(this.name, this.args);

  final String name;
  final List<Expr> args;
}

class EvaluationStep {
  const EvaluationStep({required this.expression, required this.result});

  final String expression;
  final String result;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{'expression': expression, 'result': result};
  }

  factory EvaluationStep.fromJson(Map<String, dynamic> json) {
    return EvaluationStep(
      expression: (json['expression'] ?? '').toString(),
      result: (json['result'] ?? '').toString(),
    );
  }
}

class OperationTreeNode {
  const OperationTreeNode({
    required this.expression,
    required this.result,
    required this.children,
  });

  final String expression;
  final String result;
  final List<OperationTreeNode> children;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'expression': expression,
      'result': result,
      'children': children.map((node) => node.toJson()).toList(),
    };
  }
}

class EngineEvaluationResult {
  const EngineEvaluationResult({
    required this.value,
    required this.formatted,
    required this.ast,
    required this.steps,
    required this.operationTree,
  });

  final double value;
  final String formatted;
  final Expr ast;
  final List<EvaluationStep> steps;
  final Map<String, dynamic> operationTree;
}

class MathEngine {
  static const Set<String> _functions = <String>{
    'sin',
    'cos',
    'tan',
    'log',
    'ln',
    'in',
    'sqrt',
    'abs',
    'pow',
  };

  static const Map<String, double> _constants = <String, double>{
    'pi': math.pi,
    'e': math.e,
  };

  EngineEvaluationResult evaluate(
    String expression, {
    Map<String, double> variables = const <String, double>{},
    bool trigInDegrees = true,
  }) {
    final ast = parse(expression);
    final evaluator = _ExpressionEvaluator(
      variables: variables,
      trigInDegrees: trigInDegrees,
    );
    final value = evaluator.evaluate(ast);

    return EngineEvaluationResult(
      value: value.value,
      formatted: formatDouble(value.value),
      ast: ast,
      steps: evaluator.steps,
      operationTree: value.tree.toJson(),
    );
  }

  Expr parse(String expression) {
    final tokenizer = _Tokenizer(expression, _functions);
    final tokens = tokenizer.tokenize();
    final parser = _ExpressionParser(tokens, _functions, _constants);
    return parser.parse();
  }

  static bool isFunction(String identifier) =>
      _functions.contains(identifier.toLowerCase());

  static String formatDouble(double value) {
    if (value.isNaN || value.isInfinite) {
      throw MathEngineException('Некорректный результат вычисления');
    }

    final rounded = double.parse(value.toStringAsPrecision(14));
    var fixed = rounded.toStringAsFixed(12);
    fixed = fixed.replaceFirst(RegExp(r'0+$'), '');
    fixed = fixed.replaceFirst(RegExp(r'\.$'), '');

    if (fixed == '-0') {
      return '0';
    }

    return fixed;
  }
}

class _Tokenizer {
  _Tokenizer(this.source, this.functions);

  final String source;
  final Set<String> functions;

  List<Token> tokenize() {
    final normalized = _normalize(source);
    final raw = <Token>[];

    var index = 0;
    while (index < normalized.length) {
      final char = normalized[index];

      if (_isWhitespace(char)) {
        index++;
        continue;
      }

      if (_isDigit(char) || char == '.') {
        final start = index;
        var dotCount = char == '.' ? 1 : 0;
        index++;
        while (index < normalized.length) {
          final next = normalized[index];
          if (_isDigit(next)) {
            index++;
            continue;
          }
          if (next == '.') {
            dotCount++;
            if (dotCount > 1) {
              throw MathEngineException('Некорректное число');
            }
            index++;
            continue;
          }
          break;
        }
        raw.add(Token(TokenType.number, normalized.substring(start, index)));
        continue;
      }

      if (_isIdentifierStart(char)) {
        final start = index;
        index++;
        while (index < normalized.length &&
            _isIdentifierPart(normalized[index])) {
          index++;
        }
        final identifier = normalized.substring(start, index);
        raw.add(Token(TokenType.identifier, identifier));
        continue;
      }

      switch (char) {
        case '+':
          raw.add(const Token(TokenType.plus, '+'));
          break;
        case '-':
          raw.add(const Token(TokenType.minus, '-'));
          break;
        case '*':
          raw.add(const Token(TokenType.multiply, '*'));
          break;
        case '/':
          raw.add(const Token(TokenType.divide, '/'));
          break;
        case '%':
          raw.add(const Token(TokenType.modulo, '%'));
          break;
        case '^':
          raw.add(const Token(TokenType.power, '^'));
          break;
        case '(':
          raw.add(const Token(TokenType.leftParen, '('));
          break;
        case ')':
          raw.add(const Token(TokenType.rightParen, ')'));
          break;
        case ',':
          raw.add(const Token(TokenType.comma, ','));
          break;
        default:
          throw MathEngineException('Неизвестный символ: $char');
      }

      index++;
    }

    final tokens = _insertImplicitMultiplication(raw);
    tokens.add(const Token(TokenType.eof, ''));
    return tokens;
  }

  String _normalize(String expression) {
    return expression
        .replaceAll('×', '*')
        .replaceAll('÷', '/')
        .replaceAll('−', '-')
        .replaceAll('π', 'pi')
        .trim();
  }

  List<Token> _insertImplicitMultiplication(List<Token> tokens) {
    if (tokens.isEmpty) {
      return tokens;
    }

    final result = <Token>[tokens.first];
    for (var i = 1; i < tokens.length; i++) {
      final previous = result.last;
      final current = tokens[i];

      if (_needsMultiplication(previous, current)) {
        result.add(const Token(TokenType.multiply, '*'));
      }

      result.add(current);
    }

    return result;
  }

  bool _needsMultiplication(Token previous, Token current) {
    final prevCanEnd =
        previous.type == TokenType.number ||
        previous.type == TokenType.identifier ||
        previous.type == TokenType.rightParen;

    final currentCanStart =
        current.type == TokenType.number ||
        current.type == TokenType.identifier ||
        current.type == TokenType.leftParen;

    if (!prevCanEnd || !currentCanStart) {
      return false;
    }

    final isFunctionCall =
        previous.type == TokenType.identifier &&
        current.type == TokenType.leftParen &&
        functions.contains(previous.lexeme.toLowerCase());

    if (isFunctionCall) {
      return false;
    }

    return true;
  }

  bool _isWhitespace(String value) => value.trim().isEmpty;

  bool _isDigit(String value) =>
      value.codeUnitAt(0) >= 48 && value.codeUnitAt(0) <= 57;

  bool _isIdentifierStart(String value) {
    final code = value.codeUnitAt(0);
    return (code >= 65 && code <= 90) ||
        (code >= 97 && code <= 122) ||
        value == '_';
  }

  bool _isIdentifierPart(String value) {
    return _isIdentifierStart(value) || _isDigit(value);
  }
}

class _ExpressionParser {
  _ExpressionParser(this.tokens, this.functions, this.constants);

  final List<Token> tokens;
  final Set<String> functions;
  final Map<String, double> constants;
  var _current = 0;

  Expr parse() {
    final expr = _parseExpression();
    if (!_isAtEnd) {
      throw MathEngineException('Лишние данные в выражении');
    }
    return expr;
  }

  Expr _parseExpression() => _parseAdditive();

  Expr _parseAdditive() {
    var expr = _parseMultiplicative();
    while (_match(TokenType.plus, TokenType.minus)) {
      final op = _previous.lexeme;
      final right = _parseMultiplicative();
      expr = BinaryExpr(expr, op, right);
    }
    return expr;
  }

  Expr _parseMultiplicative() {
    var expr = _parsePower();
    while (_match(TokenType.multiply, TokenType.divide, TokenType.modulo)) {
      final op = _previous.lexeme;
      final right = _parsePower();
      expr = BinaryExpr(expr, op, right);
    }
    return expr;
  }

  Expr _parsePower() {
    var expr = _parseUnary();
    if (_match(TokenType.power)) {
      final op = _previous.lexeme;
      final right = _parsePower();
      expr = BinaryExpr(expr, op, right);
    }
    return expr;
  }

  Expr _parseUnary() {
    if (_match(TokenType.plus, TokenType.minus)) {
      final op = _previous.lexeme;
      final right = _parseUnary();
      if (op == '+') {
        return right;
      }
      return UnaryExpr(op, right);
    }

    return _parsePrimary();
  }

  Expr _parsePrimary() {
    if (_match(TokenType.number)) {
      return NumberExpr(double.parse(_previous.lexeme));
    }

    if (_match(TokenType.identifier)) {
      final identifier = _previous.lexeme;
      final normalized = identifier.toLowerCase();

      if (_match(TokenType.leftParen)) {
        final canonicalName = normalized == 'in' ? 'ln' : normalized;
        final args = <Expr>[];
        if (!_check(TokenType.rightParen)) {
          do {
            args.add(_parseExpression());
          } while (_match(TokenType.comma));
        }
        _consume(TokenType.rightParen, 'Ожидалась закрывающая скобка');

        if (!functions.contains(normalized)) {
          throw MathEngineException('Неизвестная функция: $identifier');
        }

        return FunctionExpr(canonicalName, args);
      }

      if (constants.containsKey(normalized)) {
        return NumberExpr(constants[normalized]!);
      }

      return VariableExpr(identifier);
    }

    if (_match(TokenType.leftParen)) {
      final expr = _parseExpression();
      _consume(TokenType.rightParen, 'Ожидалась закрывающая скобка');
      return expr;
    }

    throw MathEngineException('Некорректное выражение');
  }

  bool _match(TokenType first, [TokenType? second, TokenType? third]) {
    final types = <TokenType>[first];
    if (second != null) {
      types.add(second);
    }
    if (third != null) {
      types.add(third);
    }

    for (final type in types) {
      if (_check(type)) {
        _advance();
        return true;
      }
    }

    return false;
  }

  void _consume(TokenType type, String message) {
    if (_check(type)) {
      _advance();
      return;
    }
    throw MathEngineException(message);
  }

  bool _check(TokenType type) {
    if (_isAtEnd) {
      return false;
    }
    return _peek.type == type;
  }

  Token _advance() {
    if (!_isAtEnd) {
      _current++;
    }
    return _previous;
  }

  bool get _isAtEnd => _peek.type == TokenType.eof;

  Token get _peek => tokens[_current];

  Token get _previous => tokens[_current - 1];
}

class _EvaluatedValue {
  const _EvaluatedValue(this.value, this.tree);

  final double value;
  final OperationTreeNode tree;
}

class _ExpressionEvaluator {
  _ExpressionEvaluator({required this.variables, required this.trigInDegrees});

  final Map<String, double> variables;
  final bool trigInDegrees;
  final List<EvaluationStep> steps = <EvaluationStep>[];

  _EvaluatedValue evaluate(Expr expr) => _evaluateExpr(expr);

  _EvaluatedValue _evaluateExpr(Expr expr) {
    if (expr is NumberExpr) {
      final text = MathEngine.formatDouble(expr.value);
      return _EvaluatedValue(
        expr.value,
        OperationTreeNode(expression: text, result: text, children: const []),
      );
    }

    if (expr is VariableExpr) {
      final value = variables[expr.name] ?? variables[expr.name.toLowerCase()];
      if (value == null) {
        throw MathEngineException('Неизвестная переменная: ${expr.name}');
      }
      final text = MathEngine.formatDouble(value);
      return _EvaluatedValue(
        value,
        OperationTreeNode(
          expression: expr.name,
          result: text,
          children: const [],
        ),
      );
    }

    if (expr is UnaryExpr) {
      final operand = _evaluateExpr(expr.operand);
      final result = switch (expr.op) {
        '-' => -operand.value,
        _ => operand.value,
      };

      final expression = '${expr.op}${MathEngine.formatDouble(operand.value)}';
      final resultText = MathEngine.formatDouble(result);
      steps.add(EvaluationStep(expression: expression, result: resultText));

      return _EvaluatedValue(
        result,
        OperationTreeNode(
          expression: '${expr.op}${_formatExpression(expr.operand)}',
          result: resultText,
          children: <OperationTreeNode>[operand.tree],
        ),
      );
    }

    if (expr is BinaryExpr) {
      final left = _evaluateExpr(expr.left);
      final right = _evaluateExpr(expr.right);
      final result = switch (expr.op) {
        '+' => left.value + right.value,
        '-' => left.value - right.value,
        '*' => left.value * right.value,
        '/' => _safeDivide(left.value, right.value),
        '%' => _safeModulo(left.value, right.value),
        '^' => math.pow(left.value, right.value).toDouble(),
        _ => throw MathEngineException('Неизвестный оператор: ${expr.op}'),
      };

      final expression =
          '${MathEngine.formatDouble(left.value)} ${expr.op} ${MathEngine.formatDouble(right.value)}';
      final resultText = MathEngine.formatDouble(result);
      steps.add(EvaluationStep(expression: expression, result: resultText));

      return _EvaluatedValue(
        result,
        OperationTreeNode(
          expression:
              '(${_formatExpression(expr.left)} ${expr.op} ${_formatExpression(expr.right)})',
          result: resultText,
          children: <OperationTreeNode>[left.tree, right.tree],
        ),
      );
    }

    if (expr is FunctionExpr) {
      final evaluatedArgs = expr.args.map(_evaluateExpr).toList();
      final values = evaluatedArgs.map((value) => value.value).toList();
      final result = _calculateFunction(expr.name, values);

      final expression =
          '${expr.name}(${values.map(MathEngine.formatDouble).join(', ')})';
      final resultText = MathEngine.formatDouble(result);
      steps.add(EvaluationStep(expression: expression, result: resultText));

      return _EvaluatedValue(
        result,
        OperationTreeNode(
          expression:
              '${expr.name}(${expr.args.map(_formatExpression).join(', ')})',
          result: resultText,
          children: evaluatedArgs.map((arg) => arg.tree).toList(),
        ),
      );
    }

    throw MathEngineException('Неподдерживаемый тип выражения');
  }

  double _calculateFunction(String name, List<double> args) {
    switch (name) {
      case 'sin':
        _expectArgCount(name, args, 1);
        return math.sin(_normalizeAngle(args.first));
      case 'cos':
        _expectArgCount(name, args, 1);
        return math.cos(_normalizeAngle(args.first));
      case 'tan':
        _expectArgCount(name, args, 1);
        return math.tan(_normalizeAngle(args.first));
      case 'sqrt':
        _expectArgCount(name, args, 1);
        if (args.first < 0) {
          throw MathEngineException(
            'Нельзя извлечь корень из отрицательного числа',
          );
        }
        return math.sqrt(args.first);
      case 'abs':
        _expectArgCount(name, args, 1);
        return args.first.abs();
      case 'log':
        _expectArgCount(name, args, 1);
        if (args.first <= 0) {
          throw MathEngineException('Аргумент log должен быть больше 0');
        }
        return math.log(args.first) / math.ln10;
      case 'ln':
        _expectArgCount(name, args, 1);
        if (args.first <= 0) {
          throw MathEngineException('Аргумент ln должен быть больше 0');
        }
        return math.log(args.first);
      case 'pow':
        _expectArgCount(name, args, 2);
        return math.pow(args[0], args[1]).toDouble();
      default:
        throw MathEngineException('Неизвестная функция: $name');
    }
  }

  double _normalizeAngle(double value) {
    if (!trigInDegrees) {
      return value;
    }
    return value * math.pi / 180;
  }

  void _expectArgCount(String fnName, List<double> args, int count) {
    if (args.length != count) {
      throw MathEngineException(
        'Функция $fnName ожидает $count аргумент(а/ов)',
      );
    }
  }

  double _safeDivide(double left, double right) {
    if (right == 0) {
      throw MathEngineException('Деление на ноль');
    }
    return left / right;
  }

  double _safeModulo(double left, double right) {
    if (right == 0) {
      throw MathEngineException('Деление на ноль');
    }
    return left % right;
  }

  String _formatExpression(Expr expr) {
    if (expr is NumberExpr) {
      return MathEngine.formatDouble(expr.value);
    }

    if (expr is VariableExpr) {
      return expr.name;
    }

    if (expr is UnaryExpr) {
      return '${expr.op}${_formatExpression(expr.operand)}';
    }

    if (expr is BinaryExpr) {
      return '(${_formatExpression(expr.left)} ${expr.op} ${_formatExpression(expr.right)})';
    }

    if (expr is FunctionExpr) {
      return '${expr.name}(${expr.args.map(_formatExpression).join(', ')})';
    }

    return '';
  }
}
