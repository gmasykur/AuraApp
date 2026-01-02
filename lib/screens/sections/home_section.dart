
// ==========================================
// FILE: lib/screens/sections/home_section.dart
// ==========================================
import 'package:flutter/material.dart';
import '../../constants/colors.dart';
import '../../constants/text_styles.dart';
import '../../widgets/transaction_card.dart';
import '../../models/transaction.dart' as txn;
import '../../models/wallet.dart';
import '../../models/profile.dart';
import '../../database/database_helper.dart';

class HomeSection extends StatefulWidget {
  final VoidCallback? onDataChanged;

  const HomeSection({Key? key, this.onDataChanged}) : super(key: key);

  @override
  State<HomeSection> createState() => HomeSectionState();
}

class HomeSectionState extends State<HomeSection> {
  List<txn.Transaction> _transactions = [];
  double _totalBalance = 0.0;
  Profile? _profile;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final transactions = await DatabaseHelper().getTransactions();
    final wallets = await DatabaseHelper().getWallets();
    final profile = await DatabaseHelper().getProfile();
    final totalBalance = wallets.fold<double>(0.0, (sum, wallet) => sum + wallet.balance);

    setState(() {
      _transactions = transactions.take(4).toList(); // Show only first 4
      _totalBalance = totalBalance;
      _profile = profile;
      _isLoading = false;
    });
  }

  void refreshData() {
    _loadData();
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
        _buildBalanceCard(),
        const SizedBox(height: 24),
        _buildAIInsights(),
        const SizedBox(height: 24),
        _buildTransactionsList(),
        const SizedBox(height: 40), // Extra space for stability
      ],
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('Pagi, ${_profile?.name ?? 'User'}', style: AppTextStyles.subtitle),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.accentBlue.withOpacity(0.1),
                    border: Border.all(color: AppColors.accentBlue.withOpacity(0.2)),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    'OFFLINE V3',
                    style: TextStyle(
                      color: AppColors.accentBlue,
                      fontSize: 8,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            const Row(
              children: [
                Text('Local Vault', style: AppTextStyles.heading3),
                SizedBox(width: 8),
                Icon(Icons.shield_outlined, color: AppColors.accentBlue, size: 18),
              ],
            ),
          ],
        ),
        Row(
          children: [
            Stack(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.glass(),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border()),
                  ),
                  child: Icon(
                    Icons.notifications_outlined,
                    color: Colors.grey[300],
                    size: 18,
                  ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 8),
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.accentBlue, Color(0xFF2563EB)],
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withOpacity(0.2), width: 2),
              ),
              child: Center(
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.person_outline,
                    color: AppColors.accentBlue,
                    size: 18,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBalanceCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.glass(),
        borderRadius: BorderRadius.circular(40),
        border: Border.all(color: AppColors.border()),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.memory, color: AppColors.accentBlue, size: 12),
                  const SizedBox(width: 8),
                  Text(
                    'HARDWARE-ENCRYPTION',
                    style: AppTextStyles.captionBold.copyWith(
                      color: AppColors.accentBlue,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.glass(opacity: 0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.glass(opacity: 0.05)),
                ),
                child: Icon(Icons.show_chart, color: Colors.grey[600], size: 14),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Rp ${_totalBalance.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 36,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppColors.accentGreen,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text('VERIFIED SYSTEM STATUS', style: AppTextStyles.captionBold),
            ],
          ),
          const SizedBox(height: 32),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.glass(),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.glass(opacity: 0.05)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: AppColors.accentGreen.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.arrow_downward,
                          color: AppColors.accentGreen,
                          size: 16,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('IN', style: AppTextStyles.captionBold),
                          const Text(
                            '+12.5%',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.glass(),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.glass(opacity: 0.05)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: AppColors.accentRed.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.arrow_upward,
                          color: AppColors.accentRed,
                          size: 16,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('OUT', style: AppTextStyles.captionBold),
                          const Text(
                            '-3.2%',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAIInsights() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            const Icon(Icons.flash_on, color: AppColors.accentYellow, size: 14),
            const SizedBox(width: 8),
            Text('AI Insights:', style: AppTextStyles.subtitle),
            const SizedBox(width: 4),
            Text('Pengeluaran turun 5%', style: AppTextStyles.body.copyWith(fontSize: 12)),
          ],
        ),
        Icon(Icons.search, color: Colors.grey[600], size: 16),
      ],
    );
  }

  Widget _buildTransactionsList() {
    return Column(
      children: _transactions.map((transaction) {
        IconData iconData;
        switch (transaction.icon) {
          case 'shopping_bag':
            iconData = Icons.shopping_bag;
            break;
          case 'show_chart':
            iconData = Icons.show_chart;
            break;
          case 'coffee':
            iconData = Icons.coffee;
            break;
          case 'home':
            iconData = Icons.home;
            break;
          default:
            iconData = Icons.attach_money;
        }

        return Column(
          children: [
            TransactionCard(
              name: transaction.name,
              category: transaction.category,
              value: transaction.isPositive
                  ? '+Rp ${transaction.value.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}'
                  : '-Rp ${(-transaction.value).toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}',
              icon: iconData,
              color: Color(transaction.color),
              isPositive: transaction.isPositive,
            ),
            const SizedBox(height: 12),
          ],
        );
      }).toList(),
    );
  }
}
