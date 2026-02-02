import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import 'glass_container.dart';

class WeatherDetailTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const WeatherDetailTile({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: AppColors.textWhite, size: 28),
          const SizedBox(height: 8),
          Text(title, style: AppTextStyles.bodyMedium),
          const SizedBox(height: 4),
          Text(value, style: AppTextStyles.titleLarge.copyWith(fontSize: 20)),
        ],
      ),
    );
  }
}
