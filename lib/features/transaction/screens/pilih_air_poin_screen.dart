import 'package:flutter/material.dart';
import '../../../../core/routes/app_routes.dart';

class PilihAirPoinScreen extends StatefulWidget {
  const PilihAirPoinScreen({super.key});

  @override
  State<PilihAirPoinScreen> createState() => _PilihAirPoinScreenState();
}

class _PilihAirPoinScreenState extends State<PilihAirPoinScreen> {
  int _selectedVolume = 0;
  int _totalPrice = 0;
  final int _pricePerMl = 5;
  String? _errorMessage;
  final TextEditingController _customController = TextEditingController();

  void _updateSummary(int volume) {
    setState(() {
      // FIX: Ubah batas maksimal jadi 1500 dan minimal jadi 100
      if (volume > 1500) {
        _errorMessage = "⚠️ Melewati batas maksimal 1500 ml!";
        _selectedVolume = 0;
        _totalPrice = 0;
      } else if (volume > 0 && volume < 100) {
        _errorMessage = "⚠️ Minimal pengisian 100 ml!";
        _selectedVolume = 0;
        _totalPrice = 0;
      } else if (volume >= 100) {
        _errorMessage = null;
        _selectedVolume = volume;
        _totalPrice = volume * _pricePerMl;
      } else {
        _errorMessage = null;
        _selectedVolume = 0;
        _totalPrice = 0;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB), 
      // AppBar dihilangkan agar tidak ada tombol kembali ganda di atas
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFF1F5F9)),
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4))],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Pilih Volume Air', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                  const SizedBox(height: 20),

                  // --- OPSI STANDAR ---
                  Row(
                    children: [
                      Expanded(
                        child: _buildOptionCard(
                          // FIX: Label diubah jadi Botol, Icon diganti menyesuaikan
                          volumeLabel: '600 ml', priceLabel: '3.000 poin', volumeValue: 600, iconSize: 40, iconData: Icons.local_drink,
                        ),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: _buildOptionCard(
                          // FIX: Label diubah jadi Botol, Icon diganti menyesuaikan dan lebih besar
                          volumeLabel: '1 Liter', priceLabel: '5.000 poin', volumeValue: 1000, iconSize: 55, iconData: Icons.local_drink,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // --- OPSI CUSTOM ---
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFF1F5F9)),
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 15, offset: const Offset(0, 4))],
                    ),
                    child: Column(
                      children: [
                        const Text('Volume Custom (ml)', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _customController,
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                          decoration: InputDecoration(
                            hintText: 'Contoh: 750',
                            hintStyle: const TextStyle(color: Color(0xFFCBD5E1), fontWeight: FontWeight.normal),
                            filled: true,
                            fillColor: const Color(0xFFF8FAFC),
                            contentPadding: const EdgeInsets.symmetric(vertical: 14),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFF2563EB), width: 2)),
                          ),
                          onChanged: (val) => _updateSummary(int.tryParse(val) ?? 0),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          // FIX: Update hint batas min max
                          _errorMessage ?? 'Minimal 100 ml, Maksimal 1500 ml',
                          style: TextStyle(fontSize: 12, color: _errorMessage != null ? const Color(0xFFEF4444) : const Color(0xFF64748B), fontWeight: _errorMessage != null ? FontWeight.bold : FontWeight.normal),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // --- SUMMARY CARD ---
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Volume', style: TextStyle(color: Color(0xFF64748B), fontSize: 14)),
                            Text(_selectedVolume > 0 ? '$_selectedVolume ml' : '-', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                          ],
                        ),
                        const Divider(color: Color(0xFFE2E8F0), height: 24, thickness: 1),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Total', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF1E293B))),
                            
                            // Teks Harga Pakai Efek Gradien kalau ada isinya!
                            _selectedVolume > 0 
                            ? ShaderMask(
                                shaderCallback: (bounds) => const LinearGradient(colors: [Color(0xFF2563EB), Color(0xFFA855F7)]).createShader(bounds),
                                child: Text('${_totalPrice.toString().replaceAll(RegExp(r'\B(?=(\d{3})+(?!\d))'), '.')} poin', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Colors.white)),
                              )
                            : const Text('0 poin', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Color(0xFFCBD5E1))),
                          ],
                        ),
                        const SizedBox(height: 24),
                        
                        // --- TOMBOL LANJUT (GRADIEN OCEAN PURPLE) ---
                        Container(
                          width: double.infinity,
                          height: 56,
                          decoration: BoxDecoration(
                            gradient: _selectedVolume >= 100 ? const LinearGradient(colors: [Color(0xFF2563EB), Color(0xFFA855F7)]) : null,
                            color: _selectedVolume < 100 ? const Color(0xFFCBD5E1) : null, // Disable jika kurang dari minimal
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: _selectedVolume >= 100 ? [BoxShadow(color: const Color(0xFF2563EB).withValues(alpha: 0.3), blurRadius: 15, offset: const Offset(0, 6))] : null,
                          ),
                          child: ElevatedButton(
                            // FIX: Disable tombol lanjut jika volume kurang dari batas minimal
                            onPressed: _selectedVolume >= 100 ? () {
                              Navigator.pushNamed(context, AppRoutes.pembayaran, arguments: {'volume': _selectedVolume, 'price': _totalPrice});
                            } : null,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            child: const Text('Lanjut ke Pembayaran  >', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                          ),
                        ),
                        
                        const SizedBox(height: 12),

                        // --- TOMBOL KEMBALI MERAH TEGAS ---
                        SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: ElevatedButton(
                            onPressed: () => Navigator.pop(context),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFEF4444),
                              elevation: 0,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              shadowColor: const Color(0xFFEF4444).withValues(alpha: 0.2),
                            ),
                            child: const Text('Kembali', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // FIX: Tambahkan parameter iconData agar icon bisa dikustomisasi menjadi botol
  Widget _buildOptionCard({required String volumeLabel, required String priceLabel, required int volumeValue, required double iconSize, required IconData iconData}) {
    bool isActive = _selectedVolume == volumeValue;
    return GestureDetector(
      onTap: () {
        _customController.clear();
        _updateSummary(isActive ? 0 : volumeValue);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 10),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFFEFF6FF) : Colors.white,
          border: Border.all(color: isActive ? const Color(0xFF2563EB) : const Color(0xFF93C5FD), width: 2),
          borderRadius: BorderRadius.circular(16),
          boxShadow: isActive ? [BoxShadow(color: const Color(0xFF2563EB).withValues(alpha: 0.2), blurRadius: 15, offset: const Offset(0, 5))] : [],
        ),
        child: Column(
          children: [
            // FIX: Gunakan iconData yang dipassing, bukan hardcode Icons.water_drop
            Icon(iconData, color: isActive ? const Color(0xFF2563EB) : const Color(0xFF60A5FA), size: iconSize),
            const SizedBox(height: 12),
            Text(volumeLabel, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)), textAlign: TextAlign.center),
            const SizedBox(height: 4),
            Text(priceLabel, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF2563EB))),
          ],
        ),
      ),
    );
  }
}