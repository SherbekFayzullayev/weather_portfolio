import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import 'glass_container.dart';

class ForecastList extends StatelessWidget {
  const ForecastList({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, String>> forecast = [
      {'day': 'Now', 'temp': '24°', 'icon': 'cloud'},
      {'day': '2 PM', 'temp': '25°', 'icon': 'sun'},
      {'day': '4 PM', 'temp': '23°', 'icon': 'cloud_rain'},
      {'day': '6 PM', 'temp': '21°', 'icon': 'moon'},
      {'day': '8 PM', 'temp': '19°', 'icon': 'moon_stars'},
    ];

    return SizedBox(
      height: 140,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: forecast.length,
        itemBuilder: (context, index) {
          final item = forecast[index];
          return Padding(
            padding: const EdgeInsets.only(right: 12),
            child: GlassContainer(
              width: 80,
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(item['day']!, style: AppTextStyles.bodyMedium),
                  const Icon(Icons.cloud, color: AppColors.textWhite),
                  Text(
                    item['temp']!,
                    style: AppTextStyles.titleLarge.copyWith(fontSize: 20),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
