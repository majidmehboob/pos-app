import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:uuid/uuid.dart';
import 'package:drift/drift.dart' hide Column;
import '../../../database/app_database.dart';
import '../../../core/auth/auth_state.dart';

class SetupView extends ConsumerStatefulWidget {
  const SetupView({super.key});

  @override
  ConsumerState<SetupView> createState() => _SetupViewState();
}

class _SetupViewState extends ConsumerState<SetupView> {
  final _pageController = PageController();
  int _currentStep = 0;

  // Step 1: Cafe Info
  final _cafeNameCtrl = TextEditingController();
  final _cafeAddressCtrl = TextEditingController();
  final _cafePhoneCtrl = TextEditingController();

  // Step 2: Admin Info
  final _adminNameCtrl = TextEditingController();
  final _adminPinCtrl = TextEditingController();

  void _next() {
    if (_currentStep < 1) {
      if (_currentStep == 0 && _cafeNameCtrl.text.trim().isEmpty) return;
      _pageController.nextPage(duration: 400.ms, curve: Curves.easeInOutExpo);
      setState(() => _currentStep++);
    } else {
      _finishSetup();
    }
  }

  Future<void> _finishSetup() async {
    if (_adminNameCtrl.text.trim().isEmpty || _adminPinCtrl.text.length != 4) return;

    final cafe = CafesTableCompanion.insert(
      id: const Uuid().v4(),
      name: _cafeNameCtrl.text.trim(),
      address: Value(_cafeAddressCtrl.text.trim()),
      phone: Value(_cafePhoneCtrl.text.trim()),
      isSetupComplete: const Value(true),
    );

    final admin = EmployeesTableCompanion.insert(
      id: const Uuid().v4(),
      name: _adminNameCtrl.text.trim(),
      role: 'admin',
      pin: Value(_adminPinCtrl.text.trim()),
    );

    await ref.read(authProvider.notifier).completeSetup(cafe, admin);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Stack(
        children: [
          // Background Gradient
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  theme.colorScheme.primary.withOpacity(0.05),
                  theme.colorScheme.surface,
                  theme.colorScheme.secondary.withOpacity(0.05),
                ],
              ),
            ),
          ),
          
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 500),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Header
                      _buildHeader(theme),
                      const SizedBox(height: 48),
                      
                      // Glass Card
                      _buildGlassCard(theme),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(ThemeData theme) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: theme.colorScheme.primary.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(FontAwesomeIcons.robot, size: 40, color: theme.colorScheme.primary),
        ).animate().scale(duration: 600.ms, curve: Curves.elasticOut),
        const SizedBox(height: 16),
        const Text(
          'ANTIGRAVITY POS',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: 2),
        ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.1),
        const Text(
          'SMART CAFE SETUP',
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 4),
        ).animate().fadeIn(delay: 400.ms),
      ],
    );
  }

  Widget _buildGlassCard(ThemeData theme) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(32),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
        child: Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface.withOpacity(0.4),
            borderRadius: BorderRadius.circular(32),
            border: Border.all(color: theme.colorScheme.outline.withOpacity(0.1)),
          ),
          child: SizedBox(
            height: 450,
            child: PageView(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _buildCafeStep(theme),
                _buildAdminStep(theme),
              ],
            ),
          ),
        ),
      ),
    ).animate().fadeIn(duration: 800.ms).slideY(begin: 0.05);
  }

  Widget _buildCafeStep(ThemeData theme) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text('CAFE PROFILE', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        const SizedBox(height: 8),
        Text('Configure your basic business details.', style: TextStyle(color: theme.colorScheme.onSurface.withOpacity(0.5))),
        const SizedBox(height: 32),
        _buildField(label: 'Cafe Name', controller: _cafeNameCtrl, icon: FontAwesomeIcons.shop),
        const SizedBox(height: 16),
        _buildField(label: 'Address', controller: _cafeAddressCtrl, icon: FontAwesomeIcons.locationDot),
        const SizedBox(height: 16),
        _buildField(label: 'Phone', controller: _cafePhoneCtrl, icon: FontAwesomeIcons.phone, keyboardType: TextInputType.phone),
        const Spacer(),
        _buildButton(label: 'CONTINUE', onPressed: _next),
      ],
    );
  }

  Widget _buildAdminStep(ThemeData theme) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text('ADMIN ACCOUNT', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        const SizedBox(height: 8),
        Text('Create the primary administrator account.', style: TextStyle(color: theme.colorScheme.onSurface.withOpacity(0.5))),
        const SizedBox(height: 32),
        _buildField(label: 'Full Name', controller: _adminNameCtrl, icon: FontAwesomeIcons.userShield),
        const SizedBox(height: 16),
        _buildField(label: '4-Digit PIN', controller: _adminPinCtrl, icon: FontAwesomeIcons.key, keyboardType: TextInputType.number, isObscure: true, maxLength: 4),
        const Spacer(),
        _buildButton(label: 'FINISH SETUP', onPressed: _next),
      ],
    );
  }

  Widget _buildField({required String label, required TextEditingController controller, required IconData icon, TextInputType? keyboardType, bool isObscure = false, int? maxLength}) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: isObscure,
      maxLength: maxLength,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Padding(padding: const EdgeInsets.all(12), child: Icon(icon, size: 16)),
        counterText: '',
        filled: true,
        fillColor: Theme.of(context).colorScheme.surface.withOpacity(0.5),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
      ),
    );
  }

  Widget _buildButton({required String label, required VoidCallback onPressed}) {
    return SizedBox(
      width: double.infinity,
      height: 60,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
        child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.5)),
      ),
    );
  }
}
