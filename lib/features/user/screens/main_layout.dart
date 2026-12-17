import 'dart:io';
import 'package:flutter/material.dart';
import 'dashboard_screen.dart';
import '../../machine/screens/map_screen.dart';
import '../../transaction/screens/history_screen.dart';
import 'profile_screen.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/service_locator.dart';
import '../../auth/services/auth_service.dart';
import '../../poin/screens/poin_screen.dart';

// TAMBAHAN: import halaman histori poin
import '../../poin/screens/poin_history_screen.dart';

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int _selectedIndex = 0;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // TAMBAHAN: penanda halaman histori poin
  bool _showPoinHistory = false;

  // TAMBAHAN: membuka histori poin
  void _openPoinHistory() {
    setState(() {
      _showPoinHistory = true;
    });
  }

  // TAMBAHAN: kembali ke halaman poin
  void _backFromPoinHistory() {
    setState(() {
      _showPoinHistory = false;
      _selectedIndex = 2;
    });
  }

  List<Widget> get _screens => [
    // FIX: DashboardScreen tidak menggunakan const dan menerima callback onTapPoin
    DashboardScreen(
      onTapPoin: () => _onItemTapped(2),
    ),
    const MapScreen(),

    // TAMBAHAN: callback untuk tombol History
    PoinScreen(onTapHistory: _openPoinHistory),

    const HistoryScreen(),
    ProfileScreen(
      onProfileUpdated: () {
        setState(() {});
      },
    ),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;

      // TAMBAHAN: tutup histori poin saat navbar ditekan
      _showPoinHistory = false;
    });
  }

  void _logout() async {
    await getIt<AuthService>().logout();
    if (mounted) {
      Navigator.pushReplacementNamed(context, AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = getIt<AuthService>().currentUser;
    final String userName = user?['name'] ?? 'User';
    final String userEmail = user?['email'] ?? 'user@gmail.com';
    final String? profilePicPath = user?['profile_picture_local'];
    final String? profilePicNet = user?['profile_picture'];

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        shape: const Border(
          bottom: BorderSide(color: Color(0xFFE5E7EB), width: 1),
        ),
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                'assets/logo.jpeg',
                width: 35,
                height: 35,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    const Icon(Icons.water_drop, color: Color(0xFF2563EB)),
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'WaterCharger',
              style: TextStyle(
                color: Color(0xFF1D4ED8),
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
          ],
        ),
        actions: [
          GestureDetector(
            onTap: () {
              _scaffoldKey.currentState?.openDrawer();
            },
            child: Padding(
              padding: const EdgeInsets.only(right: 20.0),
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: const Color(0xFFE0E7FF),
                    width: 2,
                  ),
                  color: const Color(0xFFF8FAFC),
                ),
                child:
                    profilePicPath != null &&
                        File(profilePicPath).existsSync()
                    ? ClipOval(
                        child: Image.file(
                          File(profilePicPath),
                          width: 38,
                          height: 38,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              const Icon(
                                Icons.person,
                                color: Color(0xFF94A3B8),
                                size: 20,
                              ),
                        ),
                      )
                    : (profilePicNet != null &&
                          profilePicNet.isNotEmpty &&
                          profilePicNet.startsWith('http')
                      ? ClipOval(
                          child: Image.network(
                            profilePicNet,
                            width: 38,
                            height: 38,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                const Icon(
                                  Icons.person,
                                  color: Color(0xFF94A3B8),
                                  size: 20,
                                ),
                          ),
                        )
                      : const Icon(
                          Icons.person,
                          color: Color(0xFF94A3B8),
                          size: 20,
                        )),
              ),
            ),
          ),
        ],
      ),

      drawer: Drawer(
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            topRight: Radius.circular(20),
            bottomRight: Radius.circular(20),
          ),
        ),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.only(
                top: 60,
                bottom: 30,
                left: 24,
                right: 24,
              ),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF2563EB), Color(0xFFA855F7)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 70,
                    height: 70,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.5),
                        width: 3,
                      ),
                      color: Colors.white.withValues(alpha: 0.2),
                    ),
                    child:
                        profilePicPath != null &&
                            File(profilePicPath).existsSync()
                        ? ClipOval(
                            child: Image.file(
                              File(profilePicPath),
                              width: 70,
                              height: 70,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  const Icon(
                                    Icons.person,
                                    size: 35,
                                    color: Colors.white,
                                  ),
                            ),
                          )
                        : (profilePicNet != null &&
                              profilePicNet.isNotEmpty &&
                              profilePicNet.startsWith('http')
                            ? ClipOval(
                                child: Image.network(
                                  profilePicNet,
                                  width: 70,
                                  height: 70,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) =>
                                      const Icon(
                                        Icons.person,
                                        size: 35,
                                        color: Colors.white,
                                      ),
                                ),
                              )
                            : const Icon(
                                Icons.person,
                                size: 35,
                                color: Colors.white,
                              )),
                  ),
                  Text(
                    userName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    userEmail,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.9),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 12),
                children: [
                  _buildDrawerItem(
                    icon: Icons.home_filled,
                    title: 'Beranda',
                    onTap: () {
                      Navigator.pop(context);
                      _onItemTapped(0);
                    },
                  ),
                  _buildDrawerItem(
                    icon: Icons.person,
                    title: 'Profil Saya',
                    onTap: () {
                      Navigator.pop(context);
                      _onItemTapped(4); // FIX: Profil ada di index 4
                    },
                  ),
                  _buildDrawerItem(
                    icon: Icons.history,
                    title: 'Riwayat Transaksi',
                    onTap: () {
                      Navigator.pop(context);
                      _onItemTapped(3); // FIX: Histori ada di index 3
                    },
                  ),

                  const Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                    child: Divider(
                      color: Color(0xFFF1F5F9),
                      height: 1,
                    ),
                  ),

                  _buildDrawerItem(
                    icon: Icons.headset_mic,
                    title: 'Customer Service AI',
                    color: const Color(0xFF2563EB),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushNamed(context, AppRoutes.userCs);
                    },
                  ),

                  _buildDrawerItem(
                    icon: Icons.logout,
                    title: 'Logout',
                    color: const Color(0xFFDC2626),
                    onTap: _logout,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),

      // TAMBAHAN: histori poin menggunakan AppBar dan navbar utama
      body: _showPoinHistory
          ? PoinHistoryScreen(
              onBackPressed: _backFromPoinHistory,
            )
          : _screens[_selectedIndex],

      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(
            top: BorderSide(color: Color(0xFFF1F5F9), width: 1),
          ),
        ),
        child: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          currentIndex: _selectedIndex,
          selectedItemColor: const Color(0xFF2563EB),
          unselectedItemColor: const Color(0xFF9CA3AF),
          selectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 11,
          ),
          unselectedLabelStyle: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
          onTap: _onItemTapped,
          items: const [
            BottomNavigationBarItem(
              icon: Padding(
                padding: EdgeInsets.only(bottom: 4),
                child: Icon(Icons.home_filled),
              ),
              label: 'Beranda',
            ),
            BottomNavigationBarItem(
              icon: Padding(
                padding: EdgeInsets.only(bottom: 4),
                child: Icon(Icons.location_on),
              ),
              label: 'Lokasi',
            ),
            BottomNavigationBarItem(
              icon: Padding(
                padding: EdgeInsets.only(bottom: 4),
                child: Icon(Icons.person),
              ),
              label: 'Poin',
            ),
            BottomNavigationBarItem(
              icon: Padding(
                padding: EdgeInsets.only(bottom: 4),
                child: Icon(Icons.history),
              ),
              label: 'Histori',
            ),
            BottomNavigationBarItem(
              icon: Padding(
                padding: EdgeInsets.only(bottom: 4),
                child: Icon(Icons.person),
              ),
              label: 'Profil',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color color = const Color(0xFF4B5563),
  }) {
    return ListTile(
      leading: Icon(icon, color: color, size: 22),
      title: Text(
        title,
        style: TextStyle(
          color: color,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 24),
      onTap: onTap,
    );
  }
}