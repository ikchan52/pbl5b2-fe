import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'dart:convert';
import '../../../core/routes/app_routes.dart';

class AdminMainLayout extends StatefulWidget {
  final Widget body;

  const AdminMainLayout({super.key, required this.body});

  @override
  State<AdminMainLayout> createState() => _AdminMainLayoutState();
}

class _AdminMainLayoutState extends State<AdminMainLayout> {
  final _storage = const FlutterSecureStorage();
  
  String _adminName = 'Admin';
  String? _adminPhoto;

  @override
  void initState() {
    super.initState();
    _loadAdminData();
  }

  // Narik data nama & foto dari Secure Storage
  Future<void> _loadAdminData() async {
    String? name = await _storage.read(key: 'admin_name');
    String? photo = await _storage.read(key: 'admin_photo');
    
    if (mounted) {
      setState(() {
        if (name != null && name.isNotEmpty) _adminName = name;
        _adminPhoto = photo;
      });
    }
  }

  // Widget helper buat nampilin foto bunder
  Widget _buildProfileImage(double size, {double borderWidth = 2}) {
    // Kalau ada fotonya
    if (_adminPhoto != null && _adminPhoto!.startsWith('data:image')) {
      final base64String = _adminPhoto!.split(',').last;
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: borderWidth),
          image: DecorationImage(image: MemoryImage(base64Decode(base64String)), fit: BoxFit.cover),
        ),
      );
    }
    
    // FIX: Kalau gak ada foto, tampilkan Icon Orang Abu-abu
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.grey.shade300, // Background abu-abu muda
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: borderWidth),
      ),
      child: Icon(Icons.person, color: Colors.grey.shade500, size: size * 0.6), // Icon orang abu-abu gelap
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentRoute = ModalRoute.of(context)?.settings.name;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9), 
      
      // --- APPBAR ---
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        titleSpacing: 15,
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(color: const Color(0xFF1a56db), borderRadius: BorderRadius.circular(8)),
              child: const Icon(Icons.water_drop, color: Colors.white, size: 18),
            ),
            const SizedBox(width: 10),
            const Text('WaterCharger', style: TextStyle(color: Color(0xFF1a56db), fontWeight: FontWeight.bold, fontSize: 18)),
          ],
        ),
        actions: [
          Builder(
            builder: (context) => Padding(
              padding: const EdgeInsets.only(right: 15.0),
              child: GestureDetector(
                onTap: () => Scaffold.of(context).openDrawer(), 
                // Tampilan Foto di Navbar Kanan Atas
                child: _buildProfileImage(35, borderWidth: 1.5),
              ),
            ),
          ),
        ],
      ),
      
      // --- DRAWER (SIDEBAR KIRI) ---
      drawer: Drawer(
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.only(topRight: Radius.circular(20), bottomRight: Radius.circular(20)),
        ),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.only(top: 60, bottom: 30),
              decoration: const BoxDecoration(
                gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF3b30cc), Color(0xFF2a2185)]),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Tampilan Foto di Sidebar
                  _buildProfileImage(80),
                  const SizedBox(height: 15),
                  Text(_adminName, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  const Text('Administrator', style: TextStyle(color: Colors.white70, fontSize: 13)),
                ],
              ),
            ),
            const SizedBox(height: 15),
            _buildDrawerLink(context, 'Edit Profil Admin', Icons.manage_accounts_outlined, AppRoutes.adminProfile),
            const SizedBox(height: 5),
            ListTile(
              leading: const Icon(Icons.power_settings_new, color: Color(0xFFdc3545)),
              title: const Text('Logout System', style: TextStyle(color: Color(0xFFdc3545), fontWeight: FontWeight.bold, fontSize: 14)),
              onTap: () {
                _storage.deleteAll(); 
                Navigator.pushReplacementNamed(context, AppRoutes.login);
              }
            ),
          ],
        ),
      ),
      
      body: widget.body,

      // --- BOTTOM NAVIGATION ---
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -2))],
        ),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 5), // Padding disesuaikan biar lebih luas
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildBottomNavItem(context, Icons.grid_view_rounded, 'Dashboard', AppRoutes.adminDashboard, currentRoute == AppRoutes.adminDashboard, activeColor: const Color(0xFF2a2185)),
            // FIX: Rute untuk System Logs udah diisi '/admin/logs' dan logic status aktifnya udah nyala
            _buildBottomNavItem(context, Icons.warning_rounded, 'System Logs', '/admin/logs', currentRoute == '/admin/logs', forceIconColor: Colors.amber.shade600),
            _buildBottomNavItem(context, Icons.water_drop_outlined, 'Live Stock', AppRoutes.adminInventory, currentRoute == AppRoutes.adminInventory),
            _buildBottomNavItem(context, Icons.account_circle_outlined, 'My Profile', AppRoutes.adminProfile, currentRoute == AppRoutes.adminProfile),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerLink(BuildContext context, String title, IconData icon, String route) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFF444444)),
      title: Text(title, style: const TextStyle(color: Color(0xFF444444), fontWeight: FontWeight.bold, fontSize: 14)), 
      onTap: () {
        Navigator.pop(context); 
        if (ModalRoute.of(context)?.settings.name != route) {
          if (route == AppRoutes.adminDashboard) {
            Navigator.popUntil(context, (r) => r.settings.name == AppRoutes.adminDashboard || r.isFirst);
          } else {
            Navigator.pushReplacementNamed(context, route);
          }
        }
      },
    );
  }

  Widget _buildBottomNavItem(BuildContext context, IconData icon, String label, String route, bool isActive, {Color? activeColor, Color? forceIconColor}) {
    final textColor = isActive ? (activeColor ?? const Color(0xFF2a2185)) : const Color(0xFF999999);
    final iconColor = forceIconColor ?? textColor;
    final currentRoute = ModalRoute.of(context)?.settings.name;
    
    // FIX: Pakai Material + InkWell biar kliknya "Sat Set" dan area kliknya jauh lebih luas
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12), // Bikin pinggirannya melengkung pas diklik
        onTap: () {
          if (!isActive && route.isNotEmpty) {
            if (route == AppRoutes.adminDashboard) {
              Navigator.popUntil(context, (r) => r.settings.name == AppRoutes.adminDashboard || r.isFirst);
            } else if (currentRoute == AppRoutes.adminDashboard) {
              Navigator.pushNamed(context, route);
            } else {
              Navigator.pushReplacementNamed(context, route);
            }
          }
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6), // Area klik dilebarin
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: iconColor, size: 24),
              const SizedBox(height: 4),
              Text(label, style: TextStyle(color: textColor, fontSize: 10, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }
}