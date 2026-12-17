import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../admin/services/admin_service.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _mapController = MapController();
  final AdminService _adminService = AdminService();
  List<dynamic> _machines = [];
  bool _isLoading = true;
  
  // FIX SINKRONISASI MAPS: Tambahkan Auto-Refresh di Map User
  Timer? _refreshTimer;

  // Koordinat fallback awal
  LatLng _currentCenter = const LatLng(-7.9467, 112.6151); 
  
  // Melacak lokasi biru (Live GPS)
  LatLng? _myLocation;
  StreamSubscription<Position>? _positionStream;

  @override
  void initState() {
    super.initState();
    _fetchMachines();
    _checkPermissionsAndTrack();
    
    // Auto-refresh setiap 5 detik agar icon dan status list update real-time
    _refreshTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (mounted) {
        _fetchMachines(isBackground: true);
      }
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    _positionStream?.cancel(); 
    super.dispose();
  }

  Future<void> _fetchMachines({bool isBackground = false}) async {
    if (!isBackground) setState(() => _isLoading = true);
    
    try {
      final result = await _adminService.getMachines();
      if (mounted) {
        setState(() {
          if (result['success'] == true) {
            _machines = result['data'] is List ? result['data'] : (result['data']['data'] ?? []);
            _calculateDistances();
          }
          if (!isBackground) _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted && !isBackground) setState(() => _isLoading = false);
      debugPrint("Gagal mengambil data mesin: $e");
    }
  }

  Future<void> _checkPermissionsAndTrack() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Harap aktifkan GPS HP Anda!')));
      }
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return; 
      }
    }
    
    if (permission == LocationPermission.deniedForever) {
      return; 
    }

    _startTrackingGPS();
    
    Position position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
    if (mounted) {
      LatLng myLocation = LatLng(position.latitude, position.longitude);
      setState(() {
        _myLocation = myLocation;
        _currentCenter = myLocation;
      });
      _mapController.move(myLocation, 16.0);
      _calculateDistances();
    }
  }

  void _startTrackingGPS() {
    _positionStream ??= Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 3,
      ),
    ).listen((Position position) {
      if (mounted) {
        setState(() {
          _myLocation = LatLng(position.latitude, position.longitude);
          _calculateDistances(); 
        });
      }
    });
  }

  void _calculateDistances() {
    if (_myLocation == null || _machines.isEmpty) return;

    for (var i = 0; i < _machines.length; i++) {
      var m = _machines[i];
      if (m['latitude'] != null && m['longitude'] != null && 
          m['latitude'].toString().isNotEmpty && m['longitude'].toString().isNotEmpty) {
        
        double lat = double.tryParse(m['latitude'].toString()) ?? 0;
        double lng = double.tryParse(m['longitude'].toString()) ?? 0;
        
        if (lat != 0 && lng != 0) {
          double distanceInMeters = Geolocator.distanceBetween(
            _myLocation!.latitude, _myLocation!.longitude,
            lat, lng
          );
          // Modifikasi map lokal
          _machines[i] = Map<String, dynamic>.from(_machines[i]);
          _machines[i]['calculated_distance'] = distanceInMeters;
        } else {
          _machines[i] = Map<String, dynamic>.from(_machines[i]);
          _machines[i]['calculated_distance'] = -1.0; 
        }
      } else {
        _machines[i] = Map<String, dynamic>.from(_machines[i]);
        _machines[i]['calculated_distance'] = -1.0; 
      }
    }
    
    _machines.sort((a, b) {
      double distA = a['calculated_distance'] ?? -1.0;
      double distB = b['calculated_distance'] ?? -1.0;
      
      if (distA == -1.0) return 1;
      if (distB == -1.0) return -1;
      
      return distA.compareTo(distB);
    });
  }

  Future<void> _openGoogleMapsRoute(String lat, String lng) async {
    final String googleMapsUrl = 'https://www.google.com/maps/dir/?api=1&destination=$lat,$lng';
    final Uri url = Uri.parse(googleMapsUrl);
    
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Tidak dapat membuka Google Maps')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    List<Marker> machineMarkers = _machines.map((m) {
      double lat = double.tryParse(m['latitude']?.toString() ?? '0') ?? 0;
      double lng = double.tryParse(m['longitude']?.toString() ?? '0') ?? 0;
      
      if (lat == 0 && lng == 0) return null;
      
      bool isOnline = m['status'].toString().toUpperCase() == 'ONLINE';
      
      return Marker(
        point: LatLng(lat, lng),
        width: 40,
        height: 40,
        child: Icon(
          Icons.location_on, 
          color: isOnline ? Colors.green : Colors.red,
          size: 40,
        ),
      );
    }).whereType<Marker>().toList(); 

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: Column(
        children: [
          Container(
            height: MediaQuery.of(context).size.height * 0.45,
            width: double.infinity,
            decoration: const BoxDecoration(
              color: Color(0xFFE5E7EB),
              borderRadius: BorderRadius.only(bottomLeft: Radius.circular(24), bottomRight: Radius.circular(24)),
              boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 15, offset: Offset(0, 4))],
            ),
            child: ClipRRect(
              borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(24), bottomRight: Radius.circular(24)),
              child: Stack(
                children: [
                  FlutterMap(
                    mapController: _mapController,
                    options: MapOptions(
                      initialCenter: _currentCenter,
                      initialZoom: 16.0,
                    ),
                    children: [
                      TileLayer(
                        urlTemplate: 'https://mt1.google.com/vt/lyrs=m&x={x}&y={y}&z={z}',
                        userAgentPackageName: 'com.watercharger.app',
                      ),
                      
                      MarkerLayer(
                        markers: machineMarkers,
                      ),
                      
                      if (_myLocation != null)
                        MarkerLayer(
                          markers: [
                            Marker(
                              point: _myLocation!,
                              width: 50,
                              height: 50,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: const Color(0xFF2563EB).withOpacity(0.2),
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: Container(
                                    width: 18,
                                    height: 18,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF2563EB),
                                      shape: BoxShape.circle,
                                      border: Border.all(color: Colors.white, width: 3),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.2),
                                          blurRadius: 6,
                                          offset: const Offset(0, 2),
                                        )
                                      ]
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                  
                  Positioned(
                    bottom: 20,
                    right: 20,
                    child: FloatingActionButton(
                      heroTag: 'centerMapUser',
                      onPressed: () {
                        if (_myLocation != null) {
                          _mapController.move(_myLocation!, 16.0);
                        } else {
                           _checkPermissionsAndTrack();
                        }
                      },
                      backgroundColor: Colors.white,
                      mini: true,
                      child: const Icon(Icons.my_location, color: Color(0xFF2563EB)),
                    ),
                  )
                ],
              ),
            ),
          ),

          Expanded(
            child: Container(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.cell_tower, color: Color(0xFF10B981), size: 22),
                      SizedBox(width: 10),
                      Text('Daftar Mesin di Sekitar', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                    ],
                  ),
                  const SizedBox(height: 16),
                  
                  Expanded(
                    child: _isLoading 
                      ? const Center(child: CircularProgressIndicator())
                      : _machines.isEmpty 
                        ? const Center(child: Text('Tidak ada mesin ditemukan', style: TextStyle(color: Colors.grey)))
                        : ListView.builder(
                            padding: const EdgeInsets.only(bottom: 80, top: 5),
                            itemCount: _machines.length,
                            itemBuilder: (context, index) {
                              return _buildMachineCard(_machines[index]);
                            },
                          ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMachineCard(Map<String, dynamic> machine) {
    bool isOnline = machine['status'].toString().toUpperCase() == 'ONLINE';
    
    String distanceText = 'Lokasi tidak diketahui';
    if (machine['calculated_distance'] != null && machine['calculated_distance'] != -1.0) {
      double dist = machine['calculated_distance'];
      if (dist < 1000) {
        distanceText = '${dist.toStringAsFixed(0)} m dari sini';
      } else {
        distanceText = '${(dist / 1000).toStringAsFixed(1)} km dari sini';
      }
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF1F5F9)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(machine['name'] ?? 'Mesin', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF1E293B))),
                    const SizedBox(height: 6),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.location_on, size: 14, color: Color(0xFF64748B)),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            machine['location'] ?? 'Alamat belum diset', 
                            style: const TextStyle(fontSize: 13, color: Color(0xFF64748B)), 
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis
                          )
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.route, size: 12, color: Color(0xFF2563EB)),
                        const SizedBox(width: 4),
                        Text(distanceText, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Color(0xFF2563EB))),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: isOnline ? const Color(0xFFD1FAE5) : const Color(0xFFFEF2F2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  isOnline ? 'ONLINE' : 'OFFLINE',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: isOnline ? const Color(0xFF047857) : const Color(0xFFDC2626)),
                ),
              ),
            ],
          ),
          
          if (machine['latitude'] != null && machine['longitude'] != null && machine['latitude'].toString().isNotEmpty) ...[
            const SizedBox(height: 18),
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF2563EB), Color(0xFFA855F7)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [BoxShadow(color: const Color(0xFF2563EB).withOpacity(0.3), blurRadius: 12, offset: const Offset(0, 4))],
              ),
              child: ElevatedButton.icon(
                onPressed: () {
                  _openGoogleMapsRoute(machine['latitude'].toString(), machine['longitude'].toString());
                },
                icon: const Icon(Icons.navigation, size: 16, color: Colors.white),
                label: const Text('Rute ke Lokasi', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ]
        ],
      ),
    );
  }
}