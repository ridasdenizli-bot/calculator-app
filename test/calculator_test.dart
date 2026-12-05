import 'package:flutter_test/flutter_test.dart';
import 'package:math_expressions/math_expressions.dart';
import 'package:calculator_app/main.dart' as app;

void main() {
  group('Calculator Logic Tests', () {
    final parser = Parser();
    final context = app.CalculatorContext();

    test('Basic addition', () {
      final expr = parser.parse('2+3');
      expect(expr.evaluate(EvaluationType.REAL, context), equals(5.0));
    });

    test('Basic subtraction', () {
      final expr = parser.parse('10-4');
      expect(expr.evaluate(EvaluationType.REAL, context), equals(6.0));
    });

    test('Basic multiplication', () {
      final expr = parser.parse('6*7');
      expect(expr.evaluate(EvaluationType.REAL, context), equals(42.0));
    });

    test('Basic division', () {
      final expr = parser.parse('20/4');
      expect(expr.evaluate(EvaluationType.REAL, context), equals(5.0));
    });

    test('Order of operations', () {
      final expr = parser.parse('2+3*4');
      expect(expr.evaluate(EvaluationType.REAL, context), equals(14.0));
    });

    test('Parentheses', () {
      final expr = parser.parse('(2+3)*4');
      expect(expr.evaluate(EvaluationType.REAL, context), equals(20.0));
    });

    test('Power', () {
      final expr = parser.parse('2^3');
      expect(expr.evaluate(EvaluationType.REAL, context), equals(8.0));
    });

    test('Scientific: sin', () {
      final expr = parser.parse('sin(pi/2)');
      expect(expr.evaluate(EvaluationType.REAL, context), closeTo(1.0, 0.0001));
    });

    test('Scientific: cos', () {
      final expr = parser.parse('cos(0)');
      expect(expr.evaluate(EvaluationType.REAL, context), closeTo(1.0, 0.0001));
    });

    test('Scientific: sqrt', () {
      final expr = parser.parse('sqrt(16)');
      expect(expr.evaluate(EvaluationType.REAL, context), equals(4.0));
    });

    test('Scientific: log10', () {
      final expr = parser.parse('log10(100)');
      expect(expr.evaluate(EvaluationType.REAL, context), equals(2.0));
    });

    test('Scientific: ln', () {
      final expr = parser.parse('ln(e)');
      expect(expr.evaluate(EvaluationType.REAL, context), closeTo(1.0, 0.0001));
    });

    test('Constants: pi', () {
      final expr = parser.parse('pi');
      expect(expr.evaluate(EvaluationType.REAL, context), closeTo(3.14159, 0.0001));
    });

    test('Constants: e', () {
      final expr = parser.parse('e');
      expect(expr.evaluate(EvaluationType.REAL, context), closeTo(2.71828, 0.0001));
    });

    test('Percentage (manual calculation)', () {
      expect(50 / 100, equals(0.5));
      expect(150 * 20 / 100, equals(30.0));
    });

    test('Negative numbers', () {
      final expr = parser.parse('-5+3');
      expect(expr.evaluate(EvaluationType.REAL, context), equals(-2.0));
    });

    test('Decimal numbers', () {
      final expr = parser.parse('0.1+0.2');
      expect(expr.evaluate(EvaluationType.REAL, context), closeTo(0.3, 0.0001));
    });
  });
}