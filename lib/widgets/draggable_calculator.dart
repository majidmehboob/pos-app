import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class DraggableCalculator extends StatefulWidget {
  final Offset initialPosition;
  final VoidCallback onClose;

  const DraggableCalculator({
    super.key,
    required this.initialPosition,
    required this.onClose,
  });

  @override
  State<DraggableCalculator> createState() => _DraggableCalculatorState();
}

class _DraggableCalculatorState extends State<DraggableCalculator> {
  late Offset _position;
  String _output = '0';
  String _currentInput = '';
  double _num1 = 0;
  String _operator = '';

  @override
  void initState() {
    super.initState();
    _position = widget.initialPosition;
  }

  void _onButtonPressed(String buttonText) {
    setState(() {
      if ('0123456789.'.contains(buttonText)) {
        if (_currentInput == '0' && buttonText != '.') {
          _currentInput = buttonText;
        } else {
          _currentInput += buttonText;
        }
        _output = _currentInput;
      } else if (buttonText == 'C') {
        _currentInput = '';
        _output = '0';
        _num1 = 0;
        _operator = '';
      } else if ('+-*/'.contains(buttonText)) {
        if (_currentInput.isNotEmpty) {
          _num1 = double.parse(_currentInput);
          _operator = buttonText;
          _currentInput = '';
        }
      } else if (buttonText == '=') {
        if (_currentInput.isNotEmpty && _operator.isNotEmpty) {
          double num2 = double.parse(_currentInput);
          double result = 0;
          if (_operator == '+') result = _num1 + num2;
          if (_operator == '-') result = _num1 - num2;
          if (_operator == '*') result = _num1 * num2;
          if (_operator == '/') {
            if (num2 != 0) {
              result = _num1 / num2;
            } else {
              _output = 'Error';
              _currentInput = '';
              _operator = '';
              return;
            }
          }
          _output = result.toString().replaceAll(RegExp(r'\.0$'), '');
          _num1 = result;
          _currentInput = _output;
          _operator = '';
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Positioned(
      left: _position.dx,
      top: _position.dy,
      child: GestureDetector(
        onPanUpdate: (details) {
          setState(() {
            _position += details.delta;
          });
        },
        child: Material(
          elevation: 20,
          shadowColor: theme.colorScheme.primary.withOpacity(0.4),
          borderRadius: BorderRadius.circular(24),
          child: Container(
            width: 260,
            decoration: BoxDecoration(
              color: theme.colorScheme.surface.withOpacity(0.9),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: theme.colorScheme.outline.withOpacity(0.2)),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildHeader(context),
                  _buildDisplay(theme),
                  _buildButtons(theme),
                ],
              ),
            ),
          ),
        ).animate().scale(duration: 200.ms, curve: Curves.easeOut),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [theme.colorScheme.primary, theme.colorScheme.secondary],
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              const Icon(Icons.calculate_rounded, color: Colors.white, size: 18),
              const SizedBox(width: 8),
              Text(
                'Calculator',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.close_rounded, color: Colors.white, size: 18),
            onPressed: widget.onClose,
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }

  Widget _buildDisplay(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
      alignment: Alignment.centerRight,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (_operator.isNotEmpty)
            Text(
              '$_num1 $_operator',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.primary),
            ),
          Text(
            _output,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              letterSpacing: -1,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildButtons(ThemeData theme) {
    final buttons = [
      'C', '/', '*', '-',
      '7', '8', '9', '+',
      '4', '5', '6', '=',
      '1', '2', '3', '0',
    ];

    return Container(
      padding: const EdgeInsets.all(8),
      color: theme.colorScheme.surfaceVariant.withOpacity(0.2),
      child: GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 4,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        children: buttons.map((text) => _buildButton(text, theme)).toList(),
      ),
    );
  }

  Widget _buildButton(String text, ThemeData theme) {
    final bool isOperator = '+-*/='.contains(text);
    final bool isAction = text == 'C';
    
    Color bgColor = theme.colorScheme.surface;
    Color textColor = theme.colorScheme.onSurface;

    if (text == '=') {
      bgColor = theme.colorScheme.primary;
      textColor = theme.colorScheme.onPrimary;
    } else if (isOperator) {
      bgColor = theme.colorScheme.primaryContainer.withOpacity(0.5);
      textColor = theme.colorScheme.primary;
    } else if (isAction) {
      bgColor = theme.colorScheme.errorContainer.withOpacity(0.5);
      textColor = theme.colorScheme.error;
    }

    return InkWell(
      onTap: () => _onButtonPressed(text),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            if (text == '=')
              BoxShadow(
                color: theme.colorScheme.primary.withOpacity(0.3),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
          ],
        ),
        child: Center(
          child: Text(
            text,
            style: theme.textTheme.titleMedium?.copyWith(
              color: textColor,
              fontWeight: text == '=' ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }
}
