// Pure Dart calculator engine using only dart:math
// No external dependencies

import 'dart:math' as math;

/// Token types for the lexer
enum TokenType {
  number,
  plus,
  minus,
  multiply,
  divide,
  power,
  modulo,
  leftParen,
  rightParen,
  function,
  constant,
  factorial,
  end,
}

/// Represents a token in the expression
class Token {
  final TokenType type;
  final String value;
  final double? numberValue;

  const Token(this.type, this.value, [this.numberValue]);

  @override
  String toString() => 'Token($type, $value)';
}

/// Lexer: converts string input into tokens
class Lexer {
  final String input;
  int _position = 0;

  Lexer(this.input);

  String get _currentChar => _position < input.length ? input[_position] : '\0';

  void _advance() => _position++;

  void _skipWhitespace() {
    while (_position < input.length && input[_position].trim().isEmpty) {
      _advance();
    }
  }

  Token _makeNumber() {
    String numStr = '';
    bool hasDecimal = false;

    while (_position < input.length) {
      final c = input[_position];
      if (c == '.' && !hasDecimal) {
        hasDecimal = true;
        numStr += c;
        _advance();
      } else if (c.codeUnitAt(0) >= 48 && c.codeUnitAt(0) <= 57) {
        numStr += c;
        _advance();
      } else {
        break;
      }
    }

    return Token(TokenType.number, numStr, double.parse(numStr));
  }

  Token _makeIdentifier() {
    String id = '';
    while (_position < input.length) {
      final c = input[_position];
      if ((c.codeUnitAt(0) >= 65 && c.codeUnitAt(0) <= 90) ||
          (c.codeUnitAt(0) >= 97 && c.codeUnitAt(0) <= 122) ||
          c == '_') {
        id += c;
        _advance();
      } else {
        break;
      }
    }
    return Token(TokenType.function, id);
  }

  Token _nextToken() {
    _skipWhitespace();

    if (_position >= input.length) {
      return const Token(TokenType.end, '');
    }

    final c = _currentChar;

    // Numbers
    if (c.codeUnitAt(0) >= 48 && c.codeUnitAt(0) <= 57) {
      return _makeNumber();
    }

    // Identifiers (functions, constants)
    if ((c.codeUnitAt(0) >= 65 && c.codeUnitAt(0) <= 90) ||
        (c.codeUnitAt(0) >= 97 && c.codeUnitAt(0) <= 122) ||
        c == '_') {
      return _makeIdentifier();
    }

    // Operators and parentheses
    _advance();
    switch (c) {
      case '+':
        return const Token(TokenType.plus, '+');
      case '-':
        return const Token(TokenType.minus, '-');
      case '*':
        return const Token(TokenType.multiply, '*');
      case '/':
        return const Token(TokenType.divide, '/');
      case '^':
        return const Token(TokenType.power, '^');
      case '%':
        return const Token(TokenType.modulo, '%');
      case '(':
        return const Token(TokenType.leftParen, '(');
      case ')':
        return const Token(TokenType.rightParen, ')');
      case '!':
        return const Token(TokenType.factorial, '!');
      default:
        throw FormatException('Unknown character: $c');
    }
  }

  List<Token> tokenize() {
    final tokens = <Token>[];
    while (true) {
      final token = _nextToken();
      tokens.add(token);
      if (token.type == TokenType.end) break;
    }
    return tokens;
  }
}

/// Parser: builds an AST from tokens using recursive descent (precedence climbing)
class Parser {
  final List<Token> tokens;
  int _position = 0;

  Parser(this.tokens);

  Token get _current => tokens[_position];

  void _advance() => _position++;

  /// expression = additive
  double parse() {
    final result = _parseExpression();
    if (_current.type != TokenType.end) {
      throw FormatException('Unexpected token: $_current');
    }
    return result;
  }

  /// expression = additive
  double _parseExpression() => _parseAdditive();

  /// additive = multiplicative (('+' | '-') multiplicative)*
  double _parseAdditive() {
    double left = _parseMultiplicative();

    while (_current.type == TokenType.plus || _current.type == TokenType.minus) {
      final op = _current.type;
      _advance();
      final right = _parseMultiplicative();
      left = op == TokenType.plus ? left + right : left - right;
    }

    return left;
  }

