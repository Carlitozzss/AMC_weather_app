import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/models/weather.dart'; // Ensure this path is correct

void main() {
  group('Weather Model - fromJson', () {
    test('should return a valid Weather object from Manila OpenWeatherMap JSON', () {
      // 1. Arrange: Mocking the Manila API structure
      final Map<String, dynamic> jsonResponse = {
        "weather": [
          {"main": "Clouds", "description": "broken clouds"}
        ],
        "main": {
          "temp": 31.2,
          "humidity": 62
        },
        "wind": {"speed": 4.12},
        "name": "Manila",
      };

      // 2. Act
      final result = Weather.fromJson(jsonResponse);

      // 3. Assert: Match the fields in your Weather class
      expect(result.city, 'Manila');
      expect(result.temperature, 31.2);
      expect(result.description, 'broken clouds');
      expect(result.humidity, 62);
      expect(result.windSpeed, 4.12);
    });

    test('should handle integer values and convert them to doubles', () {
      final Map<String, dynamic> jsonWithInt = {
        "name": "Manila",
        "main": {"temp": 30, "humidity": 60},
        "weather": [{"description": "clear sky"}],
        "wind": {"speed": 5}
      };

      final result = Weather.fromJson(jsonWithInt);

      expect(result.temperature, 30.0);
      expect(result.windSpeed, 5.0);
    });
  });
}