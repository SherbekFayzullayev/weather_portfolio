import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_weather_usecase.dart';
import 'weather_event.dart';
import 'weather_state.dart';

import 'package:geolocator/geolocator.dart';
import '../../domain/usecases/get_weather_by_location_usecase.dart';

class WeatherBloc extends Bloc<WeatherEvent, WeatherState> {
  final GetWeatherUseCase getWeatherUseCase;
  final GetWeatherByLocationUseCase getWeatherByLocationUseCase;

  WeatherBloc(this.getWeatherUseCase, this.getWeatherByLocationUseCase)
    : super(WeatherInitial()) {
    on<GetWeatherEvent>((event, emit) async {
      emit(WeatherLoading());
      try {
        final weather = await getWeatherUseCase.execute(event.cityName);
        emit(WeatherLoaded(weather));
      } catch (e) {
        emit(WeatherError(e.toString()));
      }
    });

    on<GetWeatherByLocationEvent>((event, emit) async {
      emit(WeatherLoading());
      try {
        LocationPermission permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.denied) {
          permission = await Geolocator.requestPermission();
          if (permission == LocationPermission.denied) {
            emit(const WeatherError("Location permission denied"));
            return;
          }
        }

        if (permission == LocationPermission.deniedForever) {
          emit(const WeatherError("Location permission denied forever"));
          return;
        }

        final position = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
          ),
        );

        final weather = await getWeatherByLocationUseCase.execute(
          position.latitude,
          position.longitude,
        );
        emit(WeatherLoaded(weather));
      } catch (e) {
        emit(WeatherError(e.toString()));
      }
    });
  }
}
