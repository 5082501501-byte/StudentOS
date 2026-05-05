import 'dart:math';
import 'package:flutter/material.dart';

class CalculatorWidget extends StatefulWidget {
  const CalculatorWidget({super.key});

  @override
  State<CalculatorWidget> createState() => _CalculatorWidgetState();
}

class _CalculatorWidgetState extends State<CalculatorWidget> {
  String _output = "0";
  String _input = "";
  double num1 = 0;
  double num2 = 0;
  String operand = "";

  void _buttonPressed(String buttonText) {
    setState(() {
      if (buttonText == "C") {
        _input = "";
        _output = "0";
        num1 = 0;
        num2 = 0;
        operand = "";
      } 
      // Basic Operators
      else if (["+", "-", "*", "/"].contains(buttonText)) {
        num1 = double.tryParse(_output) ?? 0;
        operand = buttonText;
        _input = "";
      } 
      // Scientific Functions
      else if (buttonText == "√") {
        double val = double.tryParse(_output) ?? 0;
        _output = sqrt(val).toString();
        _input = _output;
      } 
      else if (buttonText == "x²") {
        double val = double.tryParse(_output) ?? 0;
        _output = (val * val).toString();
        _input = _output;
      }
      else if (buttonText == "sin") {
        double val = double.tryParse(_output) ?? 0;
        // Converts degrees to radians
        _output = sin(val * (pi / 180)).toStringAsFixed(4);
        _input = _output;
      }
      else if (buttonText == "cos") {
        double val = double.tryParse(_output) ?? 0;
        _output = cos(val * (pi / 180)).toStringAsFixed(4);
        _input = _output;
      }
      // Calculation
      else if (buttonText == "=") {
        num2 = double.tryParse(_output) ?? 0;
        if (operand == "+") _output = (num1 + num2).toString();
        if (operand == "-") _output = (num1 - num2).toString();
        if (operand == "*") _output = (num1 * num2).toString();
        if (operand == "/") _output = (num2 != 0 ? (num1 / num2) : "Error").toString();
        
        num1 = 0;
        num2 = 0;
        operand = "";
        _input = _output;
      } 
      // Number Input
      else {
        _input = _input + buttonText;
        _output = _input;
      }

      // Cleanup trailing zeros
      if (_output.contains(".0") && !_output.contains(RegExp(r'[1-9]$'))) {
        if (_output != "0") _output = _output.replaceAll(".0", "");
      }
    });
  }

  Widget _buildButton(String text, Color color, {int flex = 1}) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.all(2.0),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 18),
            backgroundColor: color,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
          onPressed: () => _buttonPressed(text),
          child: Text(text, style: const TextStyle(fontSize: 18, color: Colors.white)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      child: Column(
        children: [
          // Display Area
          Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.black26,
              borderRadius: BorderRadius.circular(8)
            ),
            child: Text(_output, 
              style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Colors.blueAccent)),
          ),
          const SizedBox(height: 10),
          // Button Grid
          Column(children: [
            Row(children: [
              _buildButton("sin", Colors.blueGrey[700]!),
              _buildButton("cos", Colors.blueGrey[700]!),
              _buildButton("√", Colors.blueGrey[700]!),
              _buildButton("x²", Colors.blueGrey[700]!),
            ]),
            Row(children: [
              _buildButton("7", Colors.grey[850]!),
              _buildButton("8", Colors.grey[850]!),
              _buildButton("9", Colors.grey[850]!),
              _buildButton("/", Colors.orange),
            ]),
            Row(children: [
              _buildButton("4", Colors.grey[850]!),
              _buildButton("5", Colors.grey[850]!),
              _buildButton("6", Colors.grey[850]!),
              _buildButton("*", Colors.orange),
            ]),
            Row(children: [
              _buildButton("1", Colors.grey[850]!),
              _buildButton("2", Colors.grey[850]!),
              _buildButton("3", Colors.grey[850]!),
              _buildButton("-", Colors.orange),
            ]),
            Row(children: [
              _buildButton("C", Colors.redAccent),
              _buildButton("0", Colors.grey[850]!),
              _buildButton("=", Colors.blue),
              _buildButton("+", Colors.orange),
            ]),
          ])
        ],
      ),
    );
  }
}