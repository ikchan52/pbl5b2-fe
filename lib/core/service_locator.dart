import 'package:get_it/get_it.dart';

// Import semua file service yang udah rapi di foldernya masing-masing
import '../features/auth/services/auth_service.dart';
import '../features/user/services/user_service.dart';
import '../features/admin/services/admin_service.dart';
import '../features/machine/services/hardware_service.dart';

// Bikin instance global untuk pemanggilan service
final getIt = GetIt.instance;

void setupServiceLocator() {
  // 1. Mendaftarkan Jembatan API (Services)
  // Pakai registerLazySingleton biar hemat memori
  getIt.registerLazySingleton<AuthService>(() => AuthService());
  getIt.registerLazySingleton<UserService>(() => UserService());
  getIt.registerLazySingleton<AdminService>(() => AdminService());
  getIt.registerLazySingleton<HardwareService>(() => HardwareService());
}