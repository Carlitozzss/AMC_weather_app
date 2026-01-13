import 'package:flutter/material.dart';
import '../models/weather.dart';
import '../services/weather_service.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({Key? key}) : super(key: key);

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  final TextEditingController _cityController = TextEditingController();
  late Future<Weather> weatherFuture;
  bool isFirstLoad = true;

  // Matcha Palette Colors
  final Color matchaDark = const Color(0xFF556B2F);
  final Color matchaMain = const Color(0xFF8DA36F);
  final Color matchaLight = const Color(0xFFC1D0B4);
  final Color matchaBg = const Color(0xFFF1F4ED);

  @override
  void initState() {
    super.initState();
    weatherFuture = WeatherService.getWeather('Manila');
  }

  // --- Helper Method for Dynamic Icons ---
  Widget _getWeatherIcon(String description) {
    String desc = description.toLowerCase();
    IconData iconData;
    Color iconColor = Colors.white;

    if (desc.contains('cloud')) {
      iconData = Icons.cloud_outlined;
    } else if (desc.contains('rain') || desc.contains('drizzle')) {
      iconData = Icons.umbrella_rounded;
    } else if (desc.contains('thunderstorm')) {
      iconData = Icons.thunderstorm_rounded;
    } else if (desc.contains('clear') || desc.contains('sun')) {
      iconData = Icons.wb_sunny_rounded;
      iconColor = Colors.orangeAccent; // Sun pop of color
    } else if (desc.contains('mist') || desc.contains('fog') || desc.contains('haze')) {
      iconData = Icons.filter_drama_rounded; // Foggy look
    } else if (desc.contains('snow')) {
      iconData = Icons.ac_unit_rounded;
    } else {
      iconData = Icons.wb_cloudy_rounded;
    }

    return Icon(
      iconData,
      size: 80,
      color: iconColor.withOpacity(0.9),
    );
  }

  void _searchWeather() {
    final String city = _cityController.text.trim();
    if (city.isEmpty) {
      _showSnackBar('Please enter a city name', Colors.orange);
      return;
    }
    setState(() {
      weatherFuture = WeatherService.getWeather(city);
      isFirstLoad = false;
    });
  }

  void _showSnackBar(String message, Color backgroundColor) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: backgroundColor,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  void dispose() {
    _cityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: matchaBg,
      appBar: AppBar(
        title: RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: 'ATMOS',
                style: TextStyle(
                  color: matchaDark,
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 4,
                ),
              ),
              const TextSpan(
                text: '•',
                style: TextStyle(color: Colors.orangeAccent, fontSize: 24),
              ),
              TextSpan(
                text: 'LY',
                style: TextStyle(
                  color: matchaMain,
                  fontSize: 24,
                  fontWeight: FontWeight.w300,
                ),
              ),
            ],
          ),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _cityController,
                    decoration: InputDecoration(
                      hintText: 'Search city...',
                      prefixIcon: Icon(Icons.location_on, color: matchaDark),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                    ),
                    onSubmitted: (_) => _searchWeather(),
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  decoration: BoxDecoration(
                    color: matchaDark,
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    onPressed: _searchWeather,
                    icon: const Icon(Icons.search, color: Colors.white),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 30),
            FutureBuilder<Weather>(
              future: weatherFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator(color: matchaDark));
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      children: [
                        const Icon(Icons.cloud_off, color: Colors.grey, size: 64),
                        const SizedBox(height: 16),
                        Text(
                          snapshot.error.toString().replaceFirst('Exception: ', ''),
                          style: TextStyle(color: matchaDark),
                        ),
                      ],
                    ),
                  );
                }

                if (snapshot.hasData) {
                  final weather = snapshot.data!;
                  return Container(
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [matchaMain, matchaDark],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(40),
                      boxShadow: [
                        BoxShadow(
                          color: matchaDark.withOpacity(0.3),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        )
                      ],
                    ),
                    child: Column(
                      children: [
                        Text(
                          weather.city.toUpperCase(),
                          style: const TextStyle(
                            fontSize: 18,
                            letterSpacing: 2,
                            fontWeight: FontWeight.w500,
                            color: Colors.white70,
                          ),
                        ),
                        const SizedBox(height: 15),

                        // ===== DYNAMIC WEATHER ICON =====
                        _getWeatherIcon(weather.description),

                        const SizedBox(height: 10),
                        Text(
                          '${weather.temperature.toStringAsFixed(0)}°',
                          style: const TextStyle(
                            fontSize: 80,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          weather.description.toUpperCase(),
                          style: const TextStyle(
                            fontSize: 14,
                            letterSpacing: 1.5,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 40),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            WeatherInfoCard(
                              icon: Icons.water_drop_outlined,
                              label: 'HUMIDITY',
                              value: '${weather.humidity}%',
                            ),
                            WeatherInfoCard(
                              icon: Icons.air_rounded,
                              label: 'WIND',
                              value: '${weather.windSpeed.toStringAsFixed(1)} m/s',
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                }
                return const Text('No data');
              },
            ),
          ],
        ),
      ),
    );
  }
}

class WeatherInfoCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const WeatherInfoCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: Colors.white60, size: 24),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(color: Colors.white60, fontSize: 10, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}