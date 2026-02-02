import '../entities/weather_entity.dart';
import '../repositories/weather_repository.dart';

class GetWeatherByLocationUseCase {
  final WeatherRepository repository;

  GetWeatherByLocationUseCase(this.repository);

  Future<WeatherEntity> execute(double lat, double lon) {
    return repository.getWeatherByLocation(lat, lon);
  }
}
