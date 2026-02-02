import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/constants/app_colors.dart';
import '../bloc/weather_bloc.dart';
import '../bloc/weather_event.dart';
import '../bloc/weather_state.dart';
import '../widgets/forecast_list.dart';
import '../widgets/glass_container.dart';
import '../widgets/weather_detail_tile.dart';
import '../widgets/liquid_background.dart';
import 'city_list_page.dart';

class WeatherPage extends StatefulWidget {
  const WeatherPage({super.key});

  @override
  State<WeatherPage> createState() => _WeatherPageState();
}

class _WeatherPageState extends State<WeatherPage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<WeatherBloc>().add(GetWeatherByLocationEvent());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  LinearGradient _getBackgroundGradient(String? mainCondition, double? temp) {
    if (mainCondition == null || temp == null) return AppColors.nightGradient;

    if (temp < 0 &&
        (mainCondition.toLowerCase() == 'clear' ||
            mainCondition.toLowerCase() == 'clouds')) {
      return AppColors.starryNightGradient;
    } else if (temp < 0) {
      return AppColors.coldGradient;
    } else if (temp >= 0 && temp <= 15) {
      return AppColors.coolGradient;
    } else if (temp > 20 && mainCondition.toLowerCase() == 'clear') {
      return AppColors.sunnyGradient;
    }

    switch (mainCondition.toLowerCase()) {
      case 'clouds':
        return AppColors.darkCloudyGradient;
      case 'rain':
      case 'drizzle':
      case 'thunderstorm':
        return AppColors.rainyGradient;
      case 'clear':
        return AppColors.sunnyGradient;
      default:
        return AppColors.nightGradient;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WeatherBloc, WeatherState>(
      builder: (context, state) {
        String? condition;
        double? temperature;

        if (state is WeatherLoaded) {
          condition = state.weather.main;
          temperature = state.weather.temperature;
        }

        return Scaffold(
          extendBodyBehindAppBar: true,
          bottomNavigationBar: GlassContainer(
            borderRadius: 0,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.map, color: Colors.white),
                  onPressed: () {
                    context.read<WeatherBloc>().add(
                      GetWeatherByLocationEvent(),
                    );
                  },
                ),
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.circle, size: 8, color: Colors.white),
                      const SizedBox(width: 8),
                      Icon(
                        Icons.circle,
                        size: 8,
                        color: Colors.white.withValues(alpha: 0.5),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.list, color: Colors.white, size: 28),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const CityListPage(),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          body: Stack(
            children: [
              LiquidBackground(
                gradient: _getBackgroundGradient(condition, temperature),
              ).animate().fadeIn(duration: 800.ms),

              // Content Layer
              SafeArea(
                child: Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            const SizedBox(height: 60),
                            if (state is WeatherInitial) ...[
                              GlassContainer(
                                child: TextField(
                                  controller: _searchController,
                                  style: AppTextStyles.bodyLarge,
                                  decoration: const InputDecoration(
                                    hintText: 'Search city...',
                                    hintStyle: TextStyle(color: Colors.white54),
                                    border: InputBorder.none,
                                    prefixIcon: Icon(
                                      Icons.search,
                                      color: Colors.white,
                                    ),
                                  ),
                                  onSubmitted: (value) {
                                    if (value.isNotEmpty) {
                                      context.read<WeatherBloc>().add(
                                        GetWeatherEvent(value),
                                      );
                                    }
                                  },
                                ),
                              ).animate().fadeIn(),
                            ] else if (state is WeatherLoading) ...[
                              const CircularProgressIndicator(
                                color: Colors.white,
                              ),
                            ] else if (state is WeatherError) ...[
                              GlassContainer(
                                child: Text(
                                  state.message,
                                  style: const TextStyle(
                                    color: Colors.redAccent,
                                  ),
                                ),
                              ).animate().shake(),
                            ] else if (state is WeatherLoaded) ...[
                              Text(
                                state.weather.cityName,
                                style: AppTextStyles.titleLarge.copyWith(
                                  fontSize: 32,
                                ),
                              ).animate().fadeIn().slideY(begin: -0.2),

                              Text(
                                '${state.weather.temperature.round()}°',
                                style: AppTextStyles.displayLarge.copyWith(
                                  fontSize: 96,
                                  fontWeight: FontWeight.w200,
                                ),
                              ).animate().fadeIn().slideY(begin: -0.2),

                              Text(
                                state.weather.description.toUpperCase(),
                                style: AppTextStyles.bodyMedium.copyWith(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w500,
                                ),
                              ).animate().fadeIn().slideY(begin: -0.2),

                              Text(
                                'H:${(state.weather.temperature + 5).round()}° L:${(state.weather.temperature - 5).round()}°',
                                style: AppTextStyles.bodyMedium.copyWith(
                                  fontSize: 20,
                                ),
                              ).animate().fadeIn(),

                              const SizedBox(height: 48),

                              GlassContainer(
                                borderRadius: 20,
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'HOURLY FORECAST',
                                      style: AppTextStyles.bodyMedium.copyWith(
                                        fontSize: 12,
                                        color: Colors.white54,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    const Divider(
                                      color: Colors.white24,
                                      height: 1,
                                    ),
                                    const SizedBox(height: 12),
                                    const ForecastList(),
                                  ],
                                ),
                              ).animate().fadeIn().slideY(begin: 0.2),

                              const SizedBox(height: 16),

                              GlassContainer(
                                    borderRadius: 20,
                                    padding: const EdgeInsets.all(16),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '10-DAY FORECAST',
                                          style: AppTextStyles.bodyMedium
                                              .copyWith(
                                                fontSize: 12,
                                                color: Colors.white54,
                                              ),
                                        ),
                                        const SizedBox(height: 12),
                                        for (int i = 0; i < 5; i++)
                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 8,
                                            ),
                                            child: Row(
                                              children: [
                                                SizedBox(
                                                  width: 60,
                                                  child: Text(
                                                    [
                                                      'Today',
                                                      'Tue',
                                                      'Wed',
                                                      'Thu',
                                                      'Fri',
                                                    ][i],
                                                    style: AppTextStyles
                                                        .titleLarge
                                                        .copyWith(fontSize: 18),
                                                  ),
                                                ),
                                                const Spacer(),
                                                const Icon(
                                                  Icons.wb_sunny,
                                                  size: 24,
                                                  color: Colors.yellow,
                                                ),
                                                const Spacer(),
                                                SizedBox(
                                                  width: 80,
                                                  child: Text(
                                                    '18°  24°',
                                                    textAlign: TextAlign.end,
                                                    style: AppTextStyles
                                                        .titleLarge
                                                        .copyWith(
                                                          fontSize: 18,
                                                          color: Colors.white70,
                                                        ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                      ],
                                    ),
                                  )
                                  .animate()
                                  .fadeIn(delay: 200.ms)
                                  .slideY(begin: 0.2),

                              const SizedBox(height: 16),

                              Row(
                                children: [
                                  Expanded(
                                    child: WeatherDetailTile(
                                      icon: Icons.water_drop,
                                      title: 'HUMIDITY',
                                      value: '${state.weather.humidity}%',
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: WeatherDetailTile(
                                      icon: Icons.air,
                                      title: 'WIND',
                                      value: '${state.weather.windSpeed} km/h',
                                    ),
                                  ),
                                ],
                              ),
                            ],
                            const SizedBox(height: 80),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
