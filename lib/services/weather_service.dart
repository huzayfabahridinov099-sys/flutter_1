import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import '../models/weather_model.dart';

class WeatherService {
  static const String BASE_URL = 'https://api.openweathermap.org/data/2.5/weather';
  final String apiKey = 'cb48ef63d0ca9a502f56f88de0c1ed5d';

  WeatherService();

  // Получить погоду по координатам и взять город из GPS
  Future<Weather> getWeatherByCurrentLocation() async {
    // Разрешение
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      permission = await Geolocator.requestPermission();
    }

    // Координаты
    final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);

    // Определяем город по GPS
    final placemarks = await placemarkFromCoordinates(
        position.latitude, position.longitude);
    final cityName = placemarks.first.locality ?? "Unknown";

    // Запрос погоды по координатам
    final url = Uri.parse(
        '$BASE_URL?lat=${position.latitude}&lon=${position.longitude}&appid=$apiKey&units=metric');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return Weather(
        cityName: cityName, // берем город только из GPS
        temperature: (data['main']['temp'] as num).toDouble(),
        mainCondition: data['weather'][0]['main'],
      );
    } else {
      throw Exception(
          'Failed to load weather data: ${response.statusCode} ${response.reasonPhrase}');
    }
  }
}
