import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/theme_controller.dart';
import '../auth/auth_controller.dart';
import '../auth/models/auth_user.dart';
import '../dashboard/presentation/dashboard_screen.dart';
import '../employees/presentation/employees_screen.dart';
import '../inventory/presentation/inventory_screen.dart';
import '../categories/presentation/categories_screen.dart';
import '../assignments/presentation/assignments_screen.dart';
import '../qr/presentation/qr_screen.dart';
import '../reports/presentation/reports_screen.dart';
import '../activity/presentation/activity_screen.dart';
import '../profile/presentation/profile_screen.dart';
import '../profile/presentation/settings_screen.dart';

enum AppDestination {
  dashboard,
  employees,
  inventory,
  categories,
  assignments,
  qrScanner,
  reports,
  activity,
  profile,
  settings,
}

class AppNavigationItem {
  final AppDestination destination;
  final String label;
  final IconData icon;
  final bool Function(AuthUser user) canView;

  const AppNavigationItem({
    required this.destination,
    required this.label,
    required this.icon,
    required this.canView,
  });
}

class AppNavigationShell extends StatefulWidget {
  final AuthController authController;
  final ThemeController themeController;

  const AppNavigationShell({
    super.key,
    required this.authController,
    required this.themeController,
  });

  @override
  State<AppNavigationShell> createState() => _AppNavigationShellState();
}

class _AppNavigationShellState extends State<AppNavigationShell> {
  AppDestination _selected = AppDestination.dashboard;

  static const _items = [
    AppNavigationItem(
      destination: AppDestination.dashboard,
      label: 'Dashboard',
      icon: Icons.dashboard_outlined,
      canView: _allUsers,
    ),
    AppNavigationItem(
      destination: AppDestination.employees,
      label: 'Employees',
      icon: Icons.badge_outlined,
      canView: _allUsers,
    ),
    AppNavigationItem(
      destination: AppDestination.inventory,
      label: 'Inventory',
      icon: Icons.inventory_2_outlined,
      canView: _allUsers,
    ),
    AppNavigationItem(
      destination: AppDestination.categories,
      label: 'Categories',
      icon: Icons.category_outlined,
      canView: _allUsers,
    ),
    AppNavigationItem(
      destination: AppDestination.assignments,
      label: 'Assignments',
      icon: Icons.assignment_outlined,
      canView: _allUsers,
    ),
    AppNavigationItem(
      destination: AppDestination.qrScanner,
      label: 'QR Scanner',
      icon: Icons.qr_code_scanner,
      canView: _allUsers,
    ),
    AppNavigationItem(
      destination: AppDestination.reports,
      label: 'Reports',
      icon: Icons.analytics_outlined,
      canView: _managers,
    ),
    AppNavigationItem(
      destination: AppDestination.activity,
      label: 'Activity Logs',
      icon: Icons.history,
      canView: _managers,
    ),
    AppNavigationItem(
      destination: AppDestination.profile,
      label: 'Profile',
      icon: Icons.person_outline,
      canView: _allUsers,
    ),
    AppNavigationItem(
      destination: AppDestination.settings,
      label: 'Settings',
      icon: Icons.settings_outlined,
      canView: _allUsers,
    ),
  ];

  static bool _allUsers(AuthUser user) => true;

  static bool _managers(AuthUser user) {
    return user.isAdmin || user.isInventoryManager;
  }

  List<AppNavigationItem> get _visibleItems {
    final user = widget.authController.currentUser;
    if (user == null) return const [];
    return _items.where((item) => item.canView(user)).toList();
  }

