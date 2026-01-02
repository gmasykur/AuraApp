
// ==========================================
// FILE: lib/screens/sections/analytics_section.dart
// ==========================================
import 'package:flutter/material.dart';
import '../../constants/colors.dart';
import '../../constants/text_styles.dart';
import '../../database/database_helper.dart';
import '../../models/transaction.dart' as txn;

class AnalyticsSection extends StatefulWidget {
  final VoidCallback? onDataChanged;

  const AnalyticsSection({Key? key, this.onDataChanged}) : super(key: key);

  @override
  State<AnalyticsSection> createState() => AnalyticsSectionState();
}

class AnalyticsSectionState extends State<AnalyticsSection> {
  List<txn.Transaction> _transactions = [];
  bool _isLoading = true;
  Map<String, double> _weeklySpending = {};
  Map<String, double> _categorySpending = {};
  double _totalSpending = 0.0;
  double _totalIncome = 0.0;
  double _budgetHealth = 0.0;

  @override
  void initState() {
    super.initState();
    _loadAnalyticsData();
  }

  void refreshData() {
    _loadAnalyticsData();
  }

  Future<void> _loadAnalyticsData() async {
    final transactions = await DatabaseHelper().getTransactions();

    setState(() {
      _transactions = transactions;
      _calculateAnalytics();
      _isLoading = false;
    });
  }

