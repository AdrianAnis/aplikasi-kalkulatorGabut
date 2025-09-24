import 'package:flutter/material.dart';

void main() {
  runApp(const KalkulatorApp());
}

class KalkulatorApp extends StatelessWidget {
  const KalkulatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: KalkulatorScreen(),
    );
  }
}

class KalkulatorScreen extends StatefulWidget {
  const KalkulatorScreen({super.key});

  @override
  State<KalkulatorScreen> createState() => _KalkulatorScreenState();
}

class _KalkulatorScreenState extends State<KalkulatorScreen> {
  String _output = "0";
  double? _firstNum;
  String _operator = "";
  bool _shouldResetOutput = false;

  void _press(String label) {
    setState(() {
      if (label == 'C') {
        _clearAll();
        return;
      }

      if (label == 'Kur' || label == '←') {
        // backspace
        if (_output.length > 1) {
          _output = _output.substring(0, _output.length - 1);
        } else {
          _output = "0";
        }
        return;
      }

      if (label == '%') {
        final val = double.tryParse(_output);
        if (val == null) {
          _output = 'Error';
        } else {
          _output = _formatDouble(val / 100);
          _shouldResetOutput = true;
        }
        return;
      }

      if (label == ',' || label == '.') {
        if (!_output.contains('.')) {
          _output += '.';
        }
        return;
      }

      if (_isOperator(label)) {
        _firstNum = double.tryParse(_output) ?? 0.0;
        _operator = label;
        _shouldResetOutput = true;
        return;
      }

      if (label == '=') {
        _calculateResult();
        return;
      }

      if (_shouldResetOutput || _output == "0") {
        _output = label;
        _shouldResetOutput = false;
      } else {
        _output += label;
      }
    });
  }

  bool _isOperator(String s) {
    return s == '+' || s == '-' || s == '×' || s == '÷';
  }

  void _calculateResult() {
    if (_operator.isEmpty || _firstNum == null) return;
    final second = double.tryParse(_output) ?? 0.0;
    double result;

    switch (_operator) {
      case '+':
        result = _firstNum! + second;
        break;
      case '-':
        result = _firstNum! - second;
        break;
      case '×':
        result = _firstNum! * second;
        break;
      case '÷':
        if (second == 0) {
          _output = 'Error';
          _operator = "";
          _firstNum = null;
          _shouldResetOutput = true;
          return;
        }
        result = _firstNum! / second;
        break;
      default:
        result = second;
    }

    if (result.isNaN || result.isInfinite) {
      _output = 'Error';
    } else {
      _output = _formatDouble(result);
    }

    _firstNum = result;
    _operator = "";
    _shouldResetOutput = true;
  }

  void _clearAll() {
    _output = "0";
    _firstNum = null;
    _operator = "";
    _shouldResetOutput = false;
  }

  String _formatDouble(double v) {
    if (v.isInfinite || v.isNaN) return 'Error';
    if (v == v.toInt()) return v.toInt().toString();
    // at most 6 decimal places, trim trailing zeros
    String s = v.toStringAsFixed(6);
    s = s.replaceFirst(RegExp(r'0+$'), '');
    s = s.replaceFirst(RegExp(r'\.$'), '');
    return s;
  }

  // Build single button
  Widget _buildButton(String label,
      {Color? bgColor, Color? textColor, double radius = 16}) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(6.0),
        child: Material(
          color: bgColor ?? Colors.blue[50],
          borderRadius: BorderRadius.circular(radius),
          child: InkWell(
            borderRadius: BorderRadius.circular(radius),
            onTap: () => _press(label),
            child: Container(
              height: 64,
              alignment: Alignment.center,
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 22,
                  color: textColor ?? Colors.black87,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final actionColor = Colors.blue[400];
    final controlColor = Colors.grey[300];

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    "Kalkulator Gabut",
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 5),
                  Text(
                    "Kalkulator yang dapat membantu kamu untuk mempermudah dalam menghitung",
                    style: TextStyle(color: Colors.black54),
                  ),
                ],
              ),
            ),

            // display
            Expanded(
              child: Container(
                margin: const EdgeInsets.all(20),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(30),
                ),
                alignment: Alignment.bottomRight,
                child: SelectableText(
                  _output,
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                    fontSize: 50,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Column(
                children: [
                  Row(
                    children: [
                      _buildButton('C', bgColor: Colors.grey[200]),
                      _buildButton('Kur', bgColor: Colors.grey[200]), // backspace
                      _buildButton('%', bgColor: Colors.grey[200]),
                      _buildButton('÷', bgColor: actionColor, textColor: Colors.white),
                    ],
                  ),
                  Row(
                    children: [
                      _buildButton('7'),
                      _buildButton('8'),
                      _buildButton('9'),
                      _buildButton('×', bgColor: actionColor, textColor: Colors.white),
                    ],
                  ),
                  Row(
                    children: [
                      _buildButton('4'),
                      _buildButton('5'),
                      _buildButton('6'),
                      _buildButton('-', bgColor: actionColor, textColor: Colors.white),
                    ],
                  ),
                  Row(
                    children: [
                      _buildButton('1'),
                      _buildButton('2'),
                      _buildButton('3'),
                      _buildButton('+', bgColor: actionColor, textColor: Colors.white),
                    ],
                  ),
                  Row(
                    children: [
                      _buildButton(',', bgColor: Colors.grey[200]),
                      _buildButton('0'),
                      _buildButton('=', bgColor: actionColor, textColor: Colors.white),
                      Expanded(child: Container()),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
