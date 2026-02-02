import 'package:equatable/equatable.dart';

class WeatherEntity extends Equatable {
  final String cityName;
  final String main;
  final String description;
  final double temperature;
  final String iconCode;
  final int humidity;
  final double windSpeed;

  const WeatherEntity({
    required this.cityName,
    required this.main,
    required this.description,
    required this.temperature,
    required this.iconCode,
    required this.humidity,
    required this.windSpeed,
  });

  @override
  List<Object?> get props => [
    cityName,
    main,
    description,
    temperature,
    iconCode,
    humidity,
    windSpeed,
  ];
}
