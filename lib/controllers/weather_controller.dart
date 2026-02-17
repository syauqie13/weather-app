import 'package:get/get.dart';
import 'package:weather_app/models/weather_response.dart';
import 'package:weather_app/services/weather_service.dart';

// [BARU] Import model region dan data constants yang berisi list 'jakartaRegions'
import 'package:weather_app/models/region_model.dart';
import 'package:weather_app/utils/constants.dart';

class WeatherController extends GetxController {
  final WeatherService _weatherService = WeatherService();

  // State Existing
  final isLoading = false.obs;
  final weather = Rxn<WeatherResponse>();
  final error = ''.obs;

  // [BARU] State untuk menyimpan wilayah yang sedang dipilih
  // Default kita ambil index ke-0 (Jakarta Pusat) dari list jakartaRegions
  var selectedRegion = Constants.jakartaRegions[0].obs;

  @override
  void onInit() {
    super.onInit();
    // [UPDATE] Saat aplikasi mulai, panggil cuaca berdasarkan koordinat default region
    getWeather(
      lat: selectedRegion.value.latitude,
      lon: selectedRegion.value.longitude,
    );
  }

  // [BARU] Fungsi ini dipanggil saat User memilih item di Dropdown
  void changeRegion(RegionModel newRegion) {
    // 1. Update text di dropdown
    selectedRegion.value = newRegion;

    // 2. Refresh data cuaca dengan koordinat baru
    getWeather(lat: newRegion.latitude, lon: newRegion.longitude);
  }

  // Fungsi getWeather tetap sama, hanya parameternya nanti diisi oleh changeRegion
  Future<void> getWeather({double? lat, double? lon}) async {
    try {
      isLoading.value = true;
      error.value = '';

      final response = await _weatherService.getWeather(lat: lat, lon: lon);
      weather.value = response;
    } catch (e) {
      error.value = e.toString();
      // Optional: Print error ke console agar mudah debug
      print("Error fetching weather: $e");
    } finally {
      isLoading.value = false;
    }
  }
}
