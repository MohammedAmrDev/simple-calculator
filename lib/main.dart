import 'package:flutter/material.dart';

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
      theme: ThemeData(
        brightness: Brightness.dark,
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFF1C1C1E),
      ),
      home: const CalculatorScreen(),
    );
  }
}

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  static const Color _digitColor = Color(0xFF2C2C2E);
  static const Color _functionColor = Color(0xFFA5A5A5);
  static const Color _operatorColor = Color(0xFFFF9F0A);

  String _display = '0';
  String _expression = '';
  double? _firstOperand;
  String? _pendingOperator;
  bool _resetOnNextDigit = false;

  bool get _isError => _display == 'Error';

  void _onDigit(String digit) {
    setState(() {
      if (_resetOnNextDigit || _display == '0') {
        _display = digit;
        _resetOnNextDigit = false;
      } else {
        _display += digit;
      }
    });
  }

  void _onDecimal() {
    setState(() {
      if (_resetOnNextDigit || _isError) {
        _display = '0.';
        _resetOnNextDigit = false;
      } else if (!_display.contains('.')) {
        _display += '.';
      }
    });
  }

  void _onOperator(String operator) {
    if (_isError) return;
    setState(() {
      final current = double.tryParse(_display) ?? 0;

      if (_pendingOperator != null && !_resetOnNextDigit) {
        final result = _calculate(_firstOperand ?? 0, current, _pendingOperator!);
        if (result == null) {
          _setError();
          return;
        }
        _firstOperand = result;
        _display = _formatNumber(result);
      } else {
        _firstOperand = current;
      }

      _pendingOperator = operator;
      _expression = '${_formatNumber(_firstOperand!)} $operator';
      _resetOnNextDigit = true;
    });
  }

  void _onEquals() {
    if (_pendingOperator == null || _resetOnNextDigit || _isError) return;
    setState(() {
      final current = double.tryParse(_display) ?? 0;
      final result = _calculate(_firstOperand ?? 0, current, _pendingOperator!);
      if (result == null) {
        _setError();
        return;
      }
      _expression =
          '${_formatNumber(_firstOperand!)} $_pendingOperator ${_formatNumber(current)} =';
      _display = _formatNumber(result);
      _firstOperand = null;
      _pendingOperator = null;
      _resetOnNextDigit = true;
    });
  }

  void _onClear() {
    setState(() {
      _display = '0';
      _expression = '';
      _firstOperand = null;
      _pendingOperator = null;
      _resetOnNextDigit = false;
    });
  }

  void _onBackspace() {
    setState(() {
      if (_resetOnNextDigit || _isError) {
        _display = '0';
      } else if (_display.length > 1) {
        _display = _display.substring(0, _display.length - 1);
      } else {
        _display = '0';
      }
      _resetOnNextDigit = false;
    });
  }

  void _setError() {
    _display = 'Error';
    _expression = '';
    _firstOperand = null;
    _pendingOperator = null;
    _resetOnNextDigit = true;
  }

  double? _calculate(double a, double b, String operator) {
    switch (operator) {
      case '+':
        return a + b;
      case '-':
        return a - b;
      case '×':
        return a * b;
      case '÷':
        return b == 0 ? null : a / b;
    }
    return null;
  }

  String _formatNumber(double value) {
    if (value.isNaN || value.isInfinite) return 'Error';
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    return double.parse(value.toStringAsFixed(10)).toString();
  }

  Widget _key(
    String label, {
    required VoidCallback onTap,
    Color background = _digitColor,
    Color foreground = Colors.white,
    int flex = 1,
  }) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.all(5),
        child: Material(
          color: background,
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: onTap,
            child: Center(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w600,
                  color: foreground,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _row(List<Widget> children) {
    return Expanded(child: Row(children: children));
  }

  Widget _buildKeyboard() {
    return Column(
      children: [
        _row([
          _key('C',
              onTap: _onClear,
              background: _functionColor,
              foreground: Colors.black),
          _key('⌫',
              onTap: _onBackspace,
              background: _functionColor,
              foreground: Colors.black),
          _key('÷',
              onTap: () => _onOperator('÷'),
              background: _operatorColor),
          _key('×',
              onTap: () => _onOperator('×'),
              background: _operatorColor),
        ]),
        _row([
          _key('7', onTap: () => _onDigit('7')),
          _key('8', onTap: () => _onDigit('8')),
          _key('9', onTap: () => _onDigit('9')),
          _key('-',
              onTap: () => _onOperator('-'),
              background: _operatorColor),
        ]),
        _row([
          _key('4', onTap: () => _onDigit('4')),
          _key('5', onTap: () => _onDigit('5')),
          _key('6', onTap: () => _onDigit('6')),
          _key('+',
              onTap: () => _onOperator('+'),
              background: _operatorColor),
        ]),
        _row([
          _key('1', onTap: () => _onDigit('1')),
          _key('2', onTap: () => _onDigit('2')),
          _key('3', onTap: () => _onDigit('3')),
          _key('=',
              onTap: _onEquals,
              background: _operatorColor),
        ]),
        _row([
          _key('0', onTap: () => _onDigit('0'), flex: 3),
          _key('.', onTap: _onDecimal),
        ]),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Expanded(
                flex: 2,
                child: Container(
                  alignment: Alignment.bottomRight,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        _expression,
                        style: const TextStyle(
                          fontSize: 20,
                          color: Colors.white54,
                        ),
                      ),
                      const SizedBox(height: 8),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          _display,
                          style: const TextStyle(
                            fontSize: 64,
                            fontWeight: FontWeight.w300,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(flex: 3, child: _buildKeyboard()),
            ],
          ),
        ),
      ),
    );
  }
}
