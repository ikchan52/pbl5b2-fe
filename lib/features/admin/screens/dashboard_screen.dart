import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart'; 
import 'package:intl/intl.dart';
import '../services/admin_service.dart'; 
import '../../../core/routes/app_routes.dart'; 
import 'main_layout.dart'; 

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final AdminService _adminService = AdminService();
  Map<String, dynamic>? _dashboardData;
  bool _isLoading = true;
  
  int _selectedMachineIndex = 0; 
  int _chartPageIndex = 0; 

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    final result = await _adminService.getDashboardData(); 
    if (mounted) {
      setState(() {
        if (result['success']) {
          _dashboardData = result['data'];
        }
        _isLoading = false; 
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const AdminMainLayout(body: Center(child: CircularProgressIndicator(color: Color(0xFF1a56db))));
    }

    final currencyFormat = NumberFormat.currency(locale: 'id', symbol: 'Rp', decimalDigits: 0);
    num monthlyIncome = num.tryParse(_dashboardData?['monthlyIncome']?.toString() ?? '0') ?? 0;
    int totalUsers = int.tryParse(_dashboardData?['totalUsers']?.toString() ?? '0') ?? 0;

    List<dynamic> machines = _dashboardData?['machines'] ?? [];
    if (machines.isEmpty) {
      machines = [{'name': 'Belum Ada', 'current_percentage': 0}];
    }
    if (_selectedMachineIndex >= machines.length) {
      _selectedMachineIndex = 0;
    }
    
    var selectedMachine = machines[_selectedMachineIndex];
    String machineName = selectedMachine['name'].toString();
    
    // Menyesuaikan persentase dengan sisa air (stock) dan kapasitas
    double stock = double.tryParse(selectedMachine['stock']?.toString() ?? selectedMachine['water_stock']?.toString() ?? '0') ?? 0;
    double capacity = double.tryParse(selectedMachine['capacity']?.toString() ?? selectedMachine['max_capacity']?.toString() ?? '0') ?? 0;
    
    String machinePercentage;
    if (capacity > 0) {
      machinePercentage = ((stock / capacity) * 100).clamp(0, 100).toStringAsFixed(0);
    } else {
      machinePercentage = selectedMachine['current_percentage']?.toString() ?? '0';
    }

    return AdminMainLayout(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(15),
        child: Column(
          children: [
            Row(
              children: [
                _buildTopCard('PENDAPATAN', currencyFormat.format(monthlyIncome), Icons.account_balance_wallet_outlined, const Color(0xFF1a56db)),
                const SizedBox(width: 12),
                _buildTopCard('MEMBER', '$totalUsers User', Icons.people_outline, const Color(0xFF0dcaf0)),
              ],
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: Container(
                    height: 160,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.grey.shade200)),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Row(children: [Icon(Icons.water_drop, color: Color(0xFF1a56db), size: 14), SizedBox(width: 4), Text('Air', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold))]),
                            if (machines.length > 1)
                              Row(
                                children: [
                                  InkWell(
                                    onTap: _selectedMachineIndex > 0 ? () => setState(() => _selectedMachineIndex--) : null,
                                    child: Container(
                                      padding: const EdgeInsets.all(2),
                                      decoration: BoxDecoration(color: _selectedMachineIndex > 0 ? const Color(0xFFeef2ff) : Colors.grey.shade100, borderRadius: BorderRadius.circular(4)),
                                      child: Icon(Icons.chevron_left, size: 14, color: _selectedMachineIndex > 0 ? const Color(0xFF1a56db) : Colors.grey.shade400),
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  SizedBox(
                                    width: 40,
                                    child: Text(machineName, textAlign: TextAlign.center, style: const TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: Color(0xFF1a56db)), overflow: TextOverflow.ellipsis),
                                  ),
                                  const SizedBox(width: 4),
                                  InkWell(
                                    onTap: _selectedMachineIndex < machines.length - 1 ? () => setState(() => _selectedMachineIndex++) : null,
                                    child: Container(
                                      padding: const EdgeInsets.all(2),
                                      decoration: BoxDecoration(color: _selectedMachineIndex < machines.length - 1 ? const Color(0xFFeef2ff) : Colors.grey.shade100, borderRadius: BorderRadius.circular(4)),
                                      child: Icon(Icons.chevron_right, size: 14, color: _selectedMachineIndex < machines.length - 1 ? const Color(0xFF1a56db) : Colors.grey.shade400),
                                    ),
                                  ),
                                ],
                              )
                            else
                              Expanded(child: Text(machineName, textAlign: TextAlign.right, style: const TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: Color(0xFF1a56db)), overflow: TextOverflow.ellipsis)),
                          ],
                        ),
                        const Spacer(),
                        Text('$machinePercentage%', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFF1a56db))),
                        const SizedBox(height: 10),
                        SizedBox(
                          height: 10,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: LinearProgressIndicator(
                              value: (double.tryParse(machinePercentage) ?? 0) / 100,
                              backgroundColor: Colors.grey.shade200,
                              color: const Color(0xFF1a56db),
                            ),
                          ),
                        ),
                        const Spacer(),
                        const Text('Status Optimal', style: TextStyle(fontSize: 10, color: Colors.grey)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    height: 160,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.grey.shade200)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Row(children: [Icon(Icons.show_chart, color: Colors.grey, size: 14), SizedBox(width: 4), Text('Penjualan', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold))]),
                            Row(
                              children: [
                                InkWell(
                                  onTap: _chartPageIndex > 0 ? () => setState(() => _chartPageIndex--) : null,
                                  child: Container(
                                    padding: const EdgeInsets.all(2),
                                    decoration: BoxDecoration(color: _chartPageIndex > 0 ? const Color(0xFFeef2ff) : Colors.grey.shade100, borderRadius: BorderRadius.circular(4)),
                                    child: Icon(Icons.chevron_left, size: 14, color: _chartPageIndex > 0 ? const Color(0xFF1a56db) : Colors.grey.shade400),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Text(_chartPageIndex == 0 ? 'Jan-Jun' : 'Jul-Des', style: const TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: Color(0xFF1a56db))),
                                const SizedBox(width: 4),
                                InkWell(
                                  onTap: _chartPageIndex < 1 ? () => setState(() => _chartPageIndex++) : null,
                                  child: Container(
                                    padding: const EdgeInsets.all(2),
                                    decoration: BoxDecoration(color: _chartPageIndex < 1 ? const Color(0xFFeef2ff) : Colors.grey.shade100, borderRadius: BorderRadius.circular(4)),
                                    child: Icon(Icons.chevron_right, size: 14, color: _chartPageIndex < 1 ? const Color(0xFF1a56db) : Colors.grey.shade400),
                                  ),
                                ),
                              ],
                            )
                          ],
                        ),
                        const SizedBox(height: 10),
                        Expanded(child: _buildMiniChart()),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 15),

            LayoutBuilder(
              builder: (context, constraints) {
                double width = (constraints.maxWidth - 24) / 3; 
                return Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  alignment: WrapAlignment.center, 
                  children: [
                    _buildGridMenu('Users', Icons.person_outline, width, () async {
                      await Navigator.pushNamed(context, '/admin/users');
                      _fetchData();
                    }),
                    _buildGridMenu('Machine', Icons.memory, width, () async {
                      await Navigator.pushNamed(context, AppRoutes.adminMachines);
                      _fetchData();
                    }),
                    _buildGridMenu('Stock', Icons.water_drop_outlined, width, () async {
                      await Navigator.pushNamed(context, AppRoutes.adminInventory);
                      _fetchData();
                    }),
                    _buildGridMenu('Voucher', Icons.confirmation_num_outlined, width, () async {
                      await Navigator.pushNamed(context, AppRoutes.adminVoucher);
                      _fetchData();
                    }),
                    _buildGridMenu('Orders', Icons.receipt_long_outlined, width, () async {
                      await Navigator.pushNamed(context, AppRoutes.adminTransactions);
                      _fetchData();
                    }),
                  ],
                );
              }
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopCard(String title, String value, IconData icon, Color borderColor) {
    return Expanded(
      child: Container(
        height: 75,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.grey.shade100),
          boxShadow: [
            BoxShadow(color: borderColor, offset: const Offset(-4, 0)),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.transparent, 
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade200)
              ),
              child: Icon(icon, color: const Color(0xFF1a56db), size: 22),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(title, style: const TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: Colors.grey)),
                  const SizedBox(height: 2),
                  Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87), overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGridMenu(String label, IconData icon, double width, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width,
        height: 100,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFeef2ff), 
                borderRadius: BorderRadius.circular(12)
              ),
              child: Icon(icon, color: const Color(0xFF1a56db), size: 28), 
            ),
            const SizedBox(height: 10),
            Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black87)),
          ],
        ),
      ),
    );
  }

  Widget _buildMiniChart() {
    List<dynamic> allChartData = _dashboardData?['chartData'] ?? [];
    List<dynamic> displayData = [];
    List<FlSpot> spots = [];
    double dynamicMaxY = 10000;

    if (allChartData.isNotEmpty && allChartData.length >= 12) {
      int startIndex = _chartPageIndex * 6;
      displayData = allChartData.sublist(startIndex, startIndex + 6);

      double highestValue = 0;
      for (int i = 0; i < displayData.length; i++) {
        double total = double.tryParse(displayData[i]['total'].toString()) ?? 0;
        if (total > highestValue) highestValue = total;
        spots.add(FlSpot(i.toDouble(), total));
      }
      if (highestValue > 0) {
        dynamicMaxY = (highestValue * 1.2).ceilToDouble();
      } else {
        dynamicMaxY = 10000; 
      }
    } else {
      for (int i = 0; i < 6; i++) {
        spots.add(FlSpot(i.toDouble(), 0));
        displayData.add({'label': '-'});
      }
    }

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true, 
          drawVerticalLine: false, 
          getDrawingHorizontalLine: (value) => FlLine(color: Colors.grey.shade200, strokeWidth: 1)
        ),
        titlesData: FlTitlesData(
          show: true,
          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 22,
              interval: 1,
              getTitlesWidget: (value, meta) {
                int index = value.toInt();
                if (index >= 0 && index < displayData.length) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 6.0),
                    child: Text(
                      displayData[index]['label'].toString(), 
                      style: const TextStyle(fontSize: 8, fontWeight: FontWeight.w600, color: Colors.black54)
                    ),
                  );
                }
                return const Text('');
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              getTitlesWidget: (value, meta) {
                if (value == 0) return const Text(''); 
                String label = value >= 1000 ? '${(value / 1000).toInt()}K' : value.toInt().toString();
                return Text(label, style: const TextStyle(fontSize: 7, color: Colors.grey));
              },
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        minY: 0,
        maxY: dynamicMaxY,
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true, 
            color: const Color(0xFF2a2185),
            barWidth: 2,
            dotData: FlDotData(
              show: true,
              getDotPainter: (spot, percent, barData, index) => FlDotCirclePainter(
                radius: 3, 
                color: Colors.white, 
                strokeWidth: 2, 
                strokeColor: const Color(0xFF2a2185)
              ),
            ),
            belowBarData: BarAreaData(show: true, color: const Color(0xFF2a2185).withOpacity(0.1)),
          ),
        ],
      ),
    );
  }
}