  void _select(AppDestination destination) {
    setState(() => _selected = destination);
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.authController.currentUser;
    if (user == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final items = _visibleItems;
    if (!items.any((item) => item.destination == _selected)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _select(AppDestination.dashboard);
      });
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 900;

        if (isDesktop) {
          return Scaffold(
            body: Row(
              children: [
                _DesktopSidebar(
                  user: user,
                  items: items,
                  selected: _selected,
                  onSelected: _select,
                  onLogout: widget.authController.logout,
                ),
                Expanded(
                  child: Column(
                    children: [
                      _TopApplicationBar(
                        title: _titleFor(_selected),
                        user: user,
                        onLogout: widget.authController.logout,
                      ),
                      Expanded(
                        child: _DestinationContent(
                          destination: _selected,
                          onNavigate: _select,
                          authController: widget.authController,
                          themeController: widget.themeController,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(_titleFor(_selected)),
            actions: [
              IconButton(
                tooltip: 'Logout',
                onPressed: widget.authController.logout,
                icon: const Icon(Icons.logout),
              ),
            ],
          ),
          drawer: Drawer(
            child: _MobileNavigation(
              user: user,
              items: items,
              selected: _selected,
              onSelected: (destination) {
                Navigator.of(context).pop();
                _select(destination);
              },
              onLogout: widget.authController.logout,
            ),
          ),
          body: _DestinationContent(
            destination: _selected,
            onNavigate: _select,
            authController: widget.authController,
            themeController: widget.themeController,
          ),
        );
      },
    );
  }

  String _titleFor(AppDestination destination) {
    final item = _items.firstWhere(
      (item) => item.destination == destination,
    );
    return item.label;
  }
}

class _DesktopSidebar extends StatelessWidget {
  final AuthUser user;
  final List<AppNavigationItem> items;
  final AppDestination selected;
  final ValueChanged<AppDestination> onSelected;
  final VoidCallback onLogout;

  const _DesktopSidebar({
    required this.user,
    required this.items,
    required this.selected,
    required this.onSelected,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: 272,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
          right: BorderSide(color: theme.dividerColor),
        ),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.inventory_2_outlined,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'R&D Inventory',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'Management',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              children: [
                for (final item in items)
                  _NavigationTile(
                    item: item,
                    active: selected == item.destination,
                    onTap: () => onSelected(item.destination),
                  ),
              ],
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(12),
            child: ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              leading: CircleAvatar(
                backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                child: Text(
                  user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              title: Text(
                user.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Text(user.role),
              trailing: IconButton(
                tooltip: 'Logout',
                onPressed: onLogout,
                icon: const Icon(Icons.logout),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MobileNavigation extends StatelessWidget {
  final AuthUser user;
  final List<AppNavigationItem> items;
  final AppDestination selected;
  final ValueChanged<AppDestination> onSelected;
  final VoidCallback onLogout;

  const _MobileNavigation({
    required this.user,
    required this.items,
    required this.selected,
    required this.onSelected,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const CircleAvatar(
                  backgroundColor: AppColors.primary,
                  child: Icon(
                    Icons.inventory_2_outlined,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.name,
                        style: Theme.of(context).textTheme.titleSmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(user.role),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              children: [
                for (final item in items)
                  _NavigationTile(
                    item: item,
                    active: selected == item.destination,
                    onTap: () => onSelected(item.destination),
                  ),
              ],
            ),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Logout'),
            onTap: onLogout,
          ),
        ],
      ),
    );
  }
}

class _NavigationTile extends StatelessWidget {
  final AppNavigationItem item;
  final bool active;
  final VoidCallback onTap;

  const _NavigationTile({
    required this.item,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = active
        ? AppColors.primary
        : Theme.of(context).textTheme.bodyMedium?.color;

    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: ListTile(
        onTap: onTap,
        selected: active,
        selectedTileColor: AppColors.primary.withValues(alpha: 0.10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        leading: Icon(item.icon, color: color),
        title: Text(
          item.label,
          style: TextStyle(
            color: color,
            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class _TopApplicationBar extends StatelessWidget {
  final String title;
  final AuthUser user;
  final VoidCallback onLogout;

  const _TopApplicationBar({
    required this.title,
    required this.user,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 72,
      padding: const EdgeInsets.symmetric(horizontal: 28),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(
          bottom: BorderSide(color: Theme.of(context).dividerColor),
        ),
      ),
      child: Row(
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const Spacer(),
          PopupMenuButton<String>(
            tooltip: 'Account menu',
            offset: const Offset(0, 48),
            itemBuilder: (context) => [
              PopupMenuItem(
                enabled: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.name,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    Text(user.email),
                    Text(user.role),
                  ],
                ),
              ),
              const PopupMenuDivider(),
              const PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout, size: 20),
                    SizedBox(width: 8),
                    Text('Logout'),
                  ],
                ),
              ),
            ],
            onSelected: (value) {
              if (value == 'logout') onLogout();
            },
            child: CircleAvatar(
              backgroundColor: AppColors.primary.withValues(alpha: 0.12),
              child: Text(
                user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DestinationContent extends StatelessWidget {
  final AppDestination destination;
  final ValueChanged<AppDestination> onNavigate;
  final AuthController authController;
  final ThemeController themeController;

  const _DestinationContent({
    required this.destination,
    required this.onNavigate,
    required this.authController,
    required this.themeController,
  });

  @override
  Widget build(BuildContext context) {
    if (destination == AppDestination.dashboard) {
      return DashboardScreen(
        authController: authController,
        onNavigate: onNavigate,
      );
    }
    if (destination == AppDestination.employees) {
      return EmployeesScreen(authController: authController);
    }
    if (destination == AppDestination.inventory) {
      return InventoryScreen(authController: authController);
    }
    if (destination == AppDestination.categories) {
      return CategoriesScreen(authController: authController);
    }
    if (destination == AppDestination.assignments) {
      return AssignmentsScreen(authController: authController);
    }
    if (destination == AppDestination.qrScanner) {
      return QrScreen(authController: authController);
    }
    if (destination == AppDestination.reports) {
      return ReportsScreen(authController: authController);
    }
    if (destination == AppDestination.activity) {
      return ActivityScreen(authController: authController);
    }
    if (destination == AppDestination.profile) {
      return ProfileScreen(authController: authController);
    }
    if (destination == AppDestination.settings) {
      return SettingsScreen(
        authController: authController,
        themeController: themeController,
      );
    }

    final item = AppDestination.values
        .firstWhere((value) => value == destination);
    final labels = {
      AppDestination.dashboard: 'Dashboard',
      AppDestination.employees: 'Employees',
      AppDestination.inventory: 'Inventory',
      AppDestination.categories: 'Categories',
      AppDestination.assignments: 'Assignments',
      AppDestination.qrScanner: 'QR Scanner',
      AppDestination.reports: 'Reports',
      AppDestination.activity: 'Activity Logs',
      AppDestination.profile: 'Profile',
      AppDestination.settings: 'Settings',
    };

    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                labels[item]!,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'No content is available for this destination.',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
