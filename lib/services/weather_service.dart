import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather_response.dart'; // Pastikan path ini sesuai
import '../utils/constants.dart'; // Pastikan path ini sesuai

class WeatherService {
  // Ambil Base URL dari constants
  static const String _baseUrl = Constants.baseUrl;

  Future<WeatherResponse> getWeather({double? lat, double? lon}) async {
    try {
      // Gunakan nilai dari parameter. Jika null, ambil default dari Constants
      final double latitude = lat ?? Constants.defaultLat;
      final double longitude = lon ?? Constants.defaultLon;

      final Map<String, dynamic> queryParams = {
        'lat': latitude.toString(),
        'lon': longitude.toString(),
      };

      // Membangun URI dengan query parameters
      final Uri uri = Uri.parse(_baseUrl).replace(queryParameters: queryParams);

      // LOGGING: Print ini penting untuk memastikan Dropdown kamu bekerja!
      // Nanti cek di console, pastikan koordinatnya berubah saat ganti wilayah.
      print("Requesting Weather for: $uri");

      final response = await http.get(uri);

      if (response.statusCode == 200) {
        return WeatherResponse.fromJson(jsonDecode(response.body));
      } else {
        throw Exception('Failed to load weather data: ${response.statusCode}');
      }
    } catch (e) {
      print("Service Error: $e"); // Print error agar mudah debugging
      throw Exception('Failed to load weather data');
    }
  }
}
