// ==========================================
// FILE: lib/screens/main_screen.dart
// ==========================================
import 'package:flutter/material.dart';
import '../constants/colors.dart';
import '../widgets/add_transaction_modal.dart';
import 'sections/home_section.dart';
import 'sections/analytics_section.dart';
import 'sections/wallet_section.dart';
import 'sections/settings_section.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({Key? key}) : super(key: key);

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int activeTab = 0;
  bool showAddModal = false;
  final GlobalKey<HomeSectionState> _homeKey = GlobalKey<HomeSectionState>();
  final GlobalKey<AnalyticsSectionState> _analyticsKey = GlobalKey<AnalyticsSectionState>();

  void _refreshHomeData() {
    _homeKey.currentState?.refreshData();
  }

  void _refreshAnalyticsData() {
    _analyticsKey.currentState?.refreshData();
  }

  void _refreshAllData() {
    _refreshHomeData();
    _refreshAnalyticsData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 400),
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.only(
                        left: 24,
                        right: 24,
                        top: 24,
                        bottom: 24,
                      ),
                      child: _buildContent(),
                    ),
                  ),
                ),
                _buildBottomNav(),
              ],
            ),
          ),
          if (showAddModal)
            AddTransactionModal(
              onClose: () => setState(() => showAddModal = false),
              onTransactionAdded: _refreshAllData,
            ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    switch (activeTab) {
      case 0:
        return HomeSection(key: _homeKey);
      case 1:
        return AnalyticsSection(key: _analyticsKey);
      case 2:
        return const WalletSection();
      case 3:
        return const SettingsSection();
      default:
        return HomeSection(key: _homeKey);
    }
  }

  Widget _buildBottomNav() {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 40),
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.glass(),
              borderRadius: BorderRadius.circular(40),
              border: Border.all(color: AppColors.border()),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(Icons.account_balance_wallet, 'Bank', 0),
                _buildNavItem(Icons.trending_up, 'Stats', 1),
                const SizedBox(width: 64),
                _buildNavItem(Icons.credit_card, 'Vault', 2),
                _buildNavItem(Icons.settings, 'Config', 3),
              ],
            ),
          ),
          Positioned(
            top: -32,
            child: GestureDetector(
              onTap: () => setState(() => showAddModal = true),
              child: Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: AppColors.accentBlue,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.background, width: 6),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.accentBlue.withOpacity(0.4),
                      blurRadius: 20,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: const Icon(Icons.add, color: Colors.white, size: 32),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, int index) {
    final isActive = activeTab == index;
    return GestureDetector(
      onTap: () => setState(() => activeTab = index),
      child: Container(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isActive ? AppColors.accentBlue : Colors.grey[600],
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: isActive ? AppColors.accentBlue : Colors.grey[600],
                fontSize: 8,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}