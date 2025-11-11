import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../models/weather_model.dart';

class WeatherService {
  static const String _baseUrl = 'api.weatherapi.com';
  static const String _endpoint = '/v1/current.json';
  static const Duration _timeout = Duration(seconds: 8);
  static const int _maxRetries = 3;

  String get _apiKey => dotenv.env['WEATHERAPI_KEY'] ?? '';

  Future<WeatherModel> getWeather(String city) async {
    if (_apiKey.isEmpty) {
      throw Exception('API key no configurada');
    }

    if (city.trim().isEmpty) {
      throw Exception('Ciudad no puede estar vacía');
    }

    final sanitizedCity = _sanitizeInput(city);
    return _fetchWithRetry(sanitizedCity);
  }

  String _sanitizeInput(String input) {
    return input.trim().replaceAll(RegExp(r'[^\w\s,.-]'), '');
  }

  Future<WeatherModel> _fetchWithRetry(String city, [int attempt = 1]) async {
    try {
      final uri = Uri.https(_baseUrl, _endpoint, {
        'key': _apiKey,
        'q': city,
        'lang': 'es',
        'aqi': 'no'
      });

      final response = await http.get(uri).timeout(_timeout);
      print('URL: $uri');
      print('Status: ${response.statusCode}');
      print('Body: ${response.body}');
      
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
          windSpeed: data['current']['wind_kph'] / 3.6,
        );
      } else if (response.statusCode == 429 && attempt < _maxRetries) {
        await Future.delayed(Duration(seconds: attempt * 2));
        return _fetchWithRetry(city, attempt + 1);
      } else {
        throw _handleHttpError(response.statusCode);
      }
    } on TimeoutException {
      if (attempt < _maxRetries) {
        await Future.delayed(Duration(seconds: attempt * 2));
        return _fetchWithRetry(city, attempt + 1);
      }
      throw Exception('Tiempo de espera agotado');
    } on SocketException {
      throw Exception('Sin conexión a internet');
    } catch (e) {
      if (attempt < _maxRetries && e is! FormatException) {
        await Future.delayed(Duration(seconds: attempt * 2));
        return _fetchWithRetry(city, attempt + 1);
      }
      rethrow;
    }
  }

  Exception _handleHttpError(int statusCode) {
    switch (statusCode) {
      case 401:
        return Exception('API key inválida');
      case 404:
        return Exception('Ciudad no encontrada');
      case 429:
        return Exception('Demasiadas solicitudes');
      case 500:
        return Exception('Error del servidor');
      default:
        return Exception('Error HTTP: $statusCode');
    }
  }
}