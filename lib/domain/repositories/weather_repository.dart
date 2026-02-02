import '../entities/weather_entity.dart';

abstract class WeatherRepository {
  Future<WeatherEntity> getWeather(String cityName);
  Future<WeatherEntity> getWeatherByLocation(double lat, double lon);
}
