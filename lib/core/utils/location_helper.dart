import 'package:geolocator/geolocator.dart';

class LocationResult {
  final double? lat;
  final double? lng;
  final bool isMocked;
  final String? error;

  const LocationResult({
    this.lat,
    this.lng,
    this.isMocked = false,
    this.error,
  });

  bool get hasLocation => lat != null && lng != null && !isMocked;
}

class LocationHelper {
  static Future<LocationResult> getCurrentLocation({
    required bool requiredForRequest,
  }) async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (requiredForRequest) {
          return const LocationResult(
            error:
                'Layanan GPS tidak aktif. Mohon nyalakan GPS terlebih dahulu untuk absen WFO.',
          );
        }
        return const LocationResult();
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          if (requiredForRequest) {
            return const LocationResult(
              error:
                  'Izin lokasi ditolak. Mohon izinkan akses lokasi untuk validasi radius studio.',
            );
          }
          return const LocationResult();
        }
      }

      if (permission == LocationPermission.deniedForever) {
        if (requiredForRequest) {
          return const LocationResult(
            error:
                'Izin lokasi ditolak permanen. Buka Pengaturan aplikasi untuk mengaktifkan lokasi.',
          );
        }
        return const LocationResult();
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 12),
        ),
      );

      // Security check: reject Fake GPS / Mock Location apps
      if (pos.isMocked) {
        return const LocationResult(
          isMocked: true,
          error:
              'Terdeteksi lokasi palsu (Fake GPS / Mock Location). Mohon nonaktifkan aplikasi lokasi palsu untuk melakukan presensi.',
        );
      }

      return LocationResult(lat: pos.latitude, lng: pos.longitude);
    } catch (_) {
      if (requiredForRequest) {
        return const LocationResult(
          error:
              'Gagal mendapatkan titik GPS. Pastikan sinyal GPS stabil dan coba lagi.',
        );
      }
      return const LocationResult();
    }
  }
}
