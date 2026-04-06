import 'package:flutter/material.dart';

enum PosButtonType { primary, secondary, danger }

class PosButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color? color;
  final bool isLoading;
  final bool isFullWidth;
  final PosButtonType type;

  const PosButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.color,
    this.isLoading = false,
    this.isFullWidth = true,
    this.type = PosButtonType.primary,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    Color getBackgroundColor() {
      if (color != null) return color!;
      switch (type) {
        case PosButtonType.secondary:
          return theme.colorScheme.secondary;
        case PosButtonType.danger:
          return theme.colorScheme.error;
        case PosButtonType.primary:
        default:
          return theme.colorScheme.primary;
      }
    }

    Color getForegroundColor() {
      switch (type) {
        case PosButtonType.secondary:
          return theme.colorScheme.onSecondary;
        case PosButtonType.danger:
          return theme.colorScheme.onError;
        case PosButtonType.primary:
        default:
          return theme.colorScheme.onPrimary;
      }
    }

    Widget buttonChild = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: isFullWidth ? MainAxisSize.max : MainAxisSize.min,
      children: [
        if (icon != null && !isLoading) ...[
          Icon(icon, size: 20),
          const SizedBox(width: 8),
        ],
        if (isLoading)
          const SizedBox(
            height: 20,
            width: 20,
            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
          )
        else
          Text(
            label,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
      ],
    );

    return SizedBox(
      width: isFullWidth ? double.infinity : null,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: getBackgroundColor(),
          foregroundColor: getForegroundColor(),
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: buttonChild,
      ),
    );
  }
}
