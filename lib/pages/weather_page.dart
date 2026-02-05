import 'package:flutter/material.dart';
import '../models/weather_model.dart';
import '../services/weather_service.dart';

class WeatherPage extends StatefulWidget {
  const WeatherPage({Key? key}) : super(key: key);

  @override
  State<WeatherPage> createState() => _WeatherPageState();
}

class _WeatherPageState extends State<WeatherPage> {
  final _weatherService = WeatherService();
  Weather? _weather;
  bool _loading = true;

  Future<void> _fetchWeather() async {
    try {
      final weather = await _weatherService.getWeatherByCurrentLocation();
      setState(() {
        _weather = weather;
        _loading = false;
      });
    } catch (e) {
      debugPrint(e.toString());
      setState(() {
        _loading = false;
      });
    }
  }

  String getWeatherImage(String? mainCondition) {
    if (mainCondition == null) return 'assets/images/1.png';

    switch (mainCondition.toLowerCase()) {
      case 'clouds':
      case 'mist':
      case 'smoke':
      case 'haze':
      case 'dust':
      case 'fog':
        return 'assets/images/3.png';
      case 'rain':
      case 'drizzle':
      case 'shower rain':
        return 'assets/images/4.png';
      case 'thunderstorm':
        return 'assets/images/thunder.png';
      case 'clear':
        return 'assets/images/2.png';
      default:
        return 'assets/images/2.png';
    }
  }

  @override
  void initState() {
    super.initState();
    _fetchWeather();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[800],
      body: Center(
        child: _loading
            ? const CircularProgressIndicator(color: Colors.white)
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _weather?.cityName ?? "Unknown",
                    style: const TextStyle(
                      fontSize: 24,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Image.asset(
                    getWeatherImage(_weather?.mainCondition),
                    width: 150,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    _weather != null
                        ? '${_weather!.temperature.round()}°C'
                        : '--°C',
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _weather?.mainCondition ?? '',
                    style: const TextStyle(
                      fontSize: 18,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
