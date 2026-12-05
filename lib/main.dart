import 'package:flutter/material.dart';
import 'package:math_expressions/math_expressions.dart';

/// Custom context with proper constants and functions for calculator
class CalculatorContext extends ContextModel {
  CalculatorContext() {
    // Mathematical constants
    defineVariable('pi', 3.14159265358979323846);
    defineVariable('e', 2.71828182845904523536);

    // Trigonometric functions (radians - standard math)
    defineFunction('sin', (args) => sin(args[0]));
    defineFunction('cos', (args) => cos(args[0]));
    defineFunction('tan', (args) => tan(args[0]));
    defineFunction('asin', (args) => asin(args[0]));
    defineFunction('acos', (args) => acos(args[0]));
    defineFunction('atan', (args) => atan(args[0]));

    // Logarithmic functions
    defineFunction('log10', (args) => log(args[0]) / ln10);
    defineFunction('ln', (args) => log(args[0]));
    defineFunction('log', (args) => log(args[0]) / ln10); // log = log10

    // Other functions
    defineFunction('sqrt', (args) => sqrt(args[0]));
    defineFunction('abs', (args) => args[0].abs());
    defineFunction('floor', (args) => args[0].floorToDouble());
    defineFunction('ceil', (args) => args[0].ceilToDouble());
    defineFunction('round', (args) => args[0].roundToDouble());
  }
}

void main() {
  runApp(const CalculatorApp());
}

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculator',
      debugShowCheckedModeBanner: false,
      theme: _lightTheme,
      darkTheme: _darkTheme,
      themeMode: ThemeMode.system,
      home: const CalculatorScreen(),
    );
  }
}

final _lightColorScheme = ColorScheme.fromSeed(
  seedColor: const Color(0xFF6750A4),
  brightness: Brightness.light,
);

final _darkColorScheme = ColorScheme.fromSeed(
  seedColor: const Color(0xFFD0BCFF),
  brightness: Brightness.dark,
);

final _lightTheme = ThemeData(
  useMaterial3: true,
  colorScheme: _lightColorScheme,
  appBarTheme: AppBarTheme(
    backgroundColor: _lightColorScheme.surfaceContainerHighest,
    foregroundColor: _lightColorScheme.onSurfaceVariant,
    elevation: 0,
    centerTitle: true,
    surfaceTintColor: Colors.transparent,
  ),
  scaffoldBackgroundColor: _lightColorScheme.surface,
  cardTheme: CardTheme(
    color: _lightColorScheme.surfaceContainer,
    elevation: 1,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      elevation: 0,
      shadowColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      padding: const EdgeInsets.all(20),
    ),
  ),
  textTheme: const TextTheme(
    displayLarge: TextStyle(fontSize: 56, fontWeight: FontWeight.w300, letterSpacing: -2),
    displayMedium: TextStyle(fontSize: 48, fontWeight: FontWeight.w400, letterSpacing: -1),
    headlineLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.w500),
    titleLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
    bodyLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w400),
    labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
  ),
);

final _darkTheme = ThemeData(
  useMaterial3: true,
  colorScheme: _darkColorScheme,
  appBarTheme: AppBarTheme(
    backgroundColor: _darkColorScheme.surfaceContainerHighest,
    foregroundColor: _darkColorScheme.onSurfaceVariant,
    elevation: 0,
    centerTitle: true,
    surfaceTintColor: Colors.transparent,
  ),
  scaffoldBackgroundColor: _darkColorScheme.surface,
  cardTheme: CardTheme(
    color: _darkColorScheme.surfaceContainer,
    elevation: 1,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      elevation: 0,
      shadowColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      padding: const EdgeInsets.all(20),
    ),
  ),
  textTheme: const TextTheme(
    displayLarge: TextStyle(fontSize: 56, fontWeight: FontWeight.w300, letterSpacing: -2),
    displayMedium: TextStyle(fontSize: 48, fontWeight: FontWeight.w400, letterSpacing: -1),
    headlineLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.w500),
    titleLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
    bodyLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w400),
    labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
  ),
);

