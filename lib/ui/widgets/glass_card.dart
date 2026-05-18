import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';

class GlassCard extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final EdgeInsetsGeometry padding;
  final double? height;
  final double? width;
  final Color? color;
  final Border? border;

  final EdgeInsetsGeometry? margin;

  const GlassCard({
    super.key,
    required this.child,
    this.borderRadius = 16.0,
    this.padding = const EdgeInsets.all(16.0),
    this.margin,
    this.height,
    this.width,
    this.color,
    this.border,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      padding: padding,
      margin: margin,
      decoration: BoxDecoration(
        color: color ?? const Color(0x1F1E293B), // Semitransparent Slate
        borderRadius: BorderRadius.circular(borderRadius),
        border: border ?? Border.all(color: const Color(0x1EFFFFFF), width: 1),
        boxShadow: AppColors.softShadow,
      ),
      child: child,
    );
  }
}
