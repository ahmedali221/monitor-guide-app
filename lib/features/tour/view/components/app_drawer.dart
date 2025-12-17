import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/viewmodel/bloc/auth_cubit.dart';
import '../../../auth/viewmodel/bloc/auth_state.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.white,
      child: Column(
        children: [
          // Header
          const _DrawerHeader(),

          // Navigation Items
          Expanded(
            child: Container(
              color: AppTheme.lightBlue.withOpacity(0.3),
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  const SizedBox(height: 8),
                  _DrawerItem(
                    icon: Icons.home_rounded,
                    label: 'Home',
                    isSelected:
                        _isCurrentRoute(context, '/') ||
                        _isCurrentRoute(context, '/home'),
                    onTap: () {
                      Navigator.pop(context);
                      context.go('/home');
                    },
                  ),
                  _DrawerItem(
                    icon: Icons.tour_rounded,
                    label: 'Tours',
                    isSelected: _isCurrentRoute(context, '/tours'),
                    onTap: () {
                      Navigator.pop(context);
                      context.push('/tours');
                    },
                  ),
                  _DrawerItem(
                    icon: Icons.sync_rounded,
                    label: 'Sync Status',
                    isSelected: _isCurrentRoute(context, '/sync'),
                    onTap: () {
                      Navigator.pop(context);
                      context.push('/sync');
                    },
                  ),

                  // Admin menu item (only for admin users)
                  BlocBuilder<AuthCubit, AuthState>(
                    builder: (context, authState) {
                      if (authState is AuthAuthenticated &&
                          authState.user.role == 'admin') {
                        return _DrawerItem(
                          icon: Icons.admin_panel_settings_rounded,
                          label: 'Admin',
                          isSelected: _isCurrentRoute(context, '/admin'),
                          onTap: () {
                            Navigator.pop(context);
                            context.push('/admin');
                          },
                        );
                      }
                      return const SizedBox.shrink();
                    },
                  ),

                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 8,
                    ),
                    child: Divider(color: AppTheme.mediumBlue.withOpacity(0.5)),
                  ),

                  // Logout
                  _DrawerItem(
                    icon: Icons.logout_rounded,
                    label: 'Logout',
                    isSelected: false,
                    isDestructive: true,
                    onTap: () {
                      Navigator.pop(context);
                      _showLogoutDialog(context);
                    },
                  ),
                ],
              ),
            ),
          ),

          // Footer
          const _DrawerFooter(),
        ],
      ),
    );
  }

  bool _isCurrentRoute(BuildContext context, String route) {
    final currentLocation = GoRouterState.of(context).uri.toString();
    return currentLocation == route;
  }

  void _showLogoutDialog(BuildContext context) {
    // Get references before showing dialog to avoid context issues
    final authCubit = context.read<AuthCubit>();
    final router = GoRouter.of(context);

    showDialog(
      context: context,
      builder: (dialogContext) => BlocListener<AuthCubit, AuthState>(
        listener: (listenerContext, state) {
          if (state is AuthUnauthenticated) {
            // Close dialog first
            Navigator.of(dialogContext).pop();
            // Navigate to login after dialog closes and state is updated
            WidgetsBinding.instance.addPostFrameCallback((_) {
              router.go('/');
            });
          }
        },
        child: AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Icon(Icons.logout_rounded, color: Colors.red[400]),
              const SizedBox(width: 12),
              const Text('Logout'),
            ],
          ),
          content: const Text('Are you sure you want to logout?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text('Cancel', style: TextStyle(color: AppTheme.darkBlue)),
            ),
            ElevatedButton(
              onPressed: () {
                // Call logout - BlocListener will handle navigation
                authCubit.logout();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red[400],
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text('Logout'),
            ),
          ],
        ),
      ),
    );
  }
}

class _DrawerHeader extends StatelessWidget {
  const _DrawerHeader();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 24,
        bottom: 24,
        left: 20,
        right: 20,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppTheme.primaryBlue, AppTheme.darkBlue],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.lightBlue.withOpacity(0.3),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Colors.white.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: const Icon(Icons.mic_rounded, color: Colors.white, size: 32),
          ),
          const SizedBox(height: 16),
          const Text(
            'Monitor Guide',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppTheme.accentBlue.withOpacity(0.3),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text(
              'Audio Recording App',
              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final bool isDestructive;
  final VoidCallback onTap;

  const _DrawerItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = isDestructive
        ? Colors.red[400]
        : isSelected
        ? AppTheme.primaryBlue
        : AppTheme.darkBlue;

    final backgroundColor = isDestructive
        ? Colors.red.withOpacity(0.08)
        : isSelected
        ? AppTheme.mediumBlue.withOpacity(0.3)
        : Colors.transparent;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Material(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          splashColor: AppTheme.lightBlue,
          highlightColor: AppTheme.lightBlue.withOpacity(0.5),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppTheme.primaryBlue.withOpacity(0.15)
                        : isDestructive
                        ? Colors.red.withOpacity(0.1)
                        : AppTheme.lightBlue,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: color, size: 22),
                ),
                const SizedBox(width: 14),
                Text(
                  label,
                  style: TextStyle(
                    color: color,
                    fontSize: 16,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DrawerFooter extends StatelessWidget {
  const _DrawerFooter();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.lightBlue.withOpacity(0.5),
        border: Border(
          top: BorderSide(color: AppTheme.mediumBlue.withOpacity(0.3)),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.info_outline_rounded,
            size: 14,
            color: AppTheme.darkBlue.withOpacity(0.5),
          ),
          const SizedBox(width: 6),
          Text(
            'Version 1.0.0',
            style: TextStyle(
              color: AppTheme.darkBlue.withOpacity(0.5),
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