enum CalcMode { basic, scientific }

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> with SingleTickerProviderStateMixin {
  CalcMode _mode = CalcMode.basic;
  String _expression = '';
  String _result = '0';
  bool _isResultDisplayed = false;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(parent: _animationController, curve: Curves.easeOut);
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _onButtonPressed(String value) {
    setState(() {
      if (_isResultDisplayed && _isOperator(value)) {
        _isResultDisplayed = false;
      } else if (_isResultDisplayed && !_isOperator(value) && value != '=') {
        _expression = '';
        _result = '0';
        _isResultDisplayed = false;
      }

      if (value == 'C') {
        _expression = '';
        _result = '0';
      } else if (value == '⌫') {
        if (_expression.isNotEmpty) {
          _expression = _expression.substring(0, _expression.length - 1);
        }
        if (_expression.isEmpty) _result = '0';
      } else if (value == '=') {
        _calculateResult();
      } else if (value == '±') {
        _toggleSign();
      } else if (value == '%') {
        _applyPercentage();
      } else {
        _expression += _convertToExpression(value);
        _updateLiveResult();
      }
    });
    _animationController.reset();
    _animationController.forward();
  }

  bool _isOperator(String value) {
    return ['+', '-', '×', '÷', '^'].contains(value);
  }

  String _convertToExpression(String value) {
    switch (value) {
      case '×': return '*';
      case '÷': return '/';
      case '^': return '^';
      case 'π': return 'pi';
      case 'e': return 'e';
      case 'sin': return 'sin(';
      case 'cos': return 'cos(';
      case 'tan': return 'tan(';
      case 'log': return 'log10(';
      case 'ln': return 'ln(';
      case '√': return 'sqrt(';
      case 'x²': return '^2';
      case 'x³': return '^3';
      case 'xʸ': return '^';
      case '10ˣ': return '10^';
      case 'eˣ': return 'e^';
      case 'n!': return '!';
      default: return value;
    }
  }

  void _updateLiveResult() {
    try {
      Parser parser = Parser();
      Expression expr = parser.parse(_expression);
      CalculatorContext cm = CalculatorContext();
      double eval = expr.evaluate(EvaluationType.REAL, cm);
      _result = _formatResult(eval);
    } catch (e) {
      // Live result not ready yet
    }
  }

  void _calculateResult() {
    try {
      Parser parser = Parser();
      Expression expr = parser.parse(_expression);
      CalculatorContext cm = CalculatorContext();
      double eval = expr.evaluate(EvaluationType.REAL, cm);
      _result = _formatResult(eval);
      _expression = _result;
      _isResultDisplayed = true;
    } catch (e) {
      _result = 'Error';
      _isResultDisplayed = true;
    }
  }

  void _toggleSign() {
    if (_result != '0' && _result != 'Error') {
      if (_result.startsWith('-')) {
        _result = _result.substring(1);
      } else {
        _result = '-$_result';
      }
      _expression = _result;
    }
  }

  void _applyPercentage() {
    try {
      double val = double.parse(_result);
      _result = _formatResult(val / 100);
      _expression = _result;
    } catch (e) {
      _result = 'Error';
    }
  }

  String _formatResult(double value) {
    if (value.isNaN || value.isInfinite) return 'Error';
    if (value == value.toInt()) {
      return value.toInt().toString();
    }
    return value.toStringAsPrecision(10).replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
  }

  String _formatDisplay(String expr) {
    return expr
        .replaceAll('*', ' × ')
        .replaceAll('/', ' ÷ ')
        .replaceAll('^', ' ^ ')
        .replaceAll('pi', 'π')
        .replaceAll('sqrt(', '√(')
        .replaceAll('log10(', 'log(')
        .replaceAll('e^', 'eˣ')
        .replaceAll('10^', '10ˣ');
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final basicButtons = [
      ['C', '⌫', '%', '÷'],
      ['7', '8', '9', '×'],
      ['4', '5', '6', '-'],
      ['1', '2', '3', '+'],
      ['±', '0', '.', '='],
    ];

    final scientificButtons = [
      ['C', '⌫', '(', ')', '^'],
      ['sin', 'cos', 'tan', 'log', 'ln'],
      ['√', 'x²', 'x³', 'xʸ', '10ˣ'],
      ['π', 'e', 'eˣ', 'n!', '÷'],
      ['7', '8', '9', '×', '⌫'],
      ['4', '5', '6', '-', 'C'],
      ['1', '2', '3', '+', '='],
      ['±', '0', '.', '=', '='],
    ];

    final buttons = _mode == CalcMode.basic ? basicButtons : scientificButtons;

    return Scaffold(
      appBar: AppBar(
        title: Text(_mode == CalcMode.basic ? 'Calculator' : 'Scientific'),
        actions: [
          IconButton(
            tooltip: _mode == CalcMode.basic ? 'Scientific Mode' : 'Basic Mode',
            icon: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: Icon(
                _mode == CalcMode.basic ? Icons.functions : Icons.calculate,
                key: ValueKey(_mode),
              ),
            ),
            onPressed: () {
              setState(() {
                _mode = _mode == CalcMode.basic ? CalcMode.scientific : CalcMode.basic;
                _expression = '';
                _result = '0';
                _isResultDisplayed = false;
              });
              _animationController.reset();
              _animationController.forward();
            },
          ),
          IconButton(
            tooltip: 'Theme',
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
            onPressed: () {
              // Theme is system-controlled; this is just a visual hint
              // For manual toggle, you'd need a stateful theme provider
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Display Area
            Expanded(
              flex: 2,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    // Expression
                    FadeTransition(
                      opacity: _fadeAnimation,
                      child: Text(
                        _formatDisplay(_expression),
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: cs.onSurfaceVariant,
                          fontSize: 20,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Result
                    FadeTransition(
                      opacity: _fadeAnimation,
                      child: Text(
                        _result,
                        style: Theme.of(context).textTheme.displayLarge?.copyWith(
                          color: cs.onSurface,
                          fontWeight: FontWeight.w300,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Keypad
            Expanded(
              flex: _mode == CalcMode.basic ? 3 : 4,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Column(
                  children: buttons.map((row) {
                    return Expanded(
                      child: Row(
                        children: row.map((btn) {
                          return Expanded(
                            child: _buildButton(btn, context),
                          );
                        }).toList(),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildButton(String label, BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isOperator = ['+', '-', '×', '÷', '^', '='].contains(label);
    final isFunction = ['sin', 'cos', 'tan', 'log', 'ln', '√', 'x²', 'x³', 'xʸ', '10ˣ', 'eˣ', 'n!', 'π', 'e'].contains(label);
    final isAction = ['C', '⌫', '±', '%'].contains(label);

    Color bgColor;
    Color fgColor;
    Color? borderColor;

    if (label == '=') {
      bgColor = cs.primary;
      fgColor = cs.onPrimary;
    } else if (isOperator) {
      bgColor = cs.secondaryContainer;
      fgColor = cs.onSecondaryContainer;
    } else if (isFunction) {
      bgColor = cs.tertiaryContainer;
      fgColor = cs.onTertiaryContainer;
    } else if (isAction) {
      bgColor = cs.surfaceContainerHighest;
      fgColor = cs.onSurface;
      borderColor = cs.outlineVariant;
    } else {
      bgColor = cs.surfaceContainer;
      fgColor = cs.onSurface;
    }

    return Padding(
      padding: const EdgeInsets.all(6),
      child: Material(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _onButtonPressed(label),
          child: Container(
            decoration: borderColor != null
                ? BoxDecoration(
                    border: Border.all(color: borderColor, width: 1),
                    borderRadius: BorderRadius.circular(16),
                  )
                : null,
            child: Center(
              child: Text(
                label,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: fgColor,
                  fontWeight: label == '=' ? FontWeight.w600 : FontWeight.w500,
                  fontSize: isFunction ? 16 : 22,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}