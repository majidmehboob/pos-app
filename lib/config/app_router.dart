import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../modules/pos/views/pos_view.dart';
import '../modules/dashboard/views/dashboard_view.dart';
import '../modules/settings/views/settings_view.dart';
import '../modules/settings/views/receipt_customization_view.dart';
import '../modules/settings/views/printer_settings/printer_settings_view.dart';
import '../modules/chat/views/chat_list_view.dart';
import '../modules/chat/views/chat_conversation_view.dart';
import '../modules/chat/models/chat_models.dart';
import '../modules/products/views/product_list_view.dart';
import '../modules/products/views/add_product_view.dart';
import '../modules/employees/views/employee_list_view.dart';
import '../modules/employees/views/add_employee_view.dart';
import '../modules/expenses/views/expense_list_view.dart';
import '../modules/expenses/views/add_expense_view.dart';
import '../modules/customers/views/customer_list_view.dart';
import '../modules/customers/views/add_customer_view.dart';
import '../modules/vendors/views/vendor_list_view.dart';
import '../modules/vendors/views/add_vendor_view.dart';
import '../modules/inventory/views/inventory_view.dart';
import '../modules/orders/views/order_history_view.dart';
import '../modules/reports/views/reports_view.dart';
import '../modules/tables/views/table_overview_view.dart';
import '../modules/auth/views/pin_login_view.dart';
import '../modules/auth/views/setup_view.dart';
import '../database/app_database.dart';
import '../core/auth/roles.dart';
import '../core/auth/auth_state.dart';
import '../widgets/main_layout.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();
final shellNavigatorKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  // Use a stable listenable that tracks auth state
  final notifier = _RiverpodRefreshStream(ref.watch(authProvider.notifier).stream);

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/dashboard',
    refreshListenable: notifier,
    redirect: (context, state) {
      // Access the latest auth state inside redirect logic
      final authState = ref.read(authProvider);
      
      if (authState.isLoading || !authState.isInitialized) return null;

      final isSetup = state.matchedLocation == '/setup';
      final isLogin = state.matchedLocation == '/login';

      if (authState.needsSetup) {
        return isSetup ? null : '/setup';
      }

      if (!authState.isAuthenticated) {
        return (isLogin || isSetup) ? null : '/login';
      }

      // If logged in and trying to access login/setup, go to dashboard
      if (isLogin || isSetup) {
        return '/dashboard';
      }

      // RBAC Check
      final role = authState.currentUser?.role;
      if (role != null) {
        final userRole = UserRole.values.firstWhere((e) => e.name == role, orElse: () => UserRole.cashier);
        final location = state.matchedLocation.substring(1).split('/')[0];
        if (location.isNotEmpty && 
            location != 'dashboard' && 
            location != 'pos' && 
            !RolePermissions.hasPermission(userRole, location)) {
          return '/dashboard';
        }
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const PinLoginView(),
      ),
      GoRoute(
        path: '/setup',
        builder: (context, state) => const SetupView(),
      ),
      ShellRoute(
        navigatorKey: shellNavigatorKey,
        builder: (context, state, child) {
          return MainLayout(child: child);
        },
        routes: [
          GoRoute(
            path: '/dashboard',
            builder: (context, state) => const DashboardView(),
          ),
          GoRoute(
            path: '/pos',
            builder: (context, state) {
              final tableId = state.uri.queryParameters['tableId'];
              return PosView(tableId: tableId);
            },
          ),
          GoRoute(
            path: '/orders',
            builder: (context, state) => const OrderHistoryView(),
          ),
          GoRoute(
            path: '/inventory',
            builder: (context, state) => const InventoryView(),
          ),
          GoRoute(
            path: '/vendors',
            builder: (context, state) => const VendorListView(),
            routes: [
              GoRoute(
                path: 'add',
                builder: (context, state) => const AddVendorView(),
              ),
            ],
          ),
          GoRoute(
            path: '/customers',
            builder: (context, state) => const CustomerListView(),
            routes: [
              GoRoute(
                path: 'add',
                builder: (context, state) => const AddCustomerView(),
              ),
            ],
          ),
          GoRoute(
            path: '/expenses',
            builder: (context, state) => const ExpenseListView(),
            routes: [
              GoRoute(
                path: 'add',
                builder: (context, state) => const AddExpenseView(),
              ),
            ],
          ),
          GoRoute(
            path: '/employees',
            builder: (context, state) => const EmployeeListView(),
            routes: [
              GoRoute(
                path: 'add',
                builder: (context, state) => const AddEmployeeView(),
              ),
              GoRoute(
                path: 'edit',
                builder: (context, state) {
                  final employee = state.extra as Employee;
                  return AddEmployeeView(employee: employee);
                },
              ),
            ],
          ),
          GoRoute(
            path: '/reports',
            builder: (context, state) => const ReportsView(),
          ),
          GoRoute(
            path: '/chat',
            builder: (context, state) => const ChatListView(),
            routes: [
              GoRoute(
                path: ':roomId',
                builder: (context, state) {
                  final roomId = state.pathParameters['roomId']!;
                  final room = state.extra as ChatRoom;
                  return ChatConversationView(roomId: roomId, room: room);
                },
              ),
            ],
          ),
          GoRoute(
            path: '/tables',
            builder: (context, state) => const TableOverviewView(),
          ),
          GoRoute(
            path: '/products',
            builder: (context, state) => const ProductListView(),
            routes: [
              GoRoute(
                path: 'add',
                builder: (context, state) => const AddProductView(),
              ),
              GoRoute(
                path: 'edit',
                builder: (context, state) {
                  final product = state.extra as Product;
                  return AddProductView(product: product);
                },
              ),
            ],
          ),
          GoRoute(
            path: '/settings',
            builder: (context, state) => const SettingsView(),
            routes: [
              GoRoute(
                path: 'receipt',
                builder: (context, state) => const ReceiptCustomizationView(),
              ),
              GoRoute(
                path: 'printer',
                builder: (context, state) => const PrinterSettingsView(),
              ),
            ],
          ),
        ],
      )
    ],
  );
});

class _RiverpodRefreshStream extends ChangeNotifier {
  _RiverpodRefreshStream(Stream stream) {
    stream.listen((_) {
      notifyListeners();
    });
  }
}
