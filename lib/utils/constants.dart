import 'package:weather_app/models/region_model.dart';

class Constants {
  static const String baseUrl = 'https://weather.ewalabs.com/api/v1?';
  static const double defaultLat = -6.2088;
  static const double defaultLon = 106.8456;
  static const int requestTimeout = 15;

  // PERBAIKAN: Tambahkan 'static' di sini
  static final List<RegionModel> jakartaRegions = [
    RegionModel(name: 'Jakarta Pusat', latitude: -6.2088, longitude: 106.8456),
    RegionModel(name: 'Jakarta Utara', latitude: -6.1384, longitude: 106.8639),
    // Tes ganti Jakarta Selatan jadi koordinat Bandung
    RegionModel(name: 'Bandung', latitude: -6.9175, longitude: 107.6191),
    RegionModel(name: 'Jakarta Barat', latitude: -6.1683, longitude: 106.7588),
    RegionModel(name: 'Jakarta Timur', latitude: -6.2250, longitude: 106.9004),
  ];
}
