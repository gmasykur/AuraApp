
// ==========================================
// FILE: lib/screens/sections/wallet_section.dart
// ==========================================
import 'package:flutter/material.dart';
import '../../constants/colors.dart';
import '../../constants/text_styles.dart';
import '../../widgets/vault_card.dart';
import '../../models/wallet.dart';
import '../../database/database_helper.dart';

class WalletSection extends StatefulWidget {
  const WalletSection({Key? key}) : super(key: key);

  @override
  State<WalletSection> createState() => _WalletSectionState();
}

class _WalletSectionState extends State<WalletSection> {
  List<Wallet> _wallets = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadWallets();
  }

  Future<void> _loadWallets() async {
    final wallets = await DatabaseHelper().getWallets();
    setState(() {
      _wallets = wallets;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Digital Vaults', style: AppTextStyles.heading2),
        const SizedBox(height: 24),
        ..._wallets.map((wallet) => Column(
          children: [
            VaultCard(
              label: wallet.label,
              balance: 'Rp ${wallet.balance.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}',
              type: wallet.type,
              id: wallet.vaultId,
              colorStart: Color(wallet.colorStart),
              colorEnd: Color(wallet.colorEnd),
            ),
            const SizedBox(height: 16),
          ],
        )),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 20),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.border(opacity: 0.2), width: 2),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.add, color: Colors.grey, size: 20),
              const SizedBox(width: 12),
              Text(
                'Tambah Vault Baru',
                style: AppTextStyles.body.copyWith(color: Colors.grey[600]),
              ),
            ],
          ),
        ),
        const SizedBox(height: 40), // Extra space for stability
      ],
    );
  }
}
