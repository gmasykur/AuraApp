
// ==========================================
// FILE: lib/widgets/transaction_card.dart
// ==========================================
import 'package:flutter/material.dart';
import '../constants/colors.dart';
import '../constants/text_styles.dart';

class TransactionCard extends StatelessWidget {
  final String name;
  final String category;
  final String value;
  final IconData icon;
  final Color color;
  final bool isPositive;

  const TransactionCard({
    Key? key,
    required this.name,
    required this.category,
    required this.value,
    required this.icon,
    required this.color,
    this.isPositive = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.glass(),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: AppColors.border(),
        ),
        boxShadow: isPositive
            ? [
                BoxShadow(
                  color: AppColors.accentGreen.withOpacity(0.2),
                  blurRadius: 10,
                  offset: const Offset(-4, 0),
                ),
              ]
            : null,
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w500)),
                const SizedBox(height: 4),
                Text(
                  category.toUpperCase(),
                  style: AppTextStyles.captionBold,
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                value,
                style: AppTextStyles.body.copyWith(
                  color: isPositive ? AppColors.accentGreen : Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'LOKAL DB • 12:40',
                style: TextStyle(
                  color: Colors.grey[700],
                  fontSize: 9,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
