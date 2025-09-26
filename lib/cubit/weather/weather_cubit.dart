import 'package:equatable/equatable.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:weather/cubit/weather/weather_state.dart';
import '../../../repositories/weather_repository.dart';
import '../../models/weather.dart';



class WeatherCubit extends HydratedCubit<WeatherState> {
  WeatherCubit(this._weatherRepository) : super(const WeatherState());

  final WeatherRepository _weatherRepository;

  Future<void> fetchWeather(String? city) async {
    if (city == null || city.isEmpty) return;

    emit(state.copyWith(status: WeatherStatus.loading));

    try {
      final weather = await _weatherRepository.getWeather(city);
      emit(
        state.copyWith(
          status: WeatherStatus.success,
          weather: weather,
        ),
      );
    } on Exception {
      emit(state.copyWith(status: WeatherStatus.failure));
    }
  }

  Future<void> refreshWeather() async {
    if (!state.status.isSuccess) return;
    if (state.weather == null) return;

    try {
      final weather = await _weatherRepository.getWeather(
        state.weather!.location,
      );
      emit(
        state.copyWith(
          status: WeatherStatus.success,
          weather: weather,
        ),
      );
    } on Exception {
      emit(state);
    }
  }

  void toggleUnits() {
    final units = state.temperatureUnits.isFahrenheit
        ? TemperatureUnits.celsius
        : TemperatureUnits.fahrenheit;

    emit(state.copyWith(temperatureUnits: units));
  }

  @override
  WeatherState? fromJson(Map<String, dynamic> json) {
    return WeatherState(
      weather: Weather.fromJson(json['weather'] as Map<String, dynamic>),
      temperatureUnits: TemperatureUnits.values[json['temperatureUnits'] as int],
      status: WeatherStatus.values[json['status'] as int],
    );
  }

  @override
  Map<String, dynamic>? toJson(WeatherState state) {
    return {
      'weather': state.weather?.toJson(),
      'temperatureUnits': state.temperatureUnits.index,
      'status': state.status.index,
    };
  }
}

extension TemperatureConversion on double {
  double toFahrenheit() => (this * 9 / 5) + 32;
  double toCelsius() => (this - 32) * 5 / 9;
}
