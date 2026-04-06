import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../../core/auth/roles.dart';
import '../../settings/viewmodels/app_settings_viewmodel.dart';
import '../../settings/viewmodels/theme_viewmodel.dart';
import '../../../core/tutorial/tutorial_viewmodel.dart';
import '../../../core/tutorial/tutorial_keys.dart';

class DashboardView extends ConsumerWidget {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final userRole = ref.watch(userRoleProvider);
    final appSettings = ref.watch(appSettingsProvider);
    final isTableSystemEnabled = appSettings.isTableSystemEnabled;
    final isGlassy = appSettings.isGlassyEffectEnabled;

    final isDesktop = ResponsiveBreakpoints.of(context).isDesktop;
    final isTablet = ResponsiveBreakpoints.of(context).isTablet;

    bool hasAccess(String module) => RolePermissions.hasPermission(userRole, module);

    // Trigger tutorial if not shown
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(tutorialProvider.notifier).startTour();
    });

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Dashboard', style: TextStyle(fontWeight: FontWeight.w600)),
        centerTitle: false,
        backgroundColor: isGlassy ? Colors.transparent : theme.colorScheme.surface,
        elevation: 0,
        flexibleSpace: isGlassy 
          ? ClipRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                child: Container(color: Colors.transparent),
              ),
            )
          : null,
        actions: [
          IconButton(icon: const Icon(Icons.notifications_none_rounded), onPressed: () {}),
          IconButton(
            key: TutorialKeys.settingsKey,
            icon: const Icon(Icons.settings_outlined), 
            onPressed: () => context.push('/settings')
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildGreeting(theme, userRole),
                  const SizedBox(height: 32),
                  _buildQuickStats(context, isGlassy, TutorialKeys.dashboardStatsKey),
                  const SizedBox(height: 40),
                  
                  // Main Content Grid (Charts & Actions)
                  if (isDesktop || isTablet)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 3,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Sales Overview', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                              const SizedBox(height: 16),
                              _buildChart(theme, isGlassy),
                              const SizedBox(height: 40),
                              Text('Recent Transactions', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                              const SizedBox(height: 16),
                              _buildRecentTransactions(theme, isGlassy),
                            ],
                          ),
                        ),
                        const SizedBox(width: 32),
                        Expanded(
                          flex: 2,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Quick Actions', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                              const SizedBox(height: 16),
                              _buildActionsGrid(context, hasAccess, isTableSystemEnabled, isGlassy, isDesktop ? 2 : 2, TutorialKeys.quickActionsKey),
                            ],
                          ),
                        ),
                      ],
                    )
                  else
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Sales Overview', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 16),
                        _buildChart(theme, isGlassy),
                        const SizedBox(height: 32),
                        Text('Quick Actions', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 16),
                        _buildActionsGrid(context, hasAccess, isTableSystemEnabled, isGlassy, 2, TutorialKeys.quickActionsKey),
                        const SizedBox(height: 32),
                        Text('Recent Transactions', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 16),
                        _buildRecentTransactions(theme, isGlassy),
                      ],
                    ),
                  const SizedBox(height: 100), // Bottom padding for FAB/Navbar
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGreeting(ThemeData theme, UserRole userRole) {
    final now = DateTime.now();
    final greeting = now.hour < 12 ? 'Good Morning' : (now.hour < 18 ? 'Good Afternoon' : 'Good Evening');
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$greeting, ${userRole.name.toUpperCase()}',
          style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900, letterSpacing: -0.5),
        ),
        const SizedBox(height: 4),
        Text(
          DateFormat('EEEE, MMMM d, yyyy').format(now),
          style: TextStyle(color: theme.colorScheme.onSurface.withOpacity(0.5), fontWeight: FontWeight.w500),
        ),
      ],
    );
  }

  Widget _buildQuickStats(BuildContext context, bool isGlassy, GlobalKey key) {
    final isMobile = ResponsiveBreakpoints.of(context).isMobile;
    
    final stats = [
      _StatCardData(label: 'Total Revenue', value: '\$4,250.00', trend: '+12.5%', isPositive: true, icon: Icons.monetization_on_rounded, color: const Color(0xFF4CAF50)),
      _StatCardData(label: 'Total Orders', value: '142', trend: '+5.2%', isPositive: true, icon: Icons.shopping_bag_rounded, color: const Color(0xFF2196F3)),
      _StatCardData(label: 'Low Stock', value: '12', trend: '-2.1%', isPositive: false, icon: Icons.warning_rounded, color: const Color(0xFFFF9800)),
      _StatCardData(label: 'Active Tables', value: '8/12', trend: 'Stable', isPositive: true, icon: Icons.table_bar_rounded, color: const Color(0xFF9C27B0)),
    ];

    final grid = LayoutBuilder(
      key: key,
      builder: (context, constraints) {
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: constraints.maxWidth > 1200 ? 4 : (constraints.maxWidth > 800 ? 3 : 2),
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1.3, // Taller cards to prevent overflow
          ),
          itemCount: stats.length,
          itemBuilder: (context, index) => _ModernStatCard(data: stats[index], isGlassy: isGlassy),
        );
      },
    );

    if (isMobile) {
      return SingleChildScrollView(
        key: key,
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        child: Row(
          children: stats.map((s) => Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: _ModernStatCard(data: s, isGlassy: isGlassy),
          )).toList(),
        ),
      );
    }

    return grid;
  }

  Widget _buildActionsGrid(BuildContext context, bool Function(String) hasAccess, bool isTableSystemEnabled, bool isGlassy, int crossAxisCount, GlobalKey key) {
    final actions = [
      if (hasAccess('pos')) {'icon': FontAwesomeIcons.cashRegister, 'label': 'POS', 'color': const Color(0xFF6C63FF), 'path': '/pos'},
      if (isTableSystemEnabled && hasAccess('orders')) {'icon': FontAwesomeIcons.tableCells, 'label': 'Tables', 'color': const Color(0xFFFF8A65), 'path': '/tables'},
      if (hasAccess('products')) {'icon': FontAwesomeIcons.boxOpen, 'label': 'Products', 'color': const Color(0xFF4FC3F7), 'path': '/products'},
      if (hasAccess('orders')) {'icon': FontAwesomeIcons.fileInvoice, 'label': 'Orders', 'color': const Color(0xFF81C784), 'path': '/orders'},
      {'icon': FontAwesomeIcons.idCard, 'label': 'Staff', 'color': const Color(0xFFBA68C8), 'path': '/employees'},
      {'icon': FontAwesomeIcons.truck, 'label': 'Vendors', 'color': const Color(0xFFF06292), 'path': '/vendors'},
    ];

    return GridView.builder(
      key: key,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 1.4,
      ),
      itemCount: actions.length,
      itemBuilder: (context, index) {
        final act = actions[index];
        return _ModernDashboardCard(
          icon: act['icon'] as IconData,
          label: act['label'] as String,
          color: act['color'] as Color,
          isGlassy: isGlassy,
          onTap: () => context.push(act['path'] as String),
        ).animate().fadeIn(duration: 400.ms, delay: (index * 50).ms).slideY(begin: 0.1);
      },
    );
  }

  Widget _buildChart(ThemeData theme, bool isGlassy) {
    return Container(
      height: 300,
      padding: const EdgeInsets.fromLTRB(12, 24, 24, 12),
      decoration: BoxDecoration(
        color: isGlassy ? theme.colorScheme.surface.withOpacity(0.4) : theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: theme.colorScheme.outline.withOpacity(0.05)),
      ),
      child: LineChart(
        LineChartData(
          gridData: FlGridData(show: true, drawVerticalLine: false, horizontalInterval: 1, getDrawingHorizontalLine: (v) => FlLine(color: theme.colorScheme.outline.withOpacity(0.05), strokeWidth: 1)),
          titlesData: FlTitlesData(
            show: true,
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 30, interval: 1, getTitlesWidget: (v, m) {
              const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
              if (v.toInt() >= 0 && v.toInt() < days.length) return Padding(padding: const EdgeInsets.only(top: 8.0), child: Text(days[v.toInt()], style: TextStyle(color: theme.colorScheme.onSurface.withOpacity(0.4), fontSize: 11)));
              return const Text('');
            })),
            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          borderData: FlBorderData(show: false),
          lineBarsData: [
            LineChartBarData(
              spots: const [FlSpot(0, 3), FlSpot(1, 4), FlSpot(2, 3.5), FlSpot(3, 5), FlSpot(4, 4), FlSpot(5, 6), FlSpot(6, 5)],
              isCurved: true,
              color: theme.colorScheme.primary,
              barWidth: 4,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(show: true, color: theme.colorScheme.primary.withOpacity(0.1)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentTransactions(ThemeData theme, bool isGlassy) {
    final transactions = [
      {'id': '#ORD-001', 'amount': '\$45.00', 'time': '10:42 AM', 'status': 'Completed'},
      {'id': '#ORD-002', 'amount': '\$12.50', 'time': '11:15 AM', 'status': 'Completed'},
      {'id': '#ORD-003', 'amount': '\$120.00', 'time': '12:05 PM', 'status': 'Pending'},
    ];

    return Column(
      children: transactions.map((tx) {
        final isCompleted = tx['status'] == 'Completed';
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isGlassy ? theme.colorScheme.surface.withOpacity(0.35) : theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: theme.colorScheme.outline.withOpacity(0.05)),
          ),
          child: Row(
            children: [
              CircleAvatar(backgroundColor: (isCompleted ? Colors.green : Colors.orange).withOpacity(0.1), child: Icon(isCompleted ? Icons.check : Icons.access_time, color: isCompleted ? Colors.green : Colors.orange, size: 20)),
              const SizedBox(width: 16),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(tx['id']!, style: const TextStyle(fontWeight: FontWeight.bold)), Text(tx['time']!, style: TextStyle(color: theme.colorScheme.onSurface.withOpacity(0.5), fontSize: 12))])),
              Text(tx['amount']!, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class _StatCardData {
  final String label, value, trend;
  final bool isPositive;
  final IconData icon;
  final Color color;
  _StatCardData({required this.label, required this.value, required this.trend, required this.isPositive, required this.icon, required this.color});
}

class _LegacyStatCard extends StatelessWidget {
  final _StatCardData data;
  final bool isGlassy;
  const _LegacyStatCard({required this.data, required this.isGlassy});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: 180,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: isGlassy ? theme.colorScheme.surface.withOpacity(0.35) : theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: theme.colorScheme.outline.withOpacity(0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(data.icon, color: data.color, size: 20),
              Text(data.trend, style: TextStyle(color: data.isPositive ? Colors.green : Colors.red, fontSize: 11, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 12),
          Text(data.value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
          Text(data.label, style: TextStyle(color: theme.colorScheme.onSurface.withOpacity(0.5), fontSize: 12, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}

class _ModernStatCard extends StatelessWidget {
  final _StatCardData data;
  final bool isGlassy;
  const _ModernStatCard({required this.data, required this.isGlassy});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final shadowColor = data.color.withOpacity(0.2);

    return Container(
      width: 190,
      height: 140,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          if (!isGlassy) BoxShadow(color: shadowColor, blurRadius: 20, offset: const Offset(0, 8)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: isGlassy ? 15 : 0, sigmaY: isGlassy ? 15 : 0),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: isGlassy 
                ? theme.colorScheme.surface.withOpacity(0.4) 
                : theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: isGlassy 
                  ? theme.colorScheme.primary.withOpacity(0.1) 
                  : theme.colorScheme.outline.withOpacity(0.08),
                width: 1.5,
              ),
            ),
            child: Stack(
              children: [
                // Background Accent Glow
                Positioned(
                  right: -20,
                  top: -20,
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [data.color.withOpacity(0.15), Colors.transparent],
                      ),
                    ),
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: data.color.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(data.icon, color: data.color, size: 20),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: (data.isPositive ? Colors.green : Colors.red).withOpacity(0.12),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                data.isPositive ? Icons.trending_up_rounded : Icons.trending_down_rounded,
                                color: data.isPositive ? Colors.green : Colors.red,
                                size: 12,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                data.trend,
                                style: TextStyle(
                                  color: data.isPositive ? Colors.green : Colors.red,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          data.value,
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.5,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          data.label,
                          style: TextStyle(
                            color: theme.colorScheme.onSurface.withOpacity(0.5),
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ).animate().fadeIn(duration: 600.ms, curve: Curves.easeOut).scale(begin: const Offset(0.95, 0.95), duration: 600.ms, curve: Curves.easeOutCubic);
  }
}

class _ModernDashboardCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  final bool isGlassy;

  const _ModernDashboardCard({required this.icon, required this.label, required this.color, required this.onTap, this.isGlassy = false});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        decoration: BoxDecoration(
          color: isGlassy ? color.withOpacity(0.3) : null,
          gradient: isGlassy ? null : LinearGradient(colors: [color.withOpacity(0.8), color], begin: Alignment.topLeft, end: Alignment.bottomRight),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Stack(
          children: [
            Positioned(right: -10, bottom: -10, child: Icon(icon, size: 64, color: Colors.white.withOpacity(0.1))),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(icon, color: Colors.white, size: 24),
                  Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
