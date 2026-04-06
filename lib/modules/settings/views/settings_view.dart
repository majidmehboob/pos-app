import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../viewmodels/theme_viewmodel.dart';
import '../viewmodels/app_settings_viewmodel.dart';
import '../viewmodels/locale_viewmodel.dart';
import '../../../core/auth/roles.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../widgets/pos_dialog.dart';

class SettingsView extends ConsumerWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final fontFamily = ref.watch(fontFamilyProvider);
    final locale = ref.watch(localeProvider);
    final userRole = ref.watch(userRoleProvider);
    final appSettings = ref.watch(appSettingsProvider);
    final theme = Theme.of(context);

    final isMobile = ResponsiveBreakpoints.of(context).isMobile;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: CustomScrollView(
        slivers: [
          SliverAppBar.large(
            title: const Text('Settings', style: TextStyle(fontWeight: FontWeight.bold)),
            centerTitle: false,
            elevation: 0,
            backgroundColor: appSettings.isGlassyEffectEnabled ? Colors.transparent : theme.colorScheme.surface,
            flexibleSpace: appSettings.isGlassyEffectEnabled
              ? ClipRect(
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                    child: FlexibleSpaceBar(
                      background: Container(color: Colors.transparent),
                    ),
                  ),
                )
              : null,
            actions: [
              IconButton(onPressed: () {}, icon: const Icon(Icons.help_outline_rounded)),
              const SizedBox(width: 8),
            ],
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            sliver: isMobile
              ? SliverList(
                  delegate: SliverChildListDelegate([
                    _buildSectionHeader(theme, 'Profile & Security', 'Manage your account and access'),
                    _ModernSettingsTile(title: 'User Role', subtitle: 'Role: ${userRole.name.toUpperCase()}', icon: FontAwesomeIcons.userShield, color: Colors.blue, isGlassy: appSettings.isGlassyEffectEnabled, onTap: () => _showRoleDialog(context, userRole)),
                    const SizedBox(height: 24),
                    
                    _buildSectionHeader(theme, 'Business Tools', 'Thermal printing & table setup'),
                    _ModernSettingsSwitchTile(title: 'Table Management', subtitle: 'Restaurant tracking', value: appSettings.isTableSystemEnabled, icon: FontAwesomeIcons.tableCells, color: Colors.orange, isGlassy: appSettings.isGlassyEffectEnabled, onChanged: (v) => ref.read(appSettingsProvider.notifier).setTableSystemEnabled(v)),
                    _ModernSettingsTile(title: 'Printer Settings', subtitle: 'Hardware & connection', icon: FontAwesomeIcons.print, color: Colors.green, isGlassy: appSettings.isGlassyEffectEnabled, onTap: () => context.push('/settings/printer')),
                    _ModernSettingsTile(title: 'Receipt Design', subtitle: 'Logo & slip layout', icon: FontAwesomeIcons.fileInvoiceDollar, color: Colors.teal, isGlassy: appSettings.isGlassyEffectEnabled, onTap: () => context.push('/settings/receipt')),
                    const SizedBox(height: 24),

                    _buildSectionHeader(theme, 'App Preferences', 'Personalize look and feel'),
                    _ModernSettingsSwitchTile(title: 'Glassy Aesthetics', subtitle: 'Frosted backgrounds', value: appSettings.isGlassyEffectEnabled, icon: FontAwesomeIcons.wind, color: Colors.cyan, isGlassy: appSettings.isGlassyEffectEnabled, onChanged: (v) => ref.read(appSettingsProvider.notifier).setGlassyEffectEnabled(v)),
                    _ModernSettingsTile(title: 'Appearance', subtitle: 'Dark & Light themes', icon: FontAwesomeIcons.palette, color: Colors.purple, isGlassy: appSettings.isGlassyEffectEnabled, onTap: () => _showThemeDialog(context, themeMode)),
                    _ModernSettingsTile(title: 'Typography', subtitle: 'Font: $fontFamily', icon: FontAwesomeIcons.font, color: Colors.pink, isGlassy: appSettings.isGlassyEffectEnabled, onTap: () => _showFontDialog(context, fontFamily)),
                    _ModernSettingsTile(title: 'Language', subtitle: locale.languageCode == 'en' ? 'English US' : (locale.languageCode == 'ur' ? 'اردو (PK)' : 'Español ES'), icon: FontAwesomeIcons.language, color: Colors.indigo, isGlassy: appSettings.isGlassyEffectEnabled, onTap: () => _showLanguageDialog(context, locale)),
                    const SizedBox(height: 24),

                    _buildSectionHeader(theme, 'About', 'Software information'),
                    _ModernSettingsTile(title: 'App Version', subtitle: 'v1.0.0 (Enterprise)', icon: Icons.info_outline_rounded, color: Colors.grey, isGlassy: appSettings.isGlassyEffectEnabled, onTap: () {}),
                    const SizedBox(height: 100),
                  ]),
                )
              : SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 32,
                    crossAxisSpacing: 24,
                    childAspectRatio: 2.2, // Taller boxes for desktop
                  ),
                  delegate: SliverChildListDelegate([
                    _buildGridSection(theme, 'Profile & Security', 'Manage account access', [
                      _ModernSettingsTile(title: 'User Role', subtitle: 'Role: ${userRole.name.toUpperCase()}', icon: FontAwesomeIcons.userShield, color: Colors.blue, isGlassy: appSettings.isGlassyEffectEnabled, onTap: () => _showRoleDialog(context, userRole)),
                    ]),
                    _buildGridSection(theme, 'Business Tools', 'Printing & setup', [
                      _ModernSettingsSwitchTile(title: 'Table Management', subtitle: 'Restaurant tracking', value: appSettings.isTableSystemEnabled, icon: FontAwesomeIcons.tableCells, color: Colors.orange, isGlassy: appSettings.isGlassyEffectEnabled, onChanged: (v) => ref.read(appSettingsProvider.notifier).setTableSystemEnabled(v)),
                      _ModernSettingsTile(title: 'Printer Settings', subtitle: 'Hardware & connection', icon: FontAwesomeIcons.print, color: Colors.green, isGlassy: appSettings.isGlassyEffectEnabled, onTap: () => context.push('/settings/printer')),
                      _ModernSettingsTile(title: 'Receipt Design', subtitle: 'Logo & slip layout', icon: FontAwesomeIcons.fileInvoiceDollar, color: Colors.teal, isGlassy: appSettings.isGlassyEffectEnabled, onTap: () => context.push('/settings/receipt')),
                    ]),
                    _buildGridSection(theme, 'App Experience', 'Look and feel', [
                      _ModernSettingsSwitchTile(title: 'Glassy Aesthetics', subtitle: 'Frosted backgrounds', value: appSettings.isGlassyEffectEnabled, icon: FontAwesomeIcons.wind, color: Colors.cyan, isGlassy: appSettings.isGlassyEffectEnabled, onChanged: (v) => ref.read(appSettingsProvider.notifier).setGlassyEffectEnabled(v)),
                      _ModernSettingsTile(title: 'Appearance Mode', subtitle: 'Themes', icon: FontAwesomeIcons.palette, color: Colors.purple, isGlassy: appSettings.isGlassyEffectEnabled, onTap: () => _showThemeDialog(context, themeMode)),
                    ]),
                    _buildGridSection(theme, 'Localization', 'Font & Language', [
                      _ModernSettingsTile(title: 'Typography', subtitle: 'Font: $fontFamily', icon: FontAwesomeIcons.font, color: Colors.pink, isGlassy: appSettings.isGlassyEffectEnabled, onTap: () => _showFontDialog(context, fontFamily)),
                      _ModernSettingsTile(title: 'App Language', subtitle: locale.languageCode == 'en' ? 'English US' : (locale.languageCode == 'ur' ? 'اردو (PK)' : 'Español ES'), icon: FontAwesomeIcons.language, color: Colors.indigo, isGlassy: appSettings.isGlassyEffectEnabled, onTap: () => _showLanguageDialog(context, locale)),
                    ]),
                  ]),
                ),
          ),
          const SliverPadding(padding: EdgeInsets.only(bottom: 60)),
        ],
      ),
    );
  }

  Widget _buildGridSection(ThemeData theme, String title, String subtitle, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(theme, title, subtitle),
        ...children,
      ],
    );
  }

  Widget _buildSectionHeader(ThemeData theme, String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(width: 3, height: 16, decoration: BoxDecoration(color: theme.colorScheme.primary, borderRadius: BorderRadius.circular(4))),
              const SizedBox(width: 10),
              Text(title.toUpperCase(), style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.primary, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
            ],
          ),
          const SizedBox(height: 4),
          Text(subtitle, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withOpacity(0.5))),
        ],
      ),
    );
  }

  void _showRoleDialog(BuildContext context, UserRole currentRole) {
    PosDialog.show(
      context: context,
      title: 'User Role',
      icon: Icons.person_outline_rounded,
      content: Consumer(builder: (context, ref, _) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: UserRole.values.map((role) => RadioListTile<UserRole>(
            title: Text(role.name.toUpperCase()),
            value: role,
            groupValue: currentRole,
            onChanged: (value) {
              ref.read(userRoleProvider.notifier).state = value!;
              Navigator.of(context).pop();
            },
          )).toList(),
        );
      }),
    );
  }

  void _showThemeDialog(BuildContext context, ThemeMode currentMode) {
    PosDialog.show(
      context: context,
      title: 'Appearance',
      icon: Icons.palette_outlined,
      content: Consumer(builder: (context, ref, _) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildThemeOption(context, ref, 'System Default', ThemeMode.system, currentMode),
            _buildThemeOption(context, ref, 'Light Mode', ThemeMode.light, currentMode),
            _buildThemeOption(context, ref, 'Dark Mode', ThemeMode.dark, currentMode),
          ],
        );
      }),
    );
  }

  Widget _buildThemeOption(BuildContext context, WidgetRef ref, String label, ThemeMode mode, ThemeMode current) {
    return RadioListTile<ThemeMode>(
      title: Text(label),
      value: mode,
      groupValue: current,
      onChanged: (value) {
        ref.read(themeModeProvider.notifier).setThemeMode(value!);
        Navigator.of(context).pop();
      },
    );
  }

  void _showFontDialog(BuildContext context, String currentFont) {
    final fonts = ['Inter', 'Roboto', 'Outfit', 'Poppins', 'Montserrat'];
    
    PosDialog.show(
      context: context,
      title: 'Typography',
      icon: Icons.font_download_outlined,
      content: Consumer(builder: (context, ref, _) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: fonts.map((font) => RadioListTile<String>(
            title: Text(font),
            value: font,
            groupValue: currentFont,
            onChanged: (value) {
              ref.read(fontFamilyProvider.notifier).setFontFamily(value!);
              Navigator.of(context).pop();
            },
          )).toList(),
        );
      }),
    );
  }

  void _showLanguageDialog(BuildContext context, Locale currentLocale) {
    PosDialog.show(
      context: context,
      title: 'Language',
      icon: Icons.language_outlined,
      content: Consumer(builder: (context, ref, _) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<String>(
              title: const Text('English (United States)'),
              value: 'en',
              groupValue: currentLocale.languageCode,
              onChanged: (value) {
                ref.read(localeProvider.notifier).setLocale(Locale(value!));
                Navigator.of(context).pop();
              },
            ),
            RadioListTile<String>(
              title: const Text('Español (España)'),
              value: 'es',
              groupValue: currentLocale.languageCode,
              onChanged: (value) {
                ref.read(localeProvider.notifier).setLocale(Locale(value!));
                Navigator.of(context).pop();
              },
            ),
            RadioListTile<String>(
              title: const Text('اردو (پاکستان)'),
              value: 'ur',
              groupValue: currentLocale.languageCode,
              onChanged: (value) {
                ref.read(localeProvider.notifier).setLocale(Locale(value!));
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      }),
    );
  }
}

