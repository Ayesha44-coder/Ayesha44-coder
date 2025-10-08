import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Colorful Calculator',
      theme: ThemeData(
        // This is the theme of your application.
        //
        // TRY THIS: Try running your application with "flutter run". You'll see
        // the application has a purple toolbar. Then, without quitting the app,
        //
        // This works for code too, not just values: Most code changes can be
        // tested with just a hot reload.
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const CalculatorPage(),
    );
  }
}

// ===================== CALCULATOR (Colorful + Keyboard) =====================
class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key});

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  final FocusNode _focusNode = FocusNode();

  String _input = '';
  String _operator = '';
  double? _firstNumber;
  String _display = '0';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _focusNode.requestFocus());
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  void _onNumber(String n) {
    setState(() {
      if (_input == '0') {
        _input = n;
      } else {
        _input += n;
      }
      _display = _input;
    });
  }

  void _onDot() {
    setState(() {
      if (_input.isEmpty) {
        _input = '0.';
      } else if (!_input.contains('.')) {
        _input += '.';
      }
      _display = _input.isEmpty ? '0' : _input;
    });
  }

  void _onOperator(String op) {
    setState(() {
      if (_input.isNotEmpty) {
        _firstNumber = double.tryParse(_input) ?? _firstNumber;
      }
      _operator = op;
      _input = '';
      _display = _formatNumber(_firstNumber);
    });
  }

  void _onClear() {
    setState(() {
      _input = '';
      _operator = '';
      _firstNumber = null;
      _display = '0';
    });
  }

  void _onBackspace() {
    setState(() {
      if (_input.isNotEmpty) {
        _input = _input.substring(0, _input.length - 1);
        _display = _input.isEmpty ? '0' : _input;
      }
    });
  }

  void _onEquals() {
    setState(() {
      if (_firstNumber == null || _operator.isEmpty) {
        _display = _input.isEmpty ? _display : _input;
        return;
      }
      final second = double.tryParse(_input.isEmpty ? '0' : _input) ?? 0.0;
      double result;
      switch (_operator) {
        case '+':
          result = (_firstNumber ?? 0) + second;
          break;
        case '-':
          result = (_firstNumber ?? 0) - second;
          break;
        case '×':
        case '*':
          result = (_firstNumber ?? 0) * second;
          break;
        case '÷':
        case '/':
          if (second == 0) {
            _display = 'Cannot divide by 0';
            _input = '';
            _firstNumber = null;
            _operator = '';
            return;
          }
          result = (_firstNumber ?? 0) / second;
          break;
        default:
          return;
      }
      _display = _formatNumber(result);
      _firstNumber = result;
      _input = '';
      _operator = '';
    });
  }

  String _formatNumber(double? n) {
    if (n == null) return '0';
    if (n % 1 == 0) return n.toInt().toString();
    var s = n.toStringAsFixed(10);
    if (s.contains('.')) {
      s = s.replaceFirst(RegExp(r'0+$'), '');
      if (s.endsWith('.')) s = s.substring(0, s.length - 1);
    }
    return s;
  }

  void _handleKey(RawKeyEvent e) {
    if (e is! RawKeyDownEvent) return;
    final key = e.logicalKey;
    final label = key.keyLabel;

    if (label.length == 1 && RegExp(r'[0-9]').hasMatch(label)) {
      _onNumber(label);
      return;
    }
    if (label == '.') {
      _onDot();
      return;
    }
    if (key == LogicalKeyboardKey.enter || key == LogicalKeyboardKey.numpadEnter) {
      _onEquals();
      return;
    }
    if (key == LogicalKeyboardKey.backspace) {
      _onBackspace();
      return;
    }
    if (key == LogicalKeyboardKey.escape || label.toUpperCase() == 'C' || key == LogicalKeyboardKey.delete) {
      _onClear();
      return;
    }
    switch (label) {
      case '+':
        _onOperator('+');
        return;
      case '-':
        _onOperator('-');
        return;
      case '*':
        _onOperator('*');
        return;
      case '/':
        _onOperator('/');
        return;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = _CalculatorColors.of(context);
    return Scaffold(
      backgroundColor: colors.bg,
      appBar: AppBar(
        title: const Text('Colorful Calculator'),
        centerTitle: true,
        backgroundColor: colors.appBar,
        foregroundColor: Colors.white,
        elevation: 2,
      ),
      body: RawKeyboardListener(
        focusNode: _focusNode,
        autofocus: true,
        onKey: _handleKey,
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () => _focusNode.requestFocus(),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth > 420;
              final contentWidth = isWide ? 420.0 : constraints.maxWidth;
              return Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: contentWidth),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _ResultDisplay(
                          value: _display,
                          operator: _operator,
                          colors: colors,
                        ),
                        const SizedBox(height: 12),
                        Expanded(child: _buildKeypad(colors)),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildKeypad(_CalculatorColors colors) {
    final buttons = <_CalcButton>[
      _CalcButton(text: 'C', color: colors.fn, onTap: _onClear),
      _CalcButton(text: '⌫', color: colors.fn, onTap: _onBackspace),
      _CalcButton(text: '÷', color: colors.op, onTap: () => _onOperator('/')),
      _CalcButton(text: '×', color: colors.op, onTap: () => _onOperator('*')),
      _CalcButton(text: '7', color: colors.num, onTap: () => _onNumber('7')),
      _CalcButton(text: '8', color: colors.num, onTap: () => _onNumber('8')),
      _CalcButton(text: '9', color: colors.num, onTap: () => _onNumber('9')),
      _CalcButton(text: '-', color: colors.op, onTap: () => _onOperator('-')),
      _CalcButton(text: '4', color: colors.num, onTap: () => _onNumber('4')),
      _CalcButton(text: '5', color: colors.num, onTap: () => _onNumber('5')),
      _CalcButton(text: '6', color: colors.num, onTap: () => _onNumber('6')),
      _CalcButton(text: '+', color: colors.op, onTap: () => _onOperator('+')),
      _CalcButton(text: '1', color: colors.num, onTap: () => _onNumber('1')),
      _CalcButton(text: '2', color: colors.num, onTap: () => _onNumber('2')),
      _CalcButton(text: '3', color: colors.num, onTap: () => _onNumber('3')),
      _CalcButton(text: '=', color: colors.eq, onTap: _onEquals),
      _CalcButton(text: '0', color: colors.num, onTap: () => _onNumber('0'), flex: 2),
      _CalcButton(text: '.', color: colors.num, onTap: _onDot),
    ];

    return GridView.count(
      physics: const BouncingScrollPhysics(),
      crossAxisCount: 4,
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      childAspectRatio: 1.1,
      children: buttons.map((b) {
        if (b.flex == 2) {
          return GridTile(
            child: Row(children: [
              Expanded(
                flex: 2,
                child: _CalcKey(label: b.text, color: b.color, onTap: b.onTap),
              ),
            ]),
          );
        }
        return _CalcKey(label: b.text, color: b.color, onTap: b.onTap);
      }).toList(),
    );
  }
}

class _CalcButton {
  final String text;
  final Color color;
  final VoidCallback onTap;
  final int flex;
  _CalcButton({required this.text, required this.color, required this.onTap, this.flex = 1});
}

class _CalcKey extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _CalcKey({super.key, required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 8, offset: const Offset(0, 3)),
            ],
          ),
          child: Center(
            child: Text(
              label,
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: Colors.white),
            ),
          ),
        ),
      ),
    );
  }
}

