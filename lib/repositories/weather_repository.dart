import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:weather/configs/api_key.dart';
import '../models/location.dart';
import '../models/weather.dart';


class WeatherRequestFailure implements Exception {}
class WeatherNotFoundFailure implements Exception {}

class WeatherRepository {
  WeatherRepository({http.Client? httpClient})
      : _httpClient = httpClient ?? http.Client();

  final http.Client _httpClient;

  Future<Weather> getWeather(String city) async {
    final location = await _locationSearch(city);
    return _getWeather(location);
  }

  Future<Location> _locationSearch(String query) async {
    final locationRequest = Uri.https(
      ApiKey.baseUrlGeocoding,
      '/v1/search',
      {'name': query, 'count': '1'},
    );

    final locationResponse = await _httpClient.get(locationRequest);

    if (locationResponse.statusCode != 200) {
      throw WeatherRequestFailure();
    }

    final locationJson = jsonDecode(locationResponse.body) as Map<String, dynamic>;

    if (locationJson['results'] == null ||
        (locationJson['results'] as List).isEmpty) {
      throw WeatherNotFoundFailure();
    }

    final result = locationJson['results'][0] as Map<String, dynamic>;
    return Location(
      id: result['id'] as int,
      name: result['name'] as String,
      latitude: (result['latitude'] as num).toDouble(),
      longitude: (result['longitude'] as num).toDouble(),
    );
  }

  Future<Weather> _getWeather(Location location) async {
    final weatherRequest = Uri.https(ApiKey.baseUrlWeather, '/v1/forecast', {
      'latitude': '${location.latitude}',
      'longitude': '${location.longitude}',
      'current_weather': 'true',
    });

    final weatherResponse = await _httpClient.get(weatherRequest);

    if (weatherResponse.statusCode != 200) {
      throw WeatherRequestFailure();
    }

    final bodyJson = jsonDecode(weatherResponse.body) as Map<String, dynamic>;
    final currentWeather = bodyJson['current_weather'] as Map<String, dynamic>;

    return Weather(
      condition: _mapWeatherCode(currentWeather['weathercode'] as int),
      lastUpdated: DateTime.now(),
      location: location.name,
      temperature: (currentWeather['temperature'] as num).toDouble(),
    );
  }

  WeatherCondition _mapWeatherCode(int weatherCode) {
    switch (weatherCode) {
      case 0:
        return WeatherCondition.clear;
      case 1:
      case 2:
      case 3:
      case 45:
      case 48:
        return WeatherCondition.cloudy;
      case 51:
      case 53:
      case 55:
      case 56:
      case 57:
      case 61:
      case 63:
      case 65:
      case 66:
      case 67:
      case 80:
      case 81:
      case 82:
      case 95:
      case 96:
      case 99:
        return WeatherCondition.rainy;
      case 71:
      case 73:
      case 75:
      case 77:
      case 85:
      case 86:
        return WeatherCondition.snowy;
      default:
        return WeatherCondition.unknown;
    }
  }
}