import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:weather_app/controllers/weather_controller.dart';
import 'package:weather_app/utils/constants.dart';
import 'package:weather_app/utils/app_colors.dart'; // Pastikan import ini ada

class RegionSelector extends GetView<WeatherController> {
  const RegionSelector({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 60, // Sedikit dipertinggi agar bayangan/padding muat
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
        ), // Padding kiri-kanan list utama
        scrollDirection: Axis.horizontal,
        itemCount: Constants.jakartaRegions.length,
        separatorBuilder:
            (context, index) => const SizedBox(width: 8), // Jarak antar chip
        itemBuilder: (context, index) {
          final region = Constants.jakartaRegions[index];

          return Obx(() {
            final isSelected = controller.selectedRegion.value == region;

            return FilterChip(
              // Logika Label: Hapus "Jakarta " agar lebih pendek
              label: Text(region.name.replaceFirst('Jakarta ', '')),

              // Logika Selection
              selected: isSelected,
              onSelected: (_) => controller.changeRegion(region),

              // --- GAYA TAMPILAN (Sesuai Request) ---
              backgroundColor: AppColors.divider,
              // Menggunakan withOpacity/withValues agar transparan
              selectedColor: AppColors.primary.withOpacity(0.2),
              checkmarkColor: AppColors.primary,

              // Style Text
              labelStyle: TextStyle(
                color: isSelected ? AppColors.primary : AppColors.textSecondary,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),

              // Style Border/Shape
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(
                  color: isSelected ? AppColors.primary : Colors.transparent,
                  width: 1.0,
                ),
              ),

              // Menghilangkan border default FilterChip saat tidak dipilih agar lebih bersih
            );
          });
        },
      ),
    );
  }
}
