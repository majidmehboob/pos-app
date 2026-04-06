import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../l10n/app_localizations.dart';
import '../core/auth/roles.dart';
import '../core/auth/auth_state.dart';
import '../modules/settings/viewmodels/app_settings_viewmodel.dart';
import '../modules/dashboard/viewmodels/calculator_viewmodel.dart';
import '../widgets/tutorial_overlay.dart';
import '../core/tutorial/tutorial_keys.dart';
import 'package:flutter_animate/flutter_animate.dart';

class MainLayout extends ConsumerWidget {
  final Widget child;

  const MainLayout({
    super.key,
    required this.child,
  });

  int _calculateSelectedIndex(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    if (location.startsWith('/dashboard')) return 0;
    if (location.startsWith('/pos')) return 1;
    if (location.startsWith('/orders')) return 2;
    if (location.startsWith('/products') || location.startsWith('/inventory')) return 3;
    if (location.startsWith('/settings')) return 4;
    return 0;
  }

  void _onItemTapped(int index, BuildContext context) {
    switch (index) {
      case 0: context.go('/dashboard'); break;
      case 1: context.go('/pos'); break;
      case 2: context.go('/orders'); break;
      case 3: context.go('/products'); break;
      case 4: context.go('/settings'); break;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final theme = Theme.of(context);
    final selectedIndex = _calculateSelectedIndex(context);
    final localizations = AppLocalizations.of(context)!;
    final isGlassy = ref.watch(appSettingsProvider).isGlassyEffectEnabled;
    final location = GoRouterState.of(context).matchedLocation;
    
    final isDesktop = ResponsiveBreakpoints.of(context).isDesktop;
    final isTablet = ResponsiveBreakpoints.of(context).isTablet;
    final isMobile = ResponsiveBreakpoints.of(context).isMobile;

    final userRole = authState.currentUser?.role ?? 'cashier';
    final currentRole = UserRole.values.firstWhere((e) => e.name == userRole, orElse: () => UserRole.cashier);

    bool hasAccess(String module) => RolePermissions.hasPermission(currentRole, module);

    return Scaffold(
      extendBody: true,
      drawer: _PremiumDrawer(
        authState: authState,
        hasAccess: hasAccess,
        currentLocation: location,
        localizations: localizations,
      ),
      body: TutorialOverlay(
        child: Row(
          children: [
            // Desktop/Tablet Sidebar
            if (isDesktop || isTablet)
              _AdaptiveSidebar(
                key: TutorialKeys.sidebarKey,
                selectedIndex: selectedIndex,
                onItemTapped: (idx) => _onItemTapped(idx, context),
                isGlassy: isGlassy,
                localizations: localizations,
                isExpanded: isDesktop,
                hasAccess: hasAccess,
                authState: authState,
              ),
            
            Expanded(
              child: Builder(
                builder: (ctx) => Stack(
                  children: [
                    child,
                    // Floating hamburger button — only on Mobile
                    if (isMobile)
                      Positioned(
                        key: TutorialKeys.sidebarKey, // Use same key for mobile hamburger
                        top: MediaQuery.of(ctx).padding.top + 8,
                        left: 12,
                        child: _HamburgerButton(isGlassy: isGlassy),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: isMobile 
        ? SafeArea(
            child: Container(
              margin: const EdgeInsets.fromLTRB(24, 0, 24, 16),
              height: 64, // Fixed height for the bar
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(40),
                boxShadow: [
                  if (!isGlassy)
                    BoxShadow(
                      color: theme.shadowColor.withOpacity(0.12),
                      blurRadius: 25,
                      offset: const Offset(0, 10),
                    ),
                ],
              ),
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  // 1. Background Blur Layer (Clipped)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(40),
                    clipBehavior: Clip.antiAlias,
                    child: BackdropFilter(
                      filter: ImageFilter.blur(
                        sigmaX: isGlassy ? 20.0 : 0.0,
                        sigmaY: isGlassy ? 20.0 : 0.0,
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          color: isGlassy
                              ? theme.colorScheme.surface.withOpacity(0.4)
                              : theme.colorScheme.surface,
                          borderRadius: BorderRadius.circular(40),
                        ),
                      ),
                    ),
                  ),
                  
                  // 2. Interactive Content Layer (Tooltips can overflow)
                  Positioned.fill(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _NavBarItem(
                            icon: FontAwesomeIcons.house,
                          label: localizations.dashboard,
                          isSelected: selectedIndex == 0,
                          onTap: () => _onItemTapped(0, context),
                          size: 20,
                          isVisible: hasAccess('dashboard'),
                        ),
                        _NavBarItem(
                          icon: FontAwesomeIcons.cashRegister,
                          label: localizations.pointOfSale,
                          isSelected: selectedIndex == 1,
                          onTap: () => _onItemTapped(1, context),
                          size: 20,
                          isVisible: hasAccess('pos'),
                        ),
                        _NavBarItem(
                          icon: FontAwesomeIcons.fileInvoiceDollar,
                          label: localizations.orders,
                          isSelected: selectedIndex == 2,
                          onTap: () => _onItemTapped(2, context),
                          size: 20,
                          isVisible: hasAccess('orders'),
                        ),
                        _NavBarItem(
                          icon: FontAwesomeIcons.boxesStacked,
                          label: localizations.inventory,
                          isSelected: selectedIndex == 3,
                          onTap: () => _onItemTapped(3, context),
                          size: 20,
                          isVisible: hasAccess('inventory'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )
        : null,
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
// Adaptive Sidebar for Tablet/Desktop
// ──────────────────────────────────────────────────────────────────────────────
class _AdaptiveSidebar extends ConsumerWidget {
  final int selectedIndex;
  final Function(int) onItemTapped;
  final bool isGlassy;
  final AppLocalizations localizations;
  final bool isExpanded;
  final bool Function(String) hasAccess;
  final AuthState authState;

  const _AdaptiveSidebar({
    super.key,
    required this.selectedIndex,
    required this.onItemTapped,
    required this.isGlassy,
    required this.localizations,
    required this.hasAccess,
    required this.authState,
    this.isExpanded = true,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    
    return Container(
      width: isExpanded ? 260 : 80,
      decoration: BoxDecoration(
        color: isGlassy 
            ? theme.colorScheme.surface.withOpacity(0.3) 
            : theme.colorScheme.surface,
        border: Border(right: BorderSide(color: theme.colorScheme.outline.withOpacity(0.05))),
      ),
      child: Column(
        children: [
          const SizedBox(height: 40),
          // Logo/Brand
          if (isExpanded)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(FontAwesomeIcons.robot, color: Colors.white, size: 18),
                  ),
                  const SizedBox(width: 14),
                  const Text('ANTIGRAVITY', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                ],
              ),
            )
          else
            const Icon(FontAwesomeIcons.robot, size: 28),
          
          const SizedBox(height: 48),
          
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                if (hasAccess('dashboard'))
                _SidebarItem(
                  icon: FontAwesomeIcons.house,
                  label: localizations.dashboard,
                  isSelected: selectedIndex == 0,
                  onTap: () => onItemTapped(0),
                  isExpanded: isExpanded,
                ),
                if (hasAccess('pos'))
                _SidebarItem(
                  icon: FontAwesomeIcons.cashRegister,
                  label: localizations.pointOfSale,
                  isSelected: selectedIndex == 1,
                  onTap: () => onItemTapped(1),
                  isExpanded: isExpanded,
                ),
                if (hasAccess('orders'))
                _SidebarItem(
                  icon: FontAwesomeIcons.fileInvoiceDollar,
                  label: localizations.orders,
                  isSelected: selectedIndex == 2,
                  onTap: () => onItemTapped(2),
                  isExpanded: isExpanded,
                ),
                if (hasAccess('inventory') || hasAccess('products'))
                _SidebarItem(
                  icon: FontAwesomeIcons.boxesStacked,
                  label: localizations.inventory,
                  isSelected: selectedIndex == 3,
                  onTap: () => onItemTapped(3),
                  isExpanded: isExpanded,
                ),
                if (hasAccess('settings'))
                _SidebarItem(
                  icon: FontAwesomeIcons.gear,
                  label: localizations.settings,
                  isSelected: selectedIndex == 4,
                  onTap: () => onItemTapped(4),
                  isExpanded: isExpanded,
                ),
              ],
            ),
          ),
          
          // User Profile & Logout
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: isExpanded
                      ? Row(
                          children: [
                            CircleAvatar(
                              radius: 18,
                              backgroundColor: theme.colorScheme.primary.withOpacity(0.2),
                              child: const Icon(FontAwesomeIcons.userTie, size: 14),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    authState.currentUser?.name ?? 'Admin', 
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const Text('Online', style: TextStyle(color: Colors.green, fontSize: 11, fontWeight: FontWeight.w600)),
                                ],
                              ),
                            ),
                          ],
                        )
                      : const Icon(FontAwesomeIcons.userTie, size: 20),
                ),
                const SizedBox(height: 12),
                // NEW: Logout Button for Sidebar
                InkWell(
                  onTap: () {
                    ref.read(authProvider.notifier).logout();
                    context.go('/login');
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.error.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(FontAwesomeIcons.rightFromBracket, size: 14, color: theme.colorScheme.error),
                          if (isExpanded) ...[
                            const SizedBox(width: 10),
                            Text(
                              localizations.logout, 
                              style: TextStyle(color: theme.colorScheme.error, fontWeight: FontWeight.bold, fontSize: 13)
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final bool isExpanded;

  const _SidebarItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
    required this.isExpanded,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: EdgeInsets.symmetric(horizontal: isExpanded ? 16 : 8, vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? theme.colorScheme.primary.withOpacity(0.12) : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: isExpanded ? MainAxisAlignment.start : MainAxisAlignment.center,
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  Icon(
                    icon,
                    size: 18,
                    color: isSelected ? theme.colorScheme.primary : theme.colorScheme.onSurface.withOpacity(0.6),
                  ),
                  if (isSelected)
                    Positioned(
                      top: 0, right: 0,
                      child: Container(
                        width: 6, height: 6,
                        decoration: BoxDecoration(color: theme.colorScheme.primary, shape: BoxShape.circle, border: Border.all(color: theme.colorScheme.surface, width: 1)),
                      ),
                    ),
                ],
              ),
              if (isExpanded) ...[
                const SizedBox(width: 16),
                Text(
                  label,
                  style: TextStyle(
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                    color: isSelected ? theme.colorScheme.primary : theme.colorScheme.onSurface,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
// Floating hamburger button
// ──────────────────────────────────────────────────────────────────────────────
class _HamburgerButton extends StatelessWidget {
  final bool isGlassy;
  const _HamburgerButton({this.isGlassy = false});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final button = Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: isGlassy
            ? theme.colorScheme.surface.withOpacity(0.35)
            : theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          if (!isGlassy)
            BoxShadow(
              color: Colors.black.withOpacity(0.12),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
        ],
      ),
      child: Icon(
        FontAwesomeIcons.bars,
        size: 18,
        color: theme.colorScheme.onSurface,
      ),
    );

    return GestureDetector(
      onTap: () => Scaffold.of(context).openDrawer(),
      child: isGlassy
          ? ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                child: button,
              ),
            )
          : button,
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
// Premium Drawer
// ──────────────────────────────────────────────────────────────────────────────
class _PremiumDrawer extends ConsumerWidget {
  final AuthState authState;
  final bool Function(String) hasAccess;
  final String currentLocation;
  final AppLocalizations localizations;

  const _PremiumDrawer({
    required this.authState,
    required this.hasAccess,
    required this.currentLocation,
    required this.localizations,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme   = Theme.of(context);
    final isGlassy = ref.watch(appSettingsProvider).isGlassyEffectEnabled;
    final cafe = authState.currentCafe;
    final user = authState.currentUser;

    bool isActive(String path) => currentLocation.startsWith(path);

    void navigate(String path) {
      Navigator.pop(context);
      context.go(path);
    }

    return Drawer(
      width: 300,
      backgroundColor: Colors.transparent,
      child: ClipRRect(
        borderRadius: const BorderRadius.horizontal(right: Radius.circular(28)),
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: isGlassy ? 30 : 0,
            sigmaY: isGlassy ? 30 : 0,
          ),
          child: Container(
            decoration: BoxDecoration(
              color: isGlassy
                  ? theme.scaffoldBackgroundColor.withOpacity(0.7)
                  : theme.scaffoldBackgroundColor,
            ),
            child: SafeArea(
              child: Column(
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          theme.colorScheme.primary,
                          theme.colorScheme.primary.withOpacity(0.7),
                        ],
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          radius: 32,
                          backgroundColor: Colors.white.withOpacity(0.2),
                          child: (cafe?.logoUrl != null) 
                              ? Image.network(cafe!.logoUrl!, width: 32)
                              : const Icon(FontAwesomeIcons.robot, color: Colors.white, size: 28),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          cafe?.name ?? 'ANTIGRAVITY POS',
                          style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Logged in as: ${user?.name ?? 'Employee'}',
                          style: TextStyle(color: Colors.white.withOpacity(0.75), fontSize: 13, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.all(12),
                      children: [
                        _DrawerSection(label: 'Main'),
                        if (hasAccess('dashboard'))
                          _DrawerTile(icon: FontAwesomeIcons.chartPie, label: localizations.dashboard, isActive: isActive('/dashboard'), onTap: () => navigate('/dashboard')),
                        if (hasAccess('pos'))
                          _DrawerTile(icon: FontAwesomeIcons.cashRegister, label: localizations.pointOfSale, isActive: isActive('/pos'), onTap: () => navigate('/pos')),
                        if (hasAccess('orders'))
                          _DrawerTile(icon: FontAwesomeIcons.fileInvoiceDollar, label: localizations.orders, isActive: isActive('/orders'), onTap: () => navigate('/orders')),
                        const SizedBox(height: 8),
                        _DrawerSection(label: 'Catalog'),
                        if (hasAccess('products'))
                          _DrawerTile(icon: FontAwesomeIcons.tags, label: localizations.products, isActive: isActive('/products'), onTap: () => navigate('/products')),
                        if (hasAccess('inventory'))
                          _DrawerTile(icon: FontAwesomeIcons.boxesStacked, label: localizations.inventory, isActive: isActive('/inventory'), onTap: () => navigate('/inventory')),
                        const SizedBox(height: 8),
                        _DrawerSection(label: 'Tools'),
                        Consumer(builder: (context, ref, _) {
                          return _DrawerTile(
                            icon: FontAwesomeIcons.calculator,
                            label: 'Calculator',
                            isActive: false,
                            onTap: () {
                              Navigator.pop(context);
                              ref.read(globalCalculatorProvider.notifier).toggle();
                            },
                          );
                        }),
                        if (hasAccess('settings'))
                          _DrawerTile(icon: FontAwesomeIcons.gear, label: localizations.settings, isActive: isActive('/settings'), onTap: () => navigate('/settings')),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: InkWell(
                      onTap: () {
                        ref.read(authProvider.notifier).logout();
                        context.go('/login');
                      },
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(color: theme.colorScheme.error.withOpacity(0.08), borderRadius: BorderRadius.circular(14)),
                        child: Row(
                          children: [
                            Icon(FontAwesomeIcons.rightFromBracket, size: 18, color: theme.colorScheme.error),
                            const SizedBox(width: 14),
                            Text(localizations.logout, style: TextStyle(color: theme.colorScheme.error, fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DrawerSection extends StatelessWidget {
  final String label;
  const _DrawerSection({required this.label});
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(padding: const EdgeInsets.only(left: 12, bottom: 6, top: 4), child: Text(label.toUpperCase(), style: TextStyle(color: theme.colorScheme.onSurface.withOpacity(0.4), fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1.2)));
  }
}

class _DrawerTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;
  const _DrawerTile({required this.icon, required this.label, required this.isActive, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: isActive ? theme.colorScheme.primary.withOpacity(0.12) : Colors.transparent, borderRadius: BorderRadius.circular(14)),
          child: Row(
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  Icon(icon, size: 16, color: isActive ? theme.colorScheme.primary : theme.colorScheme.onSurface.withOpacity(0.55)),
                  if (isActive)
                    Positioned(
                      top: 0, right: 0,
                      child: Container(
                        width: 5, height: 5,
                        decoration: BoxDecoration(color: theme.colorScheme.primary, shape: BoxShape.circle, border: Border.all(color: theme.colorScheme.surface, width: 1)),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 14),
              Expanded(child: Text(label, style: TextStyle(fontSize: 15, fontWeight: isActive ? FontWeight.bold : FontWeight.w500, color: isActive ? theme.colorScheme.primary : theme.colorScheme.onSurface.withOpacity(0.8)))),
            ],
          ),
        ),
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
// Bottom nav bar item
// ──────────────────────────────────────────────────────────────────────────────
class _NavBarItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final double size;
  final bool isVisible;

  const _NavBarItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.size = 24.0,
    required this.isVisible,
  });

  @override
  Widget build(BuildContext context) {
    if (!isVisible) return const SizedBox.shrink();
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          // The Tooltip Label (Floats above)
          if (isSelected)
            Positioned(
              top: -38,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withOpacity(0.9),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: theme.colorScheme.primary.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Text(
                  label,
                  style: TextStyle(
                    color: theme.colorScheme.onPrimary,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.5, end: 0, curve: Curves.easeOutBack),
            ),

          // The Active Pill BG & Icon
          AnimatedContainer(
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeOutQuint,
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
            decoration: BoxDecoration(
              color: isSelected
                  ? theme.colorScheme.primary.withOpacity(0.12)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(32),
              boxShadow: isSelected ? [
                BoxShadow(
                  color: theme.colorScheme.primary.withOpacity(0.15),
                  blurRadius: 15,
                  spreadRadius: -5,
                )
              ] : null,
            ),
            child: Icon(
              icon,
              size: size,
              color: isSelected
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurface.withOpacity(0.4),
            ).animate(target: isSelected ? 1 : 0).scale(begin: const Offset(1, 1), end: const Offset(1.1, 1.1)),
          ),
        ],
      ),
    );
  }
}
