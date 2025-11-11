import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../models/weather_model.dart';

class WeatherApiService {
  static const String _baseUrl = 'api.weatherapi.com';
  static const String _endpoint = '/v1/current.json';
  static const Duration _timeout = Duration(seconds: 8);

  String get _apiKey => dotenv.env['WEATHERAPI_KEY'] ?? '';

  Future<WeatherModel> getWeather(String city) async {
    if (_apiKey.isEmpty) {
      throw Exception('API key no configurada');
    }

    final uri = Uri.https(_baseUrl, _endpoint, {
      'key': _apiKey,
      'q': city,
      'lang': 'es'
    });

    final response = await http.get(uri).timeout(_timeout);
    
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return WeatherModel(
        cityName: data['location']['name'],
        country: data['location']['country'],
        temperature: data['current']['temp_c'].toDouble(),
        description: data['current']['condition']['text'],
        icon: data['current']['condition']['icon'].split('/').last.split('.').first,
        feelsLike: data['current']['feelslike_c'].toDouble(),
        humidity: data['current']['humidity'],
        windSpeed: data['current']['wind_kph'] / 3.6, // Convert to m/s
      );
    } else {
      throw Exception('Error: ${response.statusCode}');
    }
  }
}