import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:weather_app/controllers/weather_controller.dart';
import 'package:weather_app/utils/app_colors.dart';
import 'package:weather_app/widgets/daily_forecast_list.dart';
import 'package:weather_app/widgets/hourly_forecast_list.dart';
import 'package:weather_app/widgets/region_selector.dart';
import 'package:weather_app/widgets/weather_header.dart';
import 'package:weather_app/widgets/weather_info_card.dart';

// [BARU] Import Model dan Constants untuk data wilayah

class HomeView extends StatelessWidget {
  HomeView({super.key});

  final WeatherController controller = Get.put(WeatherController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Obx(() {
          // 1. Loading State
          if (controller.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }

          // 2. Data Check
          final weather = controller.weather.value;
          if (weather == null || weather.data == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('No data'),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: () => controller.onInit(), // Coba load ulang
                    child: const Text("Refresh"),
                  ),
                ],
              ),
            );
          }

          final location = weather.data!.location!;
          final forecasts = weather.data!.forecast;
          final current = forecasts.first;

          // 3. Main UI
          return RefreshIndicator(
            // [UPDATE] onRefresh sekarang dinamis sesuai wilayah yang dipilih
            onRefresh: () async {
              final region = controller.selectedRegion.value;
              await controller.getWeather(
                lat: region.latitude,
                lon: region.longitude,
              );
            },
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Pilihan Wilayah
                  const RegionSelector(),

                  // ============================================
                  const SizedBox(height: 24),

                  /// HEADER
                  WeatherHeader(
                    // location.city biasanya dari API, tapi kita sudah set context wilayah di dropdown
                    location: location,
                    date: _formatDate(current.localDatetime!.toString()),
                    temperature: current.temperature!,
                    weather: current.weather!,
                  ),

                  const SizedBox(height: 24),

                  /// INFO CARD
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      WeatherInfoCard(
                        title: 'Humidity',
                        value: '${current.humidity}%',
                        icon: Icons.water_drop,
                      ),
                      WeatherInfoCard(
                        title: 'Wind',
                        value: '${current.windSpeed} km/h',
                        icon: Icons.air,
                      ),
                      WeatherInfoCard(
                        title: 'Direction',
                        value: current.windDirection!,
                        icon: Icons.explore,
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  /// FORECAST PER JAM
                  const Text(
                    'Forecast Per Jam',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),

                  HourlyForecastList(
                    data:
                        forecasts.take(6).map((e) {
                          return {
                            'time': _formatHour(e.localDatetime.toString()),
                            'temp': e.temperature!,
                            'icon': _mapWeatherIcon(e.weather),
                          };
                        }).toList(),
                  ),

                  const SizedBox(height: 24),

                  /// FORECAST HARIAN
                  const Text(
                    'Forecast Harian',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),

                  DailyForecastList(data: _buildDailyForecast(forecasts)),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}

// --- HELPER FUNCTIONS ---

String _formatHour(String dateTime) {
  final dt = DateTime.parse(dateTime);
  return '${dt.hour.toString().padLeft(2, '0')}:00';
}

String _formatDate(String dateTime) {
  final dt = DateTime.parse(dateTime);
  return '${dt.day} Feb ${dt.year}';
}

IconData _mapWeatherIcon(String? weather) {
  // Pastikan string ini cocok dengan return API kamu (case sensitive atau tidak)
  final w = weather?.toLowerCase() ?? '';

  if (w.contains('cerah') && !w.contains('berawan')) return Icons.wb_sunny;
  if (w.contains('berawan')) return Icons.wb_cloudy;
  if (w.contains('hujan')) return Icons.umbrella;
  if (w.contains('petir')) return Icons.thunderstorm;

  return Icons.cloud;
}

List<Map<String, dynamic>> _buildDailyForecast(List forecasts) {
  final Map<String, List> grouped = {};

  for (var item in forecasts) {
    final dt = item.localDatetime!;
    final dateKey =
        '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';

    grouped.putIfAbsent(dateKey, () => []).add(item);
  }

  return grouped.entries.map((entry) {
    final temps = entry.value.map((e) => e.temperature!).toList();

    return {
      'day': _formatDay(entry.value.first.localDatetime!),
      'weather': entry.value.first.weather,
      // Menggunakan cast num agar aman jika API return int/double
      'max': temps.reduce((a, b) => (a as num) > (b as num) ? a : b),
      'min': temps.reduce((a, b) => (a as num) < (b as num) ? a : b),
    };
  }).toList();
}

String _formatDay(DateTime dt) {
  const days = ['Min', 'Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab'];
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  return '${days[dt.weekday % 7]}, ${dt.day} ${months[dt.month - 1]}';
}
