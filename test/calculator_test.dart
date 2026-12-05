import 'package:flutter_test/flutter_test.dart';
import 'dart:math' as math;
import 'package:calculator_app/calculator_engine.dart';

void main() {
  group('Calculator Engine Tests', () {
    test('Basic addition', () {
      expect(CalculatorEngine.evaluate('2+3'), equals(5.0));
    });

    test('Basic subtraction', () {
      expect(CalculatorEngine.evaluate('10-4'), equals(6.0));
    });

    test('Basic multiplication', () {
      expect(CalculatorEngine.evaluate('6*7'), equals(42.0));
    });

    test('Basic division', () {
      expect(CalculatorEngine.evaluate('20/4'), equals(5.0));
    });

    test('Order of operations', () {
      expect(CalculatorEngine.evaluate('2+3*4'), equals(14.0));
    });

    test('Parentheses', () {
      expect(CalculatorEngine.evaluate('(2+3)*4'), equals(20.0));
    });

    test('Power', () {
      expect(CalculatorEngine.evaluate('2^3'), equals(8.0));
    });

    test('Power right-associative', () {
      expect(CalculatorEngine.evaluate('2^3^2'), equals(512.0)); // 2^(3^2) = 2^9 = 512
    });

    test('Modulo', () {
      expect(CalculatorEngine.evaluate('10%3'), equals(1.0));
    });

    test('Unary minus', () {
      expect(CalculatorEngine.evaluate('-5+3'), equals(-2.0));
    });

    test('Unary plus', () {
      expect(CalculatorEngine.evaluate('+5+3'), equals(8.0));
    });

    test('Decimal numbers', () {
      expect(CalculatorEngine.evaluate('0.1+0.2'), closeTo(0.3, 0.0001));
    });

    test('Scientific: sin (radians)', () {
      expect(CalculatorEngine.evaluate('sin(pi/2)'), closeTo(1.0, 0.0001));
    });

    test('Scientific: cos (radians)', () {
      expect(CalculatorEngine.evaluate('cos(0)'), closeTo(1.0, 0.0001));
    });

    test('Scientific: tan (radians)', () {
      expect(CalculatorEngine.evaluate('tan(0)'), closeTo(0.0, 0.0001));
    });

    test('Scientific: sqrt', () {
      expect(CalculatorEngine.evaluate('sqrt(16)'), equals(4.0));
    });

    test('Scientific: log10', () {
      expect(CalculatorEngine.evaluate('log10(100)'), equals(2.0));
    });

    test('Scientific: log (alias log10)', () {
      expect(CalculatorEngine.evaluate('log(100)'), equals(2.0));
    });

    test('Scientific: ln', () {
      expect(CalculatorEngine.evaluate('ln(e)'), closeTo(1.0, 0.0001));
    });

    test('Scientific: exp (e^x)', () {
      expect(CalculatorEngine.evaluate('exp(1)'), closeTo(math.e, 0.0001));
    });

    test('Scientific: 10^x', () {
      expect(CalculatorEngine.evaluate('10^(2)'), equals(100.0));
    });

    test('Constants: pi', () {
      expect(CalculatorEngine.evaluate('pi'), closeTo(math.pi, 0.0001));
    });

    test('Constants: e', () {
      expect(CalculatorEngine.evaluate('e'), closeTo(math.e, 0.0001));
    });

    test('Factorial', () {
      expect(CalculatorEngine.evaluate('5!'), equals(120.0));
      expect(CalculatorEngine.evaluate('0!'), equals(1.0));
    });

    test('Factorial in expression', () {
      expect(CalculatorEngine.evaluate('3!+4'), equals(10.0));
    });

    test('Percentage (via engine)', () {
      expect(CalculatorEngine.evaluate('50/100'), equals(0.5));
    });

    test('Nested functions', () {
      expect(CalculatorEngine.evaluate('sqrt(4)+sqrt(9)'), equals(5.0));
    });

    test('Complex expression', () {
      expect(CalculatorEngine.evaluate('sin(pi/2)+cos(0)'), closeTo(2.0, 0.0001));
    });

    test('Format result: integer', () {
      expect(CalculatorEngine.formatResult(42.0), equals('42'));
    });

    test('Format result: decimal', () {
      expect(CalculatorEngine.formatResult(3.14159), equals('3.14159'));
    });

    test('Format result: trailing zeros removed', () {
      expect(CalculatorEngine.formatResult(2.5000), equals('2.5'));
    });

    test('Format result: NaN/Infinity', () {
      expect(CalculatorEngine.formatResult(double.nan), equals('Error'));
      expect(CalculatorEngine.formatResult(double.infinity), equals('Error'));
    });

    test('Division by zero throws', () {
      expect(() => CalculatorEngine.evaluate('5/0'), throwsFormatException);
    });

    test('Invalid factorial throws', () {
      expect(() => CalculatorEngine.evaluate('(-1)!'), throwsFormatException);
      expect(() => CalculatorEngine.evaluate('3.5!'), throwsFormatException);
    });

    test('Log domain error throws', () {
      expect(() => CalculatorEngine.evaluate('log(-1)'), throwsFormatException);
      expect(() => CalculatorEngine.evaluate('ln(0)'), throwsFormatException);
    });

    test('Sqrt domain error throws', () {
      expect(() => CalculatorEngine.evaluate('sqrt(-1)'), throwsFormatException);
    });

    test('Asin/Acos domain error throws', () {
      expect(() => CalculatorEngine.evaluate('asin(2)'), throwsFormatException);
      expect(() => CalculatorEngine.evaluate('acos(-2)'), throwsFormatException);
    });
  });
}