  void _calculateAnalytics() {
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));

    // Initialize weekly spending for current week
    _weeklySpending = {};
    for (int i = 0; i < 7; i++) {
      final day = weekStart.add(Duration(days: i));
      final dayName = _getDayName(day.weekday);
      _weeklySpending[dayName] = 0.0;
    }

    // Calculate category spending and totals
    _categorySpending = {};
    _totalSpending = 0.0;
    _totalIncome = 0.0;

    // For V1, we'll use a simplified approach - distribute transactions across the week
    // In a real app, you'd have proper date fields in the transaction model
    final transactionsPerDay = (_transactions.length / 7).ceil();
    int transactionIndex = 0;

    for (final transaction in _transactions) {
      final amount = transaction.value.abs();

      // Distribute transactions across the week for demo purposes
      final dayIndex = transactionIndex % 7;
      final dayName = _weeklySpending.keys.elementAt(dayIndex);

      if (transaction.value < 0) {
        // Expense
        _weeklySpending[dayName] = (_weeklySpending[dayName] ?? 0) + amount;
        _totalSpending += amount;
      } else {
        // Income
        _totalIncome += amount;
      }

      // Category spending (all transactions)
      final category = transaction.category;
      _categorySpending[category] = (_categorySpending[category] ?? 0) + amount;

      transactionIndex++;
    }

    // Calculate budget health (spending vs reasonable budget)
    // For V1, assume budget is 70% of income or a minimum reasonable amount
    final reasonableBudget = _totalIncome > 0 ? _totalIncome * 0.7 : 5000000; // 5M default
    _budgetHealth = _totalSpending / reasonableBudget;
    if (_budgetHealth > 1.0) _budgetHealth = 1.0;
  }

  String _getDayName(int weekday) {
    const days = ['Min', 'Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab'];
    return days[weekday - 1];
  }

  String _getCurrentMonth() {
    const months = [
      'JAN', 'FEB', 'MAR', 'APR', 'MEI', 'JUN',
      'JUL', 'AGS', 'SEP', 'OKT', 'NOV', 'DES'
    ];
    return months[DateTime.now().month - 1];
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(),
        const SizedBox(height: 24),
        _buildChart(),
        const SizedBox(height: 24),
        _buildBudgetHealth(),
        const SizedBox(height: 24),
        _buildCategoryGrid(),
        const SizedBox(height: 40), // Extra space for stability
      ],
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text('Smart Analysis', style: AppTextStyles.heading2),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.accentBlue.withOpacity(0.1),
            border: Border.all(color: AppColors.accentBlue.withOpacity(0.2)),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            _getCurrentMonth(),
            style: const TextStyle(
              color: AppColors.accentBlue,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildChart() {
    // Find max value for scaling
    final maxValue = _weeklySpending.values.isNotEmpty
        ? _weeklySpending.values.reduce((a, b) => a > b ? a : b)
        : 1.0;

    // Calculate trend (compare this week to last week - simplified for V1)
    final thisWeekTotal = _weeklySpending.values.fold(0.0, (sum, value) => sum + value);
    final trendPercent = thisWeekTotal > 0 ? 2.0 : 0.0; // Placeholder trend for V1

    return Container(
      height: 256,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.glass(),
        borderRadius: BorderRadius.circular(40),
        border: Border.all(color: AppColors.border()),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('WEEKLY TRENDS', style: AppTextStyles.captionBold),
          const SizedBox(height: 4),
          Row(
            children: [
              Text(
                'Rp ${_formatCurrency(thisWeekTotal)}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                trendPercent >= 0 ? '↑ ${trendPercent.toStringAsFixed(0)}%' : '↓ ${trendPercent.abs().toStringAsFixed(0)}%',
                style: TextStyle(
                  color: trendPercent >= 0 ? AppColors.accentRed : AppColors.accentGreen,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: _weeklySpending.entries.map((entry) {
                final height = maxValue > 0 ? (entry.value / maxValue) * 100 : 0.0;
                return _buildBar(height, entry.key);
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBar(double height, String label) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Container(
              width: double.infinity,
              height: height * 1.2,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    AppColors.accentBlue.withOpacity(0.1),
                    AppColors.accentBlue.withOpacity(0.4),
                  ],
                ),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 9,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatCurrency(double amount) {
    if (amount >= 1000000) {
      return '${(amount / 1000000).toStringAsFixed(1)}M';
    } else if (amount >= 1000) {
      return '${(amount / 1000).toStringAsFixed(0)}K';
    } else {
      return amount.toStringAsFixed(0);
    }
  }

  Widget _buildBudgetHealth() {
    final budgetUsedPercent = (_budgetHealth * 100).toInt();
    final reasonableBudget = _totalIncome > 0 ? _totalIncome * 0.7 : 5000000;
    final budgetUsed = _totalSpending;
    final budgetRemaining = reasonableBudget - budgetUsed;

    String insightMessage;
    Color progressColor;

    if (_budgetHealth <= 0.5) {
      insightMessage = 'Anggaran Anda dalam kondisi baik. Terus kontrol pengeluaran!';
      progressColor = AppColors.accentGreen;
    } else if (_budgetHealth <= 0.8) {
      insightMessage = 'Pengeluaran Anda sudah $budgetUsedPercent% dari batas anggaran bulan ini.';
      progressColor = AppColors.accentYellow;
    } else {
      insightMessage = 'PERHATIAN: Anda sudah melebihi batas anggaran bulan ini!';
      progressColor = AppColors.accentRed;
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.glass(),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border()),
        boxShadow: [
          BoxShadow(
            color: progressColor.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(-4, 0),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: progressColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _budgetHealth <= 0.8 ? Icons.pie_chart : Icons.warning,
                  color: progressColor,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Kesehatan Anggaran',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Berdasarkan data bulan ini',
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: _budgetHealth.clamp(0.0, 1.0),
              minHeight: 8,
              backgroundColor: AppColors.glass(opacity: 0.05),
              valueColor: AlwaysStoppedAnimation<Color>(progressColor),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '"$insightMessage"',
            style: AppTextStyles.caption.copyWith(fontStyle: FontStyle.italic),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Digunakan: Rp ${_formatCurrency(budgetUsed)}',
                style: AppTextStyles.caption,
              ),
              Text(
                'Sisa: Rp ${_formatCurrency(budgetRemaining > 0 ? budgetRemaining : 0)}',
                style: AppTextStyles.caption,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryGrid() {
    if (_categorySpending.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.glass(),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.border()),
        ),
        child: const Center(
          child: Text(
            'Belum ada data transaksi untuk dianalisis',
            style: TextStyle(color: Colors.grey),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    final totalAmount = _categorySpending.values.fold(0.0, (sum, value) => sum + value);
    final sortedCategories = _categorySpending.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    // Take top 4 categories
    final topCategories = sortedCategories.take(4).toList();

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      childAspectRatio: 1.2,
      children: topCategories.map((entry) {
        final percentage = totalAmount > 0 ? (entry.value / totalAmount * 100).toStringAsFixed(0) : '0';
        final categoryInfo = _getCategoryInfo(entry.key);
        return _buildCategoryCard(
          categoryInfo['name'],
          '$percentage%',
          categoryInfo['icon'],
          categoryInfo['color'],
          entry.value,
        );
      }).toList(),
    );
  }

  Map<String, dynamic> _getCategoryInfo(String category) {
    const categoryMap = {
      'Food': {'name': 'Makanan', 'icon': Icons.restaurant, 'color': Color(0xFFCA8A04)},
      'Shop': {'name': 'Belanja', 'icon': Icons.shopping_bag, 'color': Color(0xFFF97316)},
      'Trip': {'name': 'Transport', 'icon': Icons.directions_car, 'color': Color(0xFF3B82F6)},
      'Home': {'name': 'Rumah', 'icon': Icons.home, 'color': Color(0xFF10B981)},
      'Health': {'name': 'Kesehatan', 'icon': Icons.local_hospital, 'color': Color(0xFFEF4444)},
      'Education': {'name': 'Pendidikan', 'icon': Icons.school, 'color': Color(0xFF8B5CF6)},
      'Sports': {'name': 'Olahraga', 'icon': Icons.sports_soccer, 'color': Color(0xFFF59E0B)},
      'Entertainment': {'name': 'Hiburan', 'icon': Icons.movie, 'color': Color(0xFFEC4899)},
    };

    return categoryMap[category] ?? {
      'name': category,
      'icon': Icons.category,
      'color': Colors.grey,
    };
  }

  Widget _buildCategoryCard(String name, String percentage, IconData icon, Color color, double amount) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.glass(),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border()),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: AppColors.glass(),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 14),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name.toUpperCase(), style: AppTextStyles.captionBold),
              const SizedBox(height: 4),
              Text(
                percentage,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Rp ${_formatCurrency(amount)}',
                style: AppTextStyles.caption,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