class _ModernSettingsTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final bool isGlassy;

  const _ModernSettingsTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
    this.isGlassy = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    final cardContent = Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isGlassy ? theme.colorScheme.surface.withOpacity(0.4) : theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: theme.colorScheme.outline.withOpacity(0.08)),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      Text(subtitle, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withOpacity(0.6))),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: theme.colorScheme.onSurface.withOpacity(0.3), size: 20),
              ],
            ),
          ),
        ),
      ),
    );

    if (isGlassy) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: cardContent,
        ),
      ).animate().fadeIn(duration: 400.ms).slideX(begin: 0.05);
    }

    return cardContent.animate().fadeIn(duration: 400.ms).slideX(begin: 0.05);
  }
}

class _ModernSettingsSwitchTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final bool value;
  final ValueChanged<bool> onChanged;
  final bool isGlassy;

  const _ModernSettingsSwitchTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.value,
    required this.onChanged,
    this.isGlassy = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    final cardContent = Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isGlassy ? theme.colorScheme.surface.withOpacity(0.4) : theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: theme.colorScheme.outline.withOpacity(0.08)),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    Text(subtitle, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withOpacity(0.6))),
                  ],
                ),
              ),
              Switch.adaptive(
                value: value, 
                onChanged: onChanged,
                activeColor: theme.colorScheme.primary,
              ),
            ],
          ),
        ),
      ),
    );

    if (isGlassy) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: cardContent,
        ),
      ).animate().fadeIn(duration: 400.ms).slideX(begin: 0.05);
    }

    return cardContent.animate().fadeIn(duration: 400.ms).slideX(begin: 0.05);
  }
}