class _ResultDisplay extends StatelessWidget {
  final String value;
  final String operator;
  final _CalculatorColors colors;
  const _ResultDisplay({super.key, required this.value, required this.operator, required this.colors});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      height: 140,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: [colors.displayStart, colors.displayEnd],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.12), blurRadius: 10, offset: const Offset(0, 6)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 150),
            style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 18),
            child: Text(operator.isEmpty ? '' : 'Operator: $operator'),
          ),
          const SizedBox(height: 6),
          FittedBox(
            alignment: Alignment.centerRight,
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              maxLines: 1,
              style: const TextStyle(color: Colors.white, fontSize: 48, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}

class _CalculatorColors {
  final Color bg;
  final Color appBar;
  final Color displayStart;
  final Color displayEnd;
  final Color num;
  final Color op;
  final Color eq;
  final Color fn;

  _CalculatorColors({
    required this.bg,
    required this.appBar,
    required this.displayStart,
    required this.displayEnd,
    required this.num,
    required this.op,
    required this.eq,
    required this.fn,
});

  factory _CalculatorColors.of(BuildContext context) {
    return _CalculatorColors(
      bg: const Color(0xFF0F172A),
      appBar: const Color(0xFF1E293B),
      displayStart: const Color(0xFF06B6D4),
      displayEnd: const Color(0xFF9333EA),
      num: const Color(0xFF22C55E),
      op: const Color(0xFFF59E0B),
      eq: const Color(0xFFEF4444),
      fn: const Color(0xFF3B82F6),
    );
  }
}
