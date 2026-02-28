class WeatherModel {
  final double temp;
  final String condition;
  final int humidity;
  final double windSpeed;
  final int sunset;

  WeatherModel({
    required this.temp,
    required this.condition,
    required this.windSpeed,
    required this.humidity,
    required this.sunset,
  });

  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    return WeatherModel(
      temp: json['main']['temp'].toDouble(),
      condition: json['weather'][0]['main'],
      humidity: json['main']['humidity'],
      windSpeed: json['wind']['speed'],
      sunset: json['sys']['sunset'],
    );
  }
}
