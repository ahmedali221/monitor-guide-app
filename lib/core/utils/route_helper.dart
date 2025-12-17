import '../../features/auth/model/user_model.dart';

class RouteHelper {
  /// Get the appropriate route based on user role
  static String getRouteForRole(UserModel user) {
    final role = user.role?.toLowerCase();

    switch (role) {
      case 'admin':
        return '/admin';
      case 'guide':
      case 'monitor':
      default:
        return '/home';
    }
  }

  /// Check if user can access a route based on role
  static bool canAccessRoute(String route, UserModel? user) {
    if (user == null) return false;

    final role = user.role?.toLowerCase();

    // Admin routes
    if (route == '/admin') {
      return role == 'admin';
    }

    // Guide/Monitor routes (home, tours, records, etc.)
    if (route == '/home' ||
        route == '/tours' ||
        route == '/records' ||
        route == '/sync') {
      return role == 'guide' || role == 'monitor' || role == 'admin';
    }

    // Public routes (login)
    if (route == '/') {
      return true;
    }

    // Default: allow access
    return true;
  }
}
