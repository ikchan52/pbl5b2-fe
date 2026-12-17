import 'package:flutter/material.dart';
// FIX: Path udah disesuaiin masuk ke folder 'screens'
import '../../features/welcome/screens/splash_screen.dart';
import '../../features/welcome/screens/welcome_screen.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/register_screen.dart';
import '../../features/user/screens/main_layout.dart' as user_layout;
import '../../features/user/screens/cs_screen.dart';
import '../../features/transaction/screens/pilih_air_screen.dart';
import '../../features/transaction/screens/pembayaran_screen.dart';
import '../../features/transaction/screens/berhasil_screen.dart';
import '../../features/transaction/screens/gagal_screen.dart';
import '../../features/transaction/screens/pilih_air_poin_screen.dart';

// Import Screen Admin
import '../../features/admin/screens/dashboard_screen.dart'; 
import '../../features/admin/screens/profile_screen.dart';
import '../../features/admin/screens/machine_screen.dart';
import '../../features/admin/screens/water_inventory_screen.dart';
import '../../features/admin/screens/voucher_screen.dart';
import '../../features/admin/screens/transaction_screen.dart';
import '../../features/admin/screens/system_logs_screen.dart';
import '../../features/admin/screens/user_screen.dart';

class AppRoutes {
  static const String splash = '/splash';
  static const String welcome = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String userDashboard = '/user/dashboard';
  static const String userCs = '/user/cs';
  static const String pilihAir = '/user/pilihAir';
  static const String pembayaran = '/user/pembayaran';
  static const String berhasil = '/user/berhasil';
  static const String gagal = '/user/gagal';
  static const String pilihAirPoin = '/user/pilihAirPoin';
  // --- ADMIN ROUTES ---
  static const String adminDashboard = '/admin/dashboard';
  static const String adminProfile = '/admin/profile';
  static const String adminMachines = '/admin/machines';
  static const String adminInventory = '/admin/water_inventory';
  static const String adminVoucher = '/admin/vouchers';
  static const String adminTransactions = '/admin/transactions';
  static const String adminLogs = '/admin/logs';
  static const String adminUsers = '/admin/users';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen(), settings: settings);
      case welcome:
        return MaterialPageRoute(builder: (_) => const WelcomeScreen(), settings: settings);
      case login:
        return MaterialPageRoute(builder: (_) => const LoginScreen(), settings: settings);
      case register:
        return MaterialPageRoute(builder: (_) => const RegisterScreen(), settings: settings);
      case userDashboard:
        return MaterialPageRoute(builder: (_) => const user_layout.MainLayout(), settings: settings);
        
      // ADMIN PAGES
      case adminDashboard:
        return MaterialPageRoute(builder: (_) => const AdminDashboardScreen(), settings: settings);
      case adminProfile:
        return MaterialPageRoute(builder: (_) => const ProfileScreen(), settings: settings);
      case adminMachines:
        return MaterialPageRoute(builder: (_) => const MachineScreen(), settings: settings);
      case adminInventory:
        return MaterialPageRoute(builder: (_) => const WaterInventoryScreen(), settings: settings);
      case adminVoucher:
        return MaterialPageRoute(builder: (_) => const VoucherScreen(), settings: settings);
      case adminTransactions:
        return MaterialPageRoute(builder: (_) => const TransactionScreen(), settings: settings);
      case adminLogs:
        return MaterialPageRoute(builder: (_) => const SystemLogsScreen(), settings: settings);
      case adminUsers:
        return MaterialPageRoute(builder: (_) => const UserScreen(), settings: settings);
        
      case userCs:
        return _slideUpRoute(const CsScreen(), settings);
      case pilihAir:
        return _slideUpRoute(const PilihAirScreen(), settings);
      case pembayaran:
        return _slideRightRoute(const PembayaranScreen(), settings);
      case berhasil:
        return _fadeRoute(const BerhasilScreen(), settings);
      case gagal:
        return _fadeRoute(const GagalScreen(), settings);
      case pilihAirPoin:
        return _slideUpRoute(const PilihAirPoinScreen(), settings);

      default:
        return MaterialPageRoute(
          builder: (_) => const Scaffold(body: Center(child: Text('Route not found!'))),
        );
    }
  }

  // --- LOGIKA ANIMASI ---
  static PageRouteBuilder _slideUpRoute(Widget page, RouteSettings settings) {
    return PageRouteBuilder(
      settings: settings,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(0.0, 1.0); 
        const end = Offset.zero;
        const curve = Curves.easeOutQuart;
        var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
        return SlideTransition(position: animation.drive(tween), child: child);
      },
    );
  }

  static PageRouteBuilder _slideRightRoute(Widget page, RouteSettings settings) {
    return PageRouteBuilder(
      settings: settings,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(1.0, 0.0); 
        const end = Offset.zero;
        const curve = Curves.easeOutQuart;
        var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
        return SlideTransition(position: animation.drive(tween), child: child);
      },
    );
  }

  static PageRouteBuilder _fadeRoute(Widget page, RouteSettings settings) {
    return PageRouteBuilder(
      settings: settings,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(opacity: animation, child: child);
      },
    );
  }
}