import 'package:flutter/material.dart';
import '../utils/app_colors.dart';

class StatusChip extends StatelessWidget {
  final String status;

  const StatusChip({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final color = _getColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color, width: 1),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }

  Color _getColor(String status) {
    switch (status.toLowerCase()) {
      case 'available':
        return AppColors.available;
      case 'not available':
        return AppColors.notAvailable;
      case 'pending':
        return AppColors.pending;
      case 'matched':
        return AppColors.matched;
      case 'fulfilled':
        return AppColors.fulfilled;
      case 'urgent':
        return AppColors.urgent;
      case 'cancelled':
        return AppColors.cancelled;
      default:
        return Colors.grey;
    }
  }
}