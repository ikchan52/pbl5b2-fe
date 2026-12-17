import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart'; 
import '../services/admin_service.dart'; 
import 'main_layout.dart'; 

class MachineScreen extends StatefulWidget {
  const MachineScreen({super.key});

  @override
  State<MachineScreen> createState() => _MachineScreenState();
}

class _MachineScreenState extends State<MachineScreen> {
  final AdminService _adminService = AdminService();
  List<dynamic> _machines = [];
  bool _isLoading = true;

  bool _isFormMode = false;
  String? _editId;

  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _locationCtrl = TextEditingController();
  final TextEditingController _latCtrl = TextEditingController();
  final TextEditingController _lngCtrl = TextEditingController();
  String _statusValue = 'OFFLINE';
  
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    _fetchData(showLoading: true);
    
    _refreshTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (!_isFormMode && mounted) {
        _fetchData(showLoading: false);
      }
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  Future<void> _fetchData({bool showLoading = true}) async {
    if (showLoading) {
      setState(() => _isLoading = true);
    }
    
    final result = await _adminService.getMachines();
    
    if (mounted) {
      setState(() {
        if (result['success']) {
          _machines = result['data'] is List ? result['data'] : (result['data']['data'] ?? []);
        } else if (showLoading) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result['message']), backgroundColor: Colors.red));
        }
        _isLoading = false;
      });
    }
  }

  void _openEditForm(Map<String, dynamic> data) {
    setState(() {
      _isFormMode = true;
      _editId = data['id'].toString();
      _nameCtrl.text = data['name']?.toString() ?? '';
      _locationCtrl.text = data['location']?.toString() ?? '';
      _latCtrl.text = data['latitude']?.toString() ?? '';
      _lngCtrl.text = data['longitude']?.toString() ?? '';
      
      String currentStatus = data['status']?.toString().trim().toUpperCase() ?? 'OFFLINE';
      // PERBAIKAN DI SINI: Hanya menerima 'ONLINE' atau 'OFFLINE' agar sesuai dengan DropdownMenuItem
      _statusValue = (currentStatus == 'ONLINE') ? 'ONLINE' : 'OFFLINE';
    });
  }

  void _closeForm() {
    setState(() {
      _isFormMode = false;
      _editId = null;
      _nameCtrl.clear();
      _locationCtrl.clear();
      _latCtrl.clear();
      _lngCtrl.clear();
      _statusValue = 'OFFLINE';
    });
  }

  Future<void> _saveData() async {
    if (_nameCtrl.text.isEmpty || _locationCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Nama Mesin dan Lokasi wajib diisi!')));
      return;
    }

    setState(() => _isLoading = true);
    Map<String, dynamic> body = {
      'name': _nameCtrl.text,
      'location': _locationCtrl.text,
      'latitude': _latCtrl.text,
      'longitude': _lngCtrl.text,
      'status': _statusValue, 
      'maintenance': _statusValue == 'OFFLINE', 
    };

    final result = await _adminService.updateMachine(_editId!, body);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(result['message'] ?? 'Mesin berhasil diupdate'), 
        backgroundColor: result['success'] ? Colors.green : Colors.red
      ));
      if (result['success']) {
        _closeForm();
        _fetchData(showLoading: true);
      } else {
        setState(() => _isLoading = false);
      }
    }
  }

  String _getDatePart(String? serverTimeStr) {
    if (serverTimeStr == null || serverTimeStr == '-') return '-';
    final parts = serverTimeStr.split(',');
    return parts.isNotEmpty ? parts[0].trim() : serverTimeStr;
  }

  String _getTimePart(String? serverTimeStr) {
    if (serverTimeStr == null || serverTimeStr == '-') return '';
    final parts = serverTimeStr.split(',');
    return parts.length > 1 ? parts[1].trim() : '';
  }

  @override
  Widget build(BuildContext context) {
    return AdminMainLayout(
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator(color: Color(0xFF1a56db)))
        : (_isFormMode ? _buildFormMode() : _buildListMode()),
    );
  }

  Widget _buildListMode() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(15),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white, 
          borderRadius: BorderRadius.circular(8), 
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 2))]
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              runSpacing: 12,
              children: [
                const Text('Machine List', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: Color(0xFF1a1a1a))),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 120,
                      height: 35,
                      decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(4)),
                      child: const TextField(
                        decoration: InputDecoration(
                          hintText: 'Cari...',
                          hintStyle: TextStyle(fontSize: 13, color: Colors.grey),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () {},
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0dcaf0),
                        minimumSize: const Size(0, 35), 
                        padding: const EdgeInsets.symmetric(horizontal: 15), 
                        elevation: 0, 
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4))
                      ),
                      child: const Text('Search', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 25),
            
            Container(
              width: double.infinity,
              decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(6)),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  headingRowColor: WidgetStateProperty.all(Colors.white),
                  headingTextStyle: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87, fontSize: 13),
                  dataTextStyle: const TextStyle(fontSize: 13, color: Colors.black87),
                  columnSpacing: 25, 
                  border: TableBorder(
                    horizontalInside: BorderSide(color: Colors.grey.shade300),
                    verticalInside: BorderSide(color: Colors.grey.shade300),
                  ),
                  columns: const [
                    DataColumn(label: Expanded(child: Text('No', textAlign: TextAlign.center))),
                    DataColumn(label: Expanded(child: Text('Nama\nMesin', textAlign: TextAlign.center))),
                    DataColumn(label: Expanded(child: Text('Lokasi', textAlign: TextAlign.center))),
                    DataColumn(label: Expanded(child: Text('Status', textAlign: TextAlign.center))),
                    DataColumn(label: Expanded(child: Text('API Key\n(MAC)', textAlign: TextAlign.center))),
                    DataColumn(label: Expanded(child: Text('Last\nHeartbeat', textAlign: TextAlign.center))),
                    DataColumn(label: Expanded(child: Text('Last\nRefill', textAlign: TextAlign.center))),
                    DataColumn(label: Expanded(child: Text('Aksi', textAlign: TextAlign.center))),
                  ],
                  rows: _machines.isEmpty ? [
                    const DataRow(cells: [
                      DataCell(Center(child: Text('-', style: TextStyle(color: Colors.grey)))), 
                      DataCell(Center(child: Text('-', style: TextStyle(color: Colors.grey)))), 
                      DataCell(Center(child: Text('Belum ada data mesin', style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic)))), 
                      DataCell(Center(child: Text('-', style: TextStyle(color: Colors.grey)))), 
                      DataCell(Center(child: Text('-', style: TextStyle(color: Colors.grey)))), 
                      DataCell(Center(child: Text('-', style: TextStyle(color: Colors.grey)))), 
                      DataCell(Center(child: Text('-', style: TextStyle(color: Colors.grey)))), 
                      DataCell(Center(child: Text('-', style: TextStyle(color: Colors.grey))))
                    ])
                  ] : _machines.asMap().entries.map((entry) {
                    int index = entry.key + 1;
                    var m = entry.value;
                    
                    String status = m['status']?.toString().trim().toUpperCase() ?? 'OFFLINE';
                    Color statusColor = status == 'ONLINE' ? Colors.green : const Color(0xFFdc3545);

                    String heartbeatRaw = m['last_heartbeat']?.toString() ?? '-';
                    String refillRaw = m['last_refill']?.toString() ?? '-';

                    return DataRow(cells: [
                      DataCell(Center(child: Text(index.toString(), style: const TextStyle(color: Colors.grey)))),
                      DataCell(Center(child: Text(m['name']?.toString() ?? '-', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1a1a1a))))),
                      DataCell(Center(child: Text(m['location']?.toString() ?? '-', textAlign: TextAlign.center, style: const TextStyle(color: Color(0xFF444444))))),
                      DataCell(Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(color: statusColor, borderRadius: BorderRadius.circular(6)),
                          child: Text(status, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                        )
                      )),
                      DataCell(Center(child: Text(m['api_key']?.toString() ?? '-', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1a56db))))),
                      
                      DataCell(Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(_getDatePart(heartbeatRaw), textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.w600)),
                            const SizedBox(height: 2),
                            Text(_getTimePart(heartbeatRaw), textAlign: TextAlign.center, style: const TextStyle(fontSize: 10, color: Colors.grey)),
                          ],
                        )
                      )),
                      
                      DataCell(Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(_getDatePart(refillRaw), textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.w600)),
                            const SizedBox(height: 2),
                            Text(_getTimePart(refillRaw), textAlign: TextAlign.center, style: const TextStyle(fontSize: 10, color: Colors.grey)),
                          ],
                        )
                      )),
                      DataCell(Center(
                        child: IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue, size: 18), 
                          onPressed: () => _openEditForm(m), 
                          constraints: const BoxConstraints(), 
                          padding: EdgeInsets.zero
                        ),
                      )),
                    ]);
                  }).toList(),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildFormMode() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(15),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white, 
          borderRadius: BorderRadius.circular(8),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 2))]
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Edit Mesin', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1a1a1a))),
                OutlinedButton.icon(
                  onPressed: _closeForm,
                  icon: const Icon(Icons.arrow_back, size: 16, color: Color(0xFF444444)),
                  label: const Text('Kembali', style: TextStyle(color: Color(0xFF444444))),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: Colors.grey.shade300),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4))
                  ),
                ),
              ],
            ),
            const SizedBox(height: 25),
            
            const Text('Nama Mesin', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF444444))),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(color: Colors.grey.shade50, border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(6)),
              child: TextField(
                controller: _nameCtrl,
                style: const TextStyle(fontSize: 14),
                decoration: const InputDecoration(border: InputBorder.none, contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12), isDense: true),
              ),
            ),
            const SizedBox(height: 15),

            const Text('Nama Lokasi (Alamat Lengkap)', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF444444))),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(color: Colors.grey.shade50, border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(6)),
              child: TextField(
                controller: _locationCtrl,
                style: const TextStyle(fontSize: 14),
                decoration: const InputDecoration(
                  border: InputBorder.none, 
                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 14), 
                  isDense: true,
                  hintText: 'Contoh: Gedung PNB 01',
                  hintStyle: TextStyle(fontSize: 13, color: Colors.grey),
                ),
              ),
            ),
            const SizedBox(height: 15),

            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Titik Koordinat Map', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF444444))),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(Icons.map, color: Color(0xFF10B981), size: 30),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _latCtrl.text.isEmpty ? 'Belum Diatur' : '${_latCtrl.text}, ${_lngCtrl.text}', 
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF1E293B))
                            ),
                            const Text('Gunakan peta visual untuk titik yang akurat', style: TextStyle(color: Colors.grey, fontSize: 12)),
                          ],
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: () async {
                           final result = await Navigator.push(context, MaterialPageRoute(builder: (_) => InteractiveMapPicker(
                             initialLat: double.tryParse(_latCtrl.text) ?? -8.7963,
                             initialLng: double.tryParse(_lngCtrl.text) ?? 115.1765,
                           )));
                           
                           if (result != null && result is Map<String, double>) {
                             setState(() {
                               _latCtrl.text = result['lat']!.toStringAsFixed(6);
                               _lngCtrl.text = result['lng']!.toStringAsFixed(6);
                             });
                           }
                        },
                        icon: const Icon(Icons.pin_drop, size: 16, color: Colors.white),
                        label: const Text('Buka Peta', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1a56db),
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6))
                        ),
                      )
                    ],
                  )
                ]
              )
            ),
            const SizedBox(height: 15),

            const Text('Status Paksa (Override)', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF444444))),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(color: Colors.grey.shade50, border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(6)),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _statusValue,
                  isExpanded: true,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  icon: const Icon(Icons.keyboard_arrow_down, color: Colors.grey),
                  items: const [
                    DropdownMenuItem(value: 'ONLINE', child: Text('ONLINE', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.green))),
                    DropdownMenuItem(value: 'OFFLINE', child: Text('OFFLINE (Maintenance/Mati)', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.red))),
                  ],
                  onChanged: (String? newValue) {
                    if (newValue != null) {
                      setState(() {
                        _statusValue = newValue;
                      });
                    }
                  },
                ),
              ),
            ),
            const SizedBox(height: 30),

            Align(
              alignment: Alignment.centerLeft, 
              child: ElevatedButton(
                onPressed: _saveData,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1a56db), 
                  padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 30),
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6))
                ),
                child: const Text('Simpan Perubahan', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class InteractiveMapPicker extends StatefulWidget {
  final double initialLat;
  final double initialLng;

  const InteractiveMapPicker({super.key, required this.initialLat, required this.initialLng});

  @override
  State<InteractiveMapPicker> createState() => _InteractiveMapPickerState();
}

class _InteractiveMapPickerState extends State<InteractiveMapPicker> {
  late LatLng _currentCenter;
  final MapController _mapController = MapController();
  bool _isLocating = false;
  
  LatLng? _myLocation;
  StreamSubscription<Position>? _positionStream;
  
  @override
  void initState() {
    super.initState();
    _currentCenter = LatLng(widget.initialLat, widget.initialLng);
    _checkInitialPermissions();
  }

  @override
  void dispose() {
    _positionStream?.cancel(); 
    super.dispose();
  }

  Future<void> _checkInitialPermissions() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;
    
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.whileInUse || permission == LocationPermission.always) {
      _startTrackingGPS();
    }
  }

  void _startTrackingGPS() {
    _positionStream ??= Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 2, 
      ),
    ).listen((Position position) {
      if (mounted) {
        setState(() {
          _myLocation = LatLng(position.latitude, position.longitude);
        });
      }
    });
  }

  Future<void> _moveToCurrentLocation() async {
    setState(() => _isLocating = true);
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('GPS belum diaktifkan di HP Anda.')));
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Izin lokasi ditolak.')));
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Izin lokasi ditolak permanen. Cek pengaturan aplikasi HP.')));
        return;
      }

      _startTrackingGPS();

      Position position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
      LatLng myLocation = LatLng(position.latitude, position.longitude);

      setState(() {
        _myLocation = myLocation;
      });

      _mapController.move(myLocation, 17.0);
      
    } catch (e) {
      String errorMsg = e.toString();
      if (errorMsg.toLowerCase().contains('permission')) {
        errorMsg = 'WAJIB tambahkan izin lokasi di AndroidManifest.xml';
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal mengambil lokasi: $errorMsg', style: const TextStyle(fontWeight: FontWeight.bold)),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 10),
          )
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLocating = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tentukan Titik Koordinat', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        centerTitle: true,
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _currentCenter,
              initialZoom: 16.0,
              onPositionChanged: (dynamic position, bool hasGesture) {
                if (position.center != null) {
                  setState(() {
                    _currentCenter = position.center;
                  });
                }
              },
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://mt1.google.com/vt/lyrs=m&x={x}&y={y}&z={z}',
                userAgentPackageName: 'com.watercharger.app',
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
                            width: 20,
                            height: 20,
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
          
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E293B),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 10, offset: const Offset(0, 4))]
                  ),
                  child: Text(
                    '${_currentCenter.latitude.toStringAsFixed(6)}, ${_currentCenter.longitude.toStringAsFixed(6)}', 
                    style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w800, letterSpacing: 0.5)
                  ),
                ),
                const SizedBox(height: 8),
                const Icon(Icons.location_on, size: 52, color: Color(0xFFDC2626)),
                const SizedBox(height: 52), 
              ],
            ),
          ),

          Positioned(
            top: 20,
            right: 20,
            child: FloatingActionButton(
              heroTag: 'btnLocation',
              onPressed: _isLocating ? null : _moveToCurrentLocation,
              backgroundColor: Colors.white,
              child: _isLocating 
                  ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.my_location, color: Color(0xFF2563EB)),
            ),
          ),
          
          Positioned(
            bottom: 30,
            left: 20,
            right: 20,
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 25, offset: const Offset(0, 10))],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.touch_app, color: Color(0xFF64748B), size: 28),
                  const SizedBox(height: 10),
                  const Text('Geser layar untuk memindahkan peta dan menentukan lokasi presisi mesin.', textAlign: TextAlign.center, style: TextStyle(color: Color(0xFF64748B), fontSize: 13, height: 1.5)),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context, {'lat': _currentCenter.latitude, 'lng': _currentCenter.longitude});
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF10B981),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Simpan Lokasi Ini', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold)),
                    ),
                  )
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}