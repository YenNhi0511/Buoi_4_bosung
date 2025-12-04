import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../services/database_service.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  final DatabaseService _dbService = DatabaseService();
  Map<String, dynamic>? _stats;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    final stats = await _dbService.getDetailedStats();
    setState(() {
      _stats = stats;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Thống kê')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Thống kê thư viện'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() => _isLoading = true);
              _loadStats();
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadStats,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildOverviewCards(),
              const SizedBox(height: 24),
              _buildBooksByCategoryChart(),
              const SizedBox(height: 24),
              _buildLoansStatusChart(),
              const SizedBox(height: 24),
              _buildUsersChart(),
              const SizedBox(height: 24),
              _buildLoansTrendChart(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOverviewCards() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Tổng quan',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.5,
          children: [
            _buildStatCard(
              'Tổng sách',
              '${_stats?['totalBooks'] ?? 0}',
              Icons.book,
              Colors.blue,
            ),
            _buildStatCard(
              'Bản sao còn lại',
              '${_stats?['totalAvailableCopies'] ?? 0}',
              Icons.inventory,
              Colors.green,
            ),
            _buildStatCard(
              'Đang mượn',
              '${_stats?['activeLoans'] ?? 0}',
              Icons.bookmark,
              Colors.orange,
            ),
            _buildStatCard(
              'Quá hạn',
              '${_stats?['overdueLoans'] ?? 0}',
              Icons.warning,
              Colors.red,
            ),
            _buildStatCard(
              'Tổng người dùng',
              '${_stats?['totalUsers'] ?? 0}',
              Icons.people,
              Colors.purple,
            ),
            _buildStatCard(
              'Thủ thư',
              '${_stats?['librarians'] ?? 0}',
              Icons.admin_panel_settings,
              Colors.teal,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 24),
              const Spacer(),
              Text(
                value,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(title, style: TextStyle(color: Colors.grey[700], fontSize: 14)),
        ],
      ),
    );
  }

  Widget _buildBooksByCategoryChart() {
    final booksByCategory =
        _stats?['booksByCategory'] as Map<String, int>? ?? {};
    if (booksByCategory.isEmpty) return const SizedBox.shrink();

    final List<PieChartSectionData> sections = [];
    final colors = [
      Colors.blue,
      Colors.green,
      Colors.orange,
      Colors.purple,
      Colors.red,
      Colors.teal,
      Colors.pink,
      Colors.amber,
    ];
    int colorIndex = 0;

    booksByCategory.forEach((category, count) {
      sections.add(
        PieChartSectionData(
          value: count.toDouble(),
          title: '$count',
          color: colors[colorIndex % colors.length],
          radius: 60,
          titleStyle: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
      );
      colorIndex++;
    });

    return _buildChartContainer(
      'Sách theo thể loại',
      Column(
        children: [
          SizedBox(
            height: 200,
            child: PieChart(
              PieChartData(
                sections: sections,
                sectionsSpace: 2,
                centerSpaceRadius: 40,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 16,
            runSpacing: 8,
            children: booksByCategory.entries.map((e) {
              final index = booksByCategory.keys.toList().indexOf(e.key);
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: colors[index % colors.length],
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${e.key} (${e.value})',
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildLoansStatusChart() {
    final activeLoans = _stats?['activeLoans'] ?? 0;
    final returnedLoans = _stats?['returnedLoans'] ?? 0;
    final overdueLoans = _stats?['overdueLoans'] ?? 0;
    final total = activeLoans + returnedLoans;
    if (total == 0) return const SizedBox.shrink();

    return _buildChartContainer(
      'Trạng thái phiếu mượn',
      Column(
        children: [
          SizedBox(
            height: 200,
            child: PieChart(
              PieChartData(
                sections: [
                  PieChartSectionData(
                    value: activeLoans.toDouble(),
                    title: '$activeLoans',
                    color: Colors.orange,
                    radius: 60,
                    titleStyle: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  PieChartSectionData(
                    value: returnedLoans.toDouble(),
                    title: '$returnedLoans',
                    color: Colors.green,
                    radius: 60,
                    titleStyle: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (overdueLoans > 0)
                    PieChartSectionData(
                      value: overdueLoans.toDouble(),
                      title: '$overdueLoans',
                      color: Colors.red,
                      radius: 60,
                      titleStyle: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                ],
                sectionsSpace: 2,
                centerSpaceRadius: 40,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildLegendItem('Đang mượn', Colors.orange),
              const SizedBox(width: 16),
              _buildLegendItem('Đã trả', Colors.green),
              if (overdueLoans > 0) ...[
                const SizedBox(width: 16),
                _buildLegendItem('Quá hạn', Colors.red),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildUsersChart() {
    final regularUsers = _stats?['regularUsers'] ?? 0;
    final librarians = _stats?['librarians'] ?? 0;
    if (regularUsers == 0 && librarians == 0) return const SizedBox.shrink();

    return _buildChartContainer(
      'Phân loại người dùng',
      SizedBox(
        height: 200,
        child: BarChart(
          BarChartData(
            alignment: BarChartAlignment.spaceAround,
            maxY:
                (regularUsers > librarians ? regularUsers : librarians)
                    .toDouble() *
                1.2,
            barGroups: [
              BarChartGroupData(
                x: 0,
                barRods: [
                  BarChartRodData(
                    toY: regularUsers.toDouble(),
                    color: Colors.blue,
                    width: 40,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(4),
                    ),
                  ),
                ],
              ),
              BarChartGroupData(
                x: 1,
                barRods: [
                  BarChartRodData(
                    toY: librarians.toDouble(),
                    color: Colors.orange,
                    width: 40,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(4),
                    ),
                  ),
                ],
              ),
            ],
            titlesData: FlTitlesData(
              show: true,
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (value, meta) {
                    switch (value.toInt()) {
                      case 0:
                        return const Text('Người dùng');
                      case 1:
                        return const Text('Thủ thư');
                      default:
                        return const Text('');
                    }
                  },
                ),
              ),
              leftTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
            ),
            borderData: FlBorderData(show: false),
            gridData: const FlGridData(show: false),
          ),
        ),
      ),
    );
  }

  Widget _buildLoansTrendChart() {
    final loansByMonth = _stats?['loansByMonth'] as Map<String, int>? ?? {};
    if (loansByMonth.isEmpty) return const SizedBox.shrink();

    final sortedKeys = loansByMonth.keys.toList()..sort();
    final recentMonths = sortedKeys.length > 6
        ? sortedKeys.sublist(sortedKeys.length - 6)
        : sortedKeys;

    List<FlSpot> spots = [];
    for (int i = 0; i < recentMonths.length; i++) {
      spots.add(
        FlSpot(i.toDouble(), (loansByMonth[recentMonths[i]] ?? 0).toDouble()),
      );
    }

    return _buildChartContainer(
      'Xu hướng mượn sách (6 tháng gần nhất)',
      SizedBox(
        height: 200,
        child: LineChart(
          LineChartData(
            lineBarsData: [
              LineChartBarData(
                spots: spots,
                isCurved: true,
                color: const Color(0xFF2563EB),
                barWidth: 3,
                dotData: const FlDotData(show: true),
                belowBarData: BarAreaData(
                  show: true,
                  color: const Color(0xFF2563EB).withOpacity(0.1),
                ),
              ),
            ],
            titlesData: FlTitlesData(
              show: true,
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (value, meta) {
                    final index = value.toInt();
                    if (index >= 0 && index < recentMonths.length) {
                      final monthKey = recentMonths[index];
                      final parts = monthKey.split('-');
                      return Text(
                        'T${parts[1]}',
                        style: const TextStyle(fontSize: 10),
                      );
                    }
                    return const Text('');
                  },
                ),
              ),
              leftTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
            ),
            borderData: FlBorderData(show: false),
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              horizontalInterval: 5,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildChartContainer(String title, Widget chart) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          chart,
        ],
      ),
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}
