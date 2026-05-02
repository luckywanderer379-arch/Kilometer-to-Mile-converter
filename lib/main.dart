import 'package:flutter/material.dart';

void main() => runApp(const CalculatorApp());

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Calculator UI',
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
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
  String _display = '0';
  String _history = '';

  double? _firstNumber;
  String? _operator;
  bool _shouldClearDisplay = false;

  void _onButtonPressed(String value) {
    setState(() {
      if (value == 'AC') {
        _clear();
      } else if (value == '+/-') {
        _toggleSign();
      } else if (value == '%') {
        _percent();
      } else if (value == '.') {
        _inputDecimal();
      } else if (_isDigit(value)) {
        _inputDigit(value);
      } else if (_isOperator(value)) {
        _chooseOperator(value);
      } else if (value == '=') {
        _calculateResult();
      }
    });
  }

  void _clear() {
    _display = '0';
    _history = '';
    _firstNumber = null;
    _operator = null;
    _shouldClearDisplay = false;
  }

  void _inputDigit(String digit) {
    if (_display == '0' || _display == 'Error' || _shouldClearDisplay) {
      _display = digit;
      _shouldClearDisplay = false;
    } else {
      _display += digit;
    }
  }

  void _inputDecimal() {
    if (_display == 'Error' || _shouldClearDisplay) {
      _display = '0.';
      _shouldClearDisplay = false;
      return;
    }

    if (!_display.contains('.')) {
      _display += '.';
    }
  }

  void _toggleSign() {
    if (_display == '0' || _display == 'Error') return;

    if (_display.startsWith('-')) {
      _display = _display.substring(1);
    } else {
      _display = '-$_display';
    }
  }

  void _percent() {
    final number = double.tryParse(_display);
    if (number == null) return;

    _display = _formatNumber(number / 100);
  }

  void _chooseOperator(String newOperator) {
    final currentNumber = double.tryParse(_display);
    if (currentNumber == null) return;

    if (_firstNumber != null && _operator != null && !_shouldClearDisplay) {
      final result = _performCalculation(_firstNumber!, currentNumber, _operator!);

      if (result.isNaN || result.isInfinite) {
        _display = 'Error';
        _history = '';
        _firstNumber = null;
        _operator = null;
        _shouldClearDisplay = true;
        return;
      }

      _display = _formatNumber(result);
      _firstNumber = result;
    } else {
      _firstNumber = currentNumber;
    }

    _operator = newOperator;
    _history = '${_formatNumber(_firstNumber!)} $newOperator';
    _shouldClearDisplay = true;
  }

  void _calculateResult() {
    final secondNumber = double.tryParse(_display);

    if (_firstNumber == null || _operator == null || secondNumber == null) {
      return;
    }

    final result = _performCalculation(_firstNumber!, secondNumber, _operator!);

    _history =
    '${_formatNumber(_firstNumber!)} $_operator ${_formatNumber(secondNumber)}';

    if (result.isNaN || result.isInfinite) {
      _display = 'Error';
    } else {
      _display = _formatNumber(result);
    }

    _firstNumber = null;
    _operator = null;
    _shouldClearDisplay = true;
  }

  double _performCalculation(double first, double second, String operator) {
    switch (operator) {
      case '+':
        return first + second;
      case '−':
        return first - second;
      case '×':
        return first * second;
      case '÷':
        if (second == 0) {
          return double.nan;
        }
        return first / second;
      default:
        return second;
    }
  }

  bool _isDigit(String value) {
    return RegExp(r'^[0-9]$').hasMatch(value);
  }

  bool _isOperator(String value) {
    return value == '+' || value == '−' || value == '×' || value == '÷';
  }

  String _formatNumber(double number) {
    if (number.isInfinite || number.isNaN) {
      return 'Error';
    }

    if (number == number.roundToDouble()) {
      return number.toInt().toString();
    }

    String formatted = number.toStringAsFixed(8);

    while (formatted.contains('.') && formatted.endsWith('0')) {
      formatted = formatted.substring(0, formatted.length - 1);
    }

    if (formatted.endsWith('.')) {
      formatted = formatted.substring(0, formatted.length - 1);
    }

    return formatted;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0B0F),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              flex: 3,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Align(
                      alignment: Alignment.topRight,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                              const KilometerToMileScreen(),
                            ),
                          );
                        },
                        icon: const Icon(Icons.swap_horiz),
                        label: const Text('KM → MI'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFFFFB020),
                          side: const BorderSide(
                            color: Color(0xFFFFB020),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      _history,
                      style: const TextStyle(
                        fontSize: 24,
                        color: Colors.white54,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: Text(
                        _display,
                        style: const TextStyle(
                          fontSize: 56,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              flex: 7,
              child: Container(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    _row([
                      CalcButton(
                        label: 'AC',
                        type: BtnType.function,
                        onPressed: () => _onButtonPressed('AC'),
                      ),
                      CalcButton(
                        label: '+/-',
                        type: BtnType.function,
                        onPressed: () => _onButtonPressed('+/-'),
                      ),
                      CalcButton(
                        label: '%',
                        type: BtnType.function,
                        onPressed: () => _onButtonPressed('%'),
                      ),
                      CalcButton(
                        label: '÷',
                        type: BtnType.op,
                        onPressed: () => _onButtonPressed('÷'),
                      ),
                    ]),
                    _row([
                      CalcButton(
                        label: '7',
                        onPressed: () => _onButtonPressed('7'),
                      ),
                      CalcButton(
                        label: '8',
                        onPressed: () => _onButtonPressed('8'),
                      ),
                      CalcButton(
                        label: '9',
                        onPressed: () => _onButtonPressed('9'),
                      ),
                      CalcButton(
                        label: '×',
                        type: BtnType.op,
                        onPressed: () => _onButtonPressed('×'),
                      ),
                    ]),
                    _row([
                      CalcButton(
                        label: '4',
                        onPressed: () => _onButtonPressed('4'),
                      ),
                      CalcButton(
                        label: '5',
                        onPressed: () => _onButtonPressed('5'),
                      ),
                      CalcButton(
                        label: '6',
                        onPressed: () => _onButtonPressed('6'),
                      ),
                      CalcButton(
                        label: '−',
                        type: BtnType.op,
                        onPressed: () => _onButtonPressed('−'),
                      ),
                    ]),
                    _row([
                      CalcButton(
                        label: '1',
                        onPressed: () => _onButtonPressed('1'),
                      ),
                      CalcButton(
                        label: '2',
                        onPressed: () => _onButtonPressed('2'),
                      ),
                      CalcButton(
                        label: '3',
                        onPressed: () => _onButtonPressed('3'),
                      ),
                      CalcButton(
                        label: '+',
                        type: BtnType.op,
                        onPressed: () => _onButtonPressed('+'),
                      ),
                    ]),
                    _row([
                      CalcButton(
                        label: '0',
                        isWide: true,
                        onPressed: () => _onButtonPressed('0'),
                      ),
                      CalcButton(
                        label: '.',
                        onPressed: () => _onButtonPressed('.'),
                      ),
                      CalcButton(
                        label: '=',
                        type: BtnType.equals,
                        onPressed: () => _onButtonPressed('='),
                      ),
                    ]),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _row(List<CalcButton> children) {
    return Expanded(
      child: Row(
        children: children
            .map(
              (button) => Expanded(
            flex: button.isWide ? 2 : 1,
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: button,
            ),
          ),
        )
            .toList(),
      ),
    );
  }
}

class KilometerToMileScreen extends StatefulWidget {
  const KilometerToMileScreen({super.key});

  @override
  State<KilometerToMileScreen> createState() => _KilometerToMileScreenState();
}

class _KilometerToMileScreenState extends State<KilometerToMileScreen> {
  final TextEditingController _kilometerController = TextEditingController();

  double? _miles;
  String? _errorText;

  void _convert() {
    final input = _kilometerController.text.trim().replaceAll(',', '.');

    if (input.isEmpty) {
      setState(() {
        _miles = null;
        _errorText = null;
      });
      return;
    }

    final kilometers = double.tryParse(input);

    if (kilometers == null) {
      setState(() {
        _miles = null;
        _errorText = 'Please enter a valid number';
      });
      return;
    }

    if (kilometers < 0) {
      setState(() {
        _miles = null;
        _errorText = 'Distance cannot be negative';
      });
      return;
    }

    setState(() {
      _miles = kilometers * 0.621371;
      _errorText = null;
    });
  }

  @override
  void dispose() {
    _kilometerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final resultText = _miles == null
        ? 'Enter kilometers to see the result'
        : '${_miles!.toStringAsFixed(3)} miles';

    return Scaffold(
      backgroundColor: const Color(0xFF0B0B0F),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B0B0F),
        foregroundColor: Colors.white,
        title: const Text('Kilometer to Mile'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: const Color(0xFF14141B),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: const Color(0xFF2A2A35),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Convert kilometers to miles',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Type a distance in kilometers and the app will calculate the value in miles.',
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.white60,
                  ),
                ),
                const SizedBox(height: 24),
                TextField(
                  controller: _kilometerController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  textInputAction: TextInputAction.done,
                  onChanged: (_) => _convert(),
                  decoration: InputDecoration(
                    labelText: 'Kilometers',
                    hintText: 'For example: 10',
                    errorText: _errorText,
                    filled: true,
                    fillColor: const Color(0xFF1E1E26),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E1E26),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Text(
                    resultText,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: _miles == null ? 17 : 28,
                      fontWeight: FontWeight.w700,
                      color: _miles == null
                          ? Colors.white54
                          : const Color(0xFFFFB020),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Center(
                  child: Text(
                    'Result updates automatically',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.white38,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

enum BtnType { normal, op, function, equals }

class CalcButton extends StatelessWidget {
  final String label;
  final BtnType type;
  final bool isWide;
  final VoidCallback onPressed;

  const CalcButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.type = BtnType.normal,
    this.isWide = false,
  });

  @override
  Widget build(BuildContext context) {
    final Color bg;
    final Color fg;

    switch (type) {
      case BtnType.op:
        bg = const Color(0xFF2A2A35);
        fg = Colors.white;
        break;
      case BtnType.function:
        bg = const Color(0xFF1E1E26);
        fg = Colors.white70;
        break;
      case BtnType.equals:
        bg = const Color(0xFFFFB020);
        fg = Colors.black;
        break;
      case BtnType.normal:
        bg = const Color(0xFF14141B);
        fg = Colors.white;
        break;
    }

    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: bg,
        foregroundColor: fg,
        elevation: 0,
        padding: const EdgeInsets.symmetric(vertical: 18),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}