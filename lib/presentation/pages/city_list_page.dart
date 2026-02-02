import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../domain/entities/weather_entity.dart';
import '../../domain/usecases/get_weather_usecase.dart';
import '../../injection_container.dart';
import '../bloc/weather_bloc.dart';
import '../bloc/weather_event.dart';
import '../widgets/glass_container.dart';

import 'package:shared_preferences/shared_preferences.dart';

class CityListPage extends StatefulWidget {
  const CityListPage({super.key});

  @override
  State<CityListPage> createState() => _CityListPageState();
}

class _CityListPageState extends State<CityListPage> {
  List<WeatherEntity> _cityWeathers = [];
  bool _isLoading = true;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadInitialCities();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _saveCities() async {
    final prefs = await SharedPreferences.getInstance();
    final cityNames = _cityWeathers.map((w) => w.cityName).toList();
    await prefs.setStringList('saved_cities', cityNames);
  }

  Future<void> _loadInitialCities() async {
    final getWeatherUseCase = sl<GetWeatherUseCase>();
    final prefs = await SharedPreferences.getInstance();

    List<String> initialCities =
        prefs.getStringList('saved_cities') ?? ['Ishtixon'];

    if (prefs.getStringList('saved_cities') == null) {
      await prefs.setStringList('saved_cities', initialCities);
    }

    final List<WeatherEntity> results = [];

    for (var city in initialCities) {
      try {
        final weather = await getWeatherUseCase.execute(city);
        results.add(weather);
      } catch (e) {
        debugPrint("Error fetching $city: $e");
      }
    }

    if (mounted) {
      setState(() {
        _cityWeathers = results;
        _isLoading = false;
      });
    }
  }

  Future<void> _addCity(String cityName) async {
    if (cityName.isEmpty) return;

    if (_cityWeathers.any(
      (w) => w.cityName.toLowerCase() == cityName.toLowerCase(),
    )) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("City already added!")));
      return;
    }

    setState(() => _isLoading = true);
    try {
      final getWeatherUseCase = sl<GetWeatherUseCase>();
      final weather = await getWeatherUseCase.execute(cityName);

      if (mounted) {
        setState(() {
          _cityWeathers.add(weather);
          _isLoading = false;
        });
        _searchController.clear();
        _saveCities();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Could not find city: $cityName")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Weather', style: AppTextStyles.titleLarge),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.more_horiz_rounded, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: _isLoading && _cityWeathers.isEmpty
                ? const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _cityWeathers.length,
                    itemBuilder: (context, index) {
                      final weather = _cityWeathers[index];
                      final now = DateTime.now();
                      final timeString = DateFormat('HH:mm').format(now);

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Dismissible(
                          key: Key(weather.cityName),
                          direction: DismissDirection.endToStart,
                          onDismissed: (direction) {
                            setState(() {
                              _cityWeathers.removeAt(index);
                            });
                            _saveCities();

                            ScaffoldMessenger.of(context).hideCurrentSnackBar();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                duration: const Duration(milliseconds: 1500),
                                behavior: SnackBarBehavior.floating,
                                content: Text('${weather.cityName} removed'),
                                action: SnackBarAction(
                                  label: 'Undo',
                                  onPressed: () {
                                    setState(() {
                                      _cityWeathers.insert(index, weather);
                                    });
                                    _saveCities();
                                  },
                                ),
                              ),
                            );
                          },
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 20),
                            decoration: BoxDecoration(
                              color: Colors.red.withValues(alpha: 0.8),
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: const Icon(
                              Icons.delete,
                              color: Colors.white,
                              size: 32,
                            ),
                          ),
                          child: GestureDetector(
                            onTap: () {
                              context.read<WeatherBloc>().add(
                                GetWeatherEvent(weather.cityName),
                              );
                              Navigator.pop(context);
                            },
                            child: GlassContainer(
                              height: 130,
                              borderRadius: 24,
                              padding: const EdgeInsets.all(20),
                              child: Stack(
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        weather.cityName,
                                        style: AppTextStyles.titleLarge
                                            .copyWith(fontSize: 24),
                                      ),
                                      Text(
                                        timeString,
                                        style: AppTextStyles.bodyMedium,
                                      ),
                                    ],
                                  ),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          '${weather.temperature.round()}°',
                                          style: AppTextStyles.displayLarge
                                              .copyWith(fontSize: 48),
                                        ),
                                        Text(
                                          weather.main,
                                          style: AppTextStyles.bodyMedium,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ).animate().fadeIn(delay: (index * 100).ms).slideX(),
                          ),
                        ),
                      );
                    },
                  ),
          ),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            decoration: const BoxDecoration(color: Colors.black),
            child: SafeArea(
              top: false,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Text(
                      "Learn more about weather data and map data",
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.5),
                        fontSize: 12,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                  Container(
                    height: 48,
                    decoration: BoxDecoration(
                      color: const Color(0xFF1C1C1E),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: TextField(
                      controller: _searchController,
                      style: const TextStyle(color: Colors.white, fontSize: 17),
                      textAlignVertical: TextAlignVertical.center,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(
                          Icons.search,
                          color: Color(0xFF8E8E93),
                          size: 24,
                        ),
                        hintText: "Search for a city or airport",
                        hintStyle: TextStyle(
                          color: Color(0xFF8E8E93),
                          fontSize: 17,
                        ),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                        isDense: true,
                      ),
                      onSubmitted: _addCity,
                      textInputAction: TextInputAction.search,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
