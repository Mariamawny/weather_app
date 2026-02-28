// ignore_for_file: unused_element

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'weather_model.dart';

class WeatherService {

  final String apiKey = dotenv.env['API_KEY']!;

    Uri _proxyUrl(String originalUrl) {
    return Uri.parse(
      'https://api.allorigins.win/raw?url=${Uri.encodeComponent(originalUrl)}',
    );
  }

  /// 🔍 Get Weather
  Future<WeatherModel> getWeather(String city) async {

    final url = Uri.parse(
      'https://api.openweathermap.org/data/2.5/weather'
      '?q=$city&appid=$apiKey&units=metric',
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return WeatherModel.fromJson(data);
    } else {
      throw Exception('Failed to load weather');
    }
  }


  /// 🔎 Search Cities (Autocomplete)
  Future<List<String>> searchCities(String query) async {

    if (query.isEmpty) return [];

    final url = Uri.parse(
      'https://api.openweathermap.org/geo/1.0/direct'
      '?q=$query&limit=5&appid=$apiKey',
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {

      final List data = jsonDecode(response.body);

      return data.map((city) {
        final name = city['name'];
        final country = city['country'];
        return '$name, $country';
      }).toList();

    } else {
      throw Exception('Failed to load cities');
    }
  }
}