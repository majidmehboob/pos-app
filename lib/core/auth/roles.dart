import 'package:flutter_riverpod/flutter_riverpod.dart';

enum UserRole {
  admin,
  manager,
  cashier,
  inventoryManager,
}

final userRoleProvider = StateProvider<UserRole>((ref) => UserRole.admin);

class RolePermissions {
  static final Map<UserRole, List<String>> _rolePermissions = {
    UserRole.admin: [
      'dashboard',
      'pos',
      'orders',
      'inventory',
      'products',
      'expenses',
      'reports',
      'employees',
      'customers',
      'vendors',
      'settings',
    ],
    UserRole.manager: [
      'dashboard',
      'pos',
      'orders',
      'inventory',
      'products',
      'expenses',
      'reports',
      'customers',
      'vendors',
    ],
    UserRole.cashier: [
      'pos',
      'orders',
      'customers',
    ],
    UserRole.inventoryManager: [
      'inventory',
      'products',
      'vendors',
    ],
  };

  static bool hasPermission(UserRole role, String module) {
    return _rolePermissions[role]?.contains(module) ?? false;
  }
}
