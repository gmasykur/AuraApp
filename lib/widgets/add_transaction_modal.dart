
// ==========================================
// FILE: lib/widgets/add_transaction_modal.dart
// ==========================================
import 'package:flutter/material.dart';
import '../constants/colors.dart';
import '../constants/text_styles.dart';
import '../database/database_helper.dart';
import '../models/transaction.dart' as txn;

class AddTransactionModal extends StatefulWidget {
  final VoidCallback onClose;
  final VoidCallback? onTransactionAdded;

  const AddTransactionModal({
    Key? key,
    required this.onClose,
    this.onTransactionAdded,
  }) : super(key: key);

  @override
  State<AddTransactionModal> createState() => _AddTransactionModalState();
}

class _AddTransactionModalState extends State<AddTransactionModal> {
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  bool _isIncome = false; // false = expense, true = income
  String _selectedCategory = 'Food';
  bool _isSaving = false;

  final List<Map<String, dynamic>> _categories = [
    {'icon': Icons.coffee, 'label': 'Food', 'color': 0xFFCA8A04},
    {'icon': Icons.shopping_bag, 'label': 'Shop', 'color': 0xFFF97316},
    {'icon': Icons.directions_car, 'label': 'Trip', 'color': 0xFF3B82F6},
    {'icon': Icons.home, 'label': 'Home', 'color': 0xFF10B981},
    {'icon': Icons.local_hospital, 'label': 'Health', 'color': 0xFFEF4444},
    {'icon': Icons.school, 'label': 'Education', 'color': 0xFF8B5CF6},
    {'icon': Icons.sports_soccer, 'label': 'Sports', 'color': 0xFFF59E0B},
    {'icon': Icons.movie, 'label': 'Entertainment', 'color': 0xFFEC4899},
  ];

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _saveTransaction() async {
    if (_amountController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter an amount')),
      );
      return;
    }

    final amount = double.tryParse(_amountController.text.replaceAll('.', '').replaceAll(',', ''));
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid amount')),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      // Get icon data for selected category
      final categoryData = _categories.firstWhere(
        (cat) => cat['label'] == _selectedCategory,
        orElse: () => _categories[0],
      );

      final transaction = txn.Transaction(
        name: _descriptionController.text.isNotEmpty
            ? _descriptionController.text
            : _selectedCategory,
        category: _selectedCategory,
        value: _isIncome ? amount : -amount,
        icon: categoryData['icon'].toString().split('.').last,
        color: categoryData['color'],
        isPositive: _isIncome,
      );

      await DatabaseHelper().insertTransaction(transaction);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Transaction saved successfully')),
      );

      widget.onTransactionAdded?.call();
      widget.onClose();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save transaction: $e')),
      );
    } finally {
      setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onClose,
      child: Container(
        color: Colors.black.withOpacity(0.6),
        child: Center(
          child: GestureDetector(
            onTap: () {},
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 24),
              padding: const EdgeInsets.all(32),
              constraints: const BoxConstraints(maxHeight: 600),
              decoration: BoxDecoration(
                color: AppColors.backgroundSecondary,
                borderRadius: BorderRadius.circular(40),
                border: Border.all(color: AppColors.border(opacity: 0.2)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.5),
                    blurRadius: 30,
                  ),
                ],
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 48,
                      height: 6,
                      decoration: BoxDecoration(
                        color: AppColors.glass(opacity: 0.1),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    const SizedBox(height: 32),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TextButton(
                          onPressed: widget.onClose,
                          child: Text('BATAL', style: AppTextStyles.captionBold),
                        ),
                        const Text(
                          'Transaksi',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text('RIWAYAT', style: AppTextStyles.captionBold),
                      ],
                    ),
                    const SizedBox(height: 32),
                    Column(
                      children: [
                        Text('INPUT NOMINAL (IDR)', style: AppTextStyles.captionBold),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _amountController,
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                          ),
                          decoration: InputDecoration(
                            prefixText: 'Rp ',
                            prefixStyle: TextStyle(color: Colors.grey[600], fontSize: 24),
                            border: InputBorder.none,
                            hintText: '0',
                            hintStyle: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 36,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: AppColors.glass(),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.glass(opacity: 0.05)),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () => setState(() => _isIncome = false),
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                decoration: BoxDecoration(
                                  color: !_isIncome ? AppColors.glass(opacity: 0.1) : Colors.transparent,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  'OUT',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: !_isIncome ? Colors.white : Colors.grey[600],
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 2,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: GestureDetector(
                              onTap: () => setState(() => _isIncome = true),
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                decoration: BoxDecoration(
                                  color: _isIncome ? AppColors.glass(opacity: 0.1) : Colors.transparent,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  'IN',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: _isIncome ? Colors.white : Colors.grey[600],
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 2,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text('PILIH KATEGORI', style: AppTextStyles.captionBold),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: _categories.map((category) {
                        final isSelected = _selectedCategory == category['label'];
                        return GestureDetector(
                          onTap: () => setState(() => _selectedCategory = category['label']),
                          child: Column(
                            children: [
                              Container(
                                width: 56,
                                height: 56,
                                decoration: BoxDecoration(
                                  color: isSelected ? AppColors.accentBlue : AppColors.glass(),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: isSelected ? AppColors.accentBlue : AppColors.border(),
                                  ),
                                ),
                                child: Center(
                                  child: Icon(
                                    category['icon'] as IconData,
                                    color: isSelected ? Colors.white : Colors.white,
                                    size: 18,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                category['label'].toUpperCase(),
                                style: TextStyle(
                                  color: isSelected ? AppColors.accentBlue : Colors.grey[600],
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24),
                    TextField(
                      controller: _descriptionController,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        labelText: 'Deskripsi (Opsional)',
                        labelStyle: TextStyle(color: Colors.grey[600]),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: AppColors.border()),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: AppColors.border()),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: AppColors.accentBlue),
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isSaving ? null : _saveTransaction,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.accentBlue,
                          padding: const EdgeInsets.symmetric(vertical: 20),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(32),
                          ),
                          elevation: 20,
                          shadowColor: AppColors.accentBlue.withOpacity(0.3),
                        ),
                        child: _isSaving
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                ),
                              )
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: const [
                                  Icon(Icons.lock, size: 18),
                                  SizedBox(width: 12),
                                  Text(
                                    'Simpan di Vault Lokal',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
