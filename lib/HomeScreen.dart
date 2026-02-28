// ignore_for_file: file_names

import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'model/weather_service.dart';
import 'model/weather_model.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool isHover = false;
  final TextEditingController searchController = TextEditingController();
  WeatherModel? weather;
  bool isLoading = false;

  // اقتراحات المدن
  List<String> suggestions = [];

  String formatSunset(int timestamp) {
    final date = DateTime.fromMillisecondsSinceEpoch(timestamp * 1000);
    return DateFormat('hh:mm a').format(date);
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0XFF7B1FA2),
                  Color(0XFF28196A),
                  Color(0XFF24145C),
                  Color(0XFF101E56),
                  Color(0XFF305AFE),
                ],
              ),
            ),
          ),

          // Glass Card
          Center(
            child: MouseRegion(
              onEnter: (_) => setState(() => isHover = true),
              onExit: (_) => setState(() => isHover = false),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                transform: Matrix4.translationValues(0, isHover ? -15 : 0, 0),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                    child: Container(
                      width: 350,
                      padding: const EdgeInsets.all(30),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.25),
                        ),
                      ),
                      child: Column(
                        children: [

                          // Search TextField
                          TextField(
                            controller: searchController,
                            style: const TextStyle(color: Colors.white),
                            decoration: InputDecoration(
                              hintText: "Search city or country",
                              hintStyle: TextStyle(color: Colors.white.withOpacity(0.7)),
                              filled: true,
                              fillColor: Colors.white.withOpacity(0.1),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(20),
                                borderSide: BorderSide.none,
                              ),
                              prefixIcon: const Icon(
                                Icons.location_on,
                                color: Colors.white,
                              ),
                              suffixIcon: isLoading
                                  ? const Padding(
                                      padding: EdgeInsets.all(12),
                                      child: CircularProgressIndicator(strokeWidth: 2),
                                    )
                                  : const Icon(Icons.search, color: Colors.white),
                            ),

                            // اقتراحات المدن عند الكتابة
                            onChanged: (value) async {
                              if (value.length < 2) {
                                suggestions.clear();
                                setState(() {});
                                return;
                              }

                              suggestions = await WeatherService().searchCities(value);
                              setState(() {});
                            },

                            // بحث عند الضغط Enter
                            onSubmitted: (value) async {
                              setState(() => isLoading = true);

                              try {
                                weather = await WeatherService().getWeather(value);
                              } catch (e) {
                                ScaffoldMessenger.of(context)
                                    .showSnackBar(
                                  const SnackBar(content: Text("City not found")),
                                );
                              }

                              setState(() => isLoading = false);
                            },
                          ),

                          // عرض الاقتراحات
                          if (suggestions.isNotEmpty)
                            Container(
                              margin: const EdgeInsets.only(top: 10),
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.4),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: ListView.builder(
                                shrinkWrap: true,
                                itemCount: suggestions.length,
                                itemBuilder: (context, index) {
                                  return ListTile(
                                    title: Text(
                                      suggestions[index],
                                      style: const TextStyle(color: Colors.white),
                                    ),
                                    onTap: () async {
                                      searchController.text = suggestions[index];

                                      weather = await WeatherService()
                                          .getWeather(suggestions[index]);

                                      suggestions.clear();
                                      setState(() {});
                                    },
                                  );
                                },
                              ),
                            ),

                          const SizedBox(height: 15),

                          // Temperature
                          Text(
                            weather != null ? "${weather!.temp.round()}°C" : "--°C",
                            style: const TextStyle(
                              fontSize: 60,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          // Weather state
                          Text(
                            weather != null ? weather!.condition : "Search a city",
                            style: TextStyle(
                              fontSize: 22,
                              color: Colors.white.withOpacity(0.7),
                            ),
                          ),

                          const SizedBox(height: 25),

                          // Humidity & Wind
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Humidity: ${weather?.humidity ?? "--"}%",
                                style: const TextStyle(fontSize: 14),
                              ),
                              Text(
                                "Wind: ${weather?.windSpeed ?? "--"} km/h",
                                style: const TextStyle(fontSize: 14),
                              ),
                            ],
                          ),

                          const SizedBox(height: 25),

                          // Sunset
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              "Sunset: ${weather != null ? formatSunset(weather!.sunset) : "--"}",
                              style: const TextStyle(fontSize: 14),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}