import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/auth/auth_state.dart';
import '../../../database/app_database.dart';

class PinLoginView extends ConsumerStatefulWidget {
  const PinLoginView({super.key});

  @override
  ConsumerState<PinLoginView> createState() => _PinLoginViewState();
}

class _PinLoginViewState extends ConsumerState<PinLoginView> {
  String _pin = '';
  bool _isError = false;

  void _onDigitPress(String digit) {
    if (_pin.length < 4) {
      setState(() {
        _pin += digit;
        _isError = false;
      });
      if (_pin.length == 4) {
        _login();
      }
    }
  }

  void _onBackspace() {
    if (_pin.isNotEmpty) {
      setState(() {
        _pin = _pin.substring(0, _pin.length - 1);
        _isError = false;
      });
    }
  }

  Future<void> _login() async {
    final success = await ref.read(authProvider.notifier).login(_pin);
    if (!success) {
      if (mounted) {
        setState(() {
          _pin = '';
          _isError = true;
        });
        // Reset error after animation
        Future.delayed(const Duration(milliseconds: 600), () {
          if (mounted) setState(() => _isError = false);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final authState = ref.watch(authProvider);
    final cafe = authState.currentCafe;

    return Scaffold(
      body: Stack(
        children: [
          // Background
          _buildBackground(theme),
          
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Logo & Name
                    _buildLogoAndName(theme, cafe),
                    const SizedBox(height: 48),
                    
                    // PIN Dots
                    _buildPinDots(theme),
                    const SizedBox(height: 48),
                    
                    // PIN Pad
                    _buildPinPad(theme),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackground(ThemeData theme) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            theme.colorScheme.primary.withOpacity(0.05),
            theme.colorScheme.surface,
          ],
        ),
      ),
    );
  }

  Widget _buildLogoAndName(ThemeData theme, Cafe? cafe) {
    return Column(
      children: [
        if (cafe?.logoUrl != null)
          // Display actual logo if present
          Image.network(cafe!.logoUrl!, width: 80, height: 80)
        else
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(FontAwesomeIcons.robot, size: 48, color: theme.colorScheme.primary),
          ).animate().scale(duration: 600.ms, curve: Curves.elasticOut),
        const SizedBox(height: 16),
        Text(
          cafe?.name.toUpperCase() ?? 'ANTIGRAVITY POS',
          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, letterSpacing: 1.5),
        ).animate().fadeIn().slideY(begin: 0.1),
        const Text(
          'SECURE POS ACCESS',
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 4),
        ).animate().fadeIn(delay: 200.ms),
      ],
    );
  }

  Widget _buildPinDots(ThemeData theme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(4, (index) {
        final isActive = index < _pin.length;
        return Container(
          width: 18,
          height: 18,
          margin: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: isActive ? theme.colorScheme.primary : theme.colorScheme.outline.withOpacity(0.15),
            shape: BoxShape.circle,
            boxShadow: isActive ? [BoxShadow(color: theme.colorScheme.primary.withOpacity(0.3), blurRadius: 10, spreadRadius: 1)] : null,
          ),
        ).animate(target: _isError ? 1 : 0).shake(duration: 400.ms, hz: 4);
      }),
    );
  }

  Widget _buildPinPad(ThemeData theme) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(32),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          width: 340,
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface.withOpacity(0.4),
            borderRadius: BorderRadius.circular(32),
            border: Border.all(color: theme.colorScheme.outline.withOpacity(0.1)),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: ['1', '2', '3'].map(_buildPadButton).toList(),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: ['4', '5', '6'].map(_buildPadButton).toList(),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: ['7', '8', '9'].map(_buildPadButton).toList(),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  const SizedBox(width: 70),
                  _buildPadButton('0'),
                  _buildPadButton('backspace'),
                ],
              ),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(duration: 600.ms).scale(begin: const Offset(0.95, 0.95));
  }

  Widget _buildPadButton(String value) {
    final theme = Theme.of(context);
    final isBackspace = value == 'backspace';
    
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: isBackspace ? _onBackspace : () => _onDigitPress(value),
        borderRadius: BorderRadius.circular(20),
        child: Container(
          width: 70,
          height: 70,
          decoration: BoxDecoration(
            color: theme.colorScheme.onSurface.withOpacity(0.04),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Center(
            child: isBackspace
                ? const Icon(Icons.backspace_outlined, size: 24)
                : Text(value, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
          ),
        ),
      ),
    );
  }
}