  /// multiplicative = power (('*' | '/' | '%') power)*
  double _parseMultiplicative() {
    double left = _parsePower();

    while (_current.type == TokenType.multiply ||
        _current.type == TokenType.divide ||
        _current.type == TokenType.modulo) {
      final op = _current.type;
      _advance();
      final right = _parsePower();
      switch (op) {
        case TokenType.multiply:
          left = left * right;
          break;
        case TokenType.divide:
          if (right == 0) throw FormatException('Division by zero');
          left = left / right;
          break;
        case TokenType.modulo:
          left = left % right;
          break;
        default:
          break;
      }
    }

    return left;
  }

  /// power = unary ('^' power)?
  double _parsePower() {
    double left = _parseUnary();

    if (_current.type == TokenType.power) {
      _advance();
      final right = _parsePower(); // Right-associative
      left = math.pow(left, right);
    }

    return left;
  }

  /// unary = ('+' | '-') unary | postfix
  double _parseUnary() {
    if (_current.type == TokenType.plus) {
      _advance();
      return _parseUnary();
    }
    if (_current.type == TokenType.minus) {
      _advance();
      return -_parseUnary();
    }
    return _parsePostfix();
  }

  /// postfix = primary ('!')*
  double _parsePostfix() {
    double left = _parsePrimary();

    while (_current.type == TokenType.factorial) {
      _advance();
      if (left < 0 || left != left.floorToDouble()) {
        throw FormatException('Factorial only for non-negative integers');
      }
      left = _factorial(left.toInt());
    }

    return left;
  }

  /// primary = number | constant | function '(' expression ')' | '(' expression ')'
  double _parsePrimary() {
    final token = _current;

    switch (token.type) {
      case TokenType.number:
        _advance();
        return token.numberValue!;

      case TokenType.function:
        final name = token.value.toLowerCase();
        _advance();

        // Constants (no parentheses)
        if (_current.type != TokenType.leftParen) {
          return _getConstant(name);
        }

        // Functions
        _advance(); // consume '('
        final arg = _parseExpression();
        if (_current.type != TokenType.rightParen) {
          throw FormatException('Expected )');
        }
        _advance(); // consume ')'
        return _callFunction(name, arg);

      case TokenType.leftParen:
        _advance(); // consume '('
        final result = _parseExpression();
        if (_current.type != TokenType.rightParen) {
          throw FormatException('Expected )');
        }
        _advance(); // consume ')'
        return result;

      default:
        throw FormatException('Unexpected token: $token');
    }
  }

  double _getConstant(String name) {
    switch (name) {
      case 'pi':
      case 'π':
        return math.pi;
      case 'e':
        return math.e;
      default:
        throw FormatException('Unknown constant: $name');
    }
  }

  double _callFunction(String name, double arg) {
    switch (name) {
      case 'sin':
        return math.sin(arg);
      case 'cos':
        return math.cos(arg);
      case 'tan':
        return math.tan(arg);
      case 'asin':
        if (arg < -1 || arg > 1) throw FormatException('asin domain error');
        return math.asin(arg);
      case 'acos':
        if (arg < -1 || arg > 1) throw FormatException('acos domain error');
        return math.acos(arg);
      case 'atan':
        return math.atan(arg);
      case 'sqrt':
        if (arg < 0) throw FormatException('sqrt domain error');
        return math.sqrt(arg);
      case 'log10':
      case 'log':
        if (arg <= 0) throw FormatException('log domain error');
        return math.log(arg) / math.ln10;
      case 'ln':
        if (arg <= 0) throw FormatException('ln domain error');
        return math.log(arg);
      case 'abs':
        return arg.abs();
      case 'floor':
        return arg.floorToDouble();
      case 'ceil':
        return arg.ceilToDouble();
      case 'round':
        return arg.roundToDouble();
      case 'exp':
      case 'e^':
        return math.exp(arg);
      case '10^':
        return math.pow(10, arg);
      default:
        throw FormatException('Unknown function: $name');
    }
  }

  double _factorial(int n) {
    if (n > 170) throw FormatException('Factorial too large');
    double result = 1;
    for (int i = 2; i <= n; i++) {
      result *= i;
    }
    return result;
  }
}

/// Main calculator engine
class CalculatorEngine {
  static double evaluate(String expression) {
    if (expression.trim().isEmpty) return 0;
    final lexer = Lexer(expression);
    final tokens = lexer.tokenize();
    final parser = Parser(tokens);
    return parser.parse();
  }

  static String formatResult(double value) {
    if (value.isNaN || value.isInfinite) return 'Error';
    if (value == value.toInt()) {
      return value.toInt().toString();
    }
    return value.toStringAsPrecision(10)
        .replaceAll(RegExp(r'0+$'), '')
        .replaceAll(RegExp(r'\.$'), '');
  }
}