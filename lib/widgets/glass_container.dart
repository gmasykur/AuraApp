// ==========================================
// FILE: lib/widgets/glass_container.dart
// ==========================================
import 'package:flutter/material.dart';
import '../constants/colors.dart';

class GlassContainer extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final BorderRadius? borderRadius;
  final Color? borderColor;
  final List<BoxShadow>? boxShadow;

  const GlassContainer({
    Key? key,
    required this.child,
    this.padding,
    this.borderRadius,
    this.borderColor,
    this.boxShadow,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.glass(),
        borderRadius: borderRadius ?? BorderRadius.circular(24),
        border: Border.all(
          color: borderColor ?? AppColors.border(),
        ),
        boxShadow: boxShadow,
      ),
      child: child,
    );
  }
}
