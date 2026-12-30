import 'package:geolocator/geolocator.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/theme/app_theme.dart';

/// Reusable Permission Priming Bottom Sheet shown before requesting
/// raw Android Camera & GPS system permissions for the first time.
class PermissionPrimingSheet extends StatelessWidget {
  static const String _primedPrefKey = 'has_seen_permission_priming_v1';

  const PermissionPrimingSheet({super.key});

  /// Checks if priming should be displayed before opening Scan QR.
  /// Returns `true` if user may proceed to Scan QR, or `false` if they tapped "Nanti Saja".
  static Future<bool> ensurePrimedBeforeScan(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    final alreadyPrimed = prefs.getBool(_primedPrefKey) ?? false;
    final locPerm = await Geolocator.checkPermission();
    final hasLocation = locPerm == LocationPermission.always ||
        locPerm == LocationPermission.whileInUse;

    if (alreadyPrimed && hasLocation) {
      return true;
    }

    if (!context.mounted) return false;
    final allow = await show(context);
    if (allow != true) return false;

    await prefs.setBool(_primedPrefKey, true);
    if (!hasLocation && locPerm != LocationPermission.deniedForever) {
      try {
        await Geolocator.requestPermission();
      } catch (_) {}
    }
    return true;
  }

  static Future<bool?> show(BuildContext context) {
    final isDark =
        MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppColors.darkCard : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const PermissionPrimingSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark =
        MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    final titleColor = isDark ? Colors.white : AppColors.navyStart;
    final subColor = isDark ? const Color(0xFF94A3B8) : const Color(0xFF475569);
    final tileBg = isDark
        ? Colors.white.withValues(alpha: 0.05)
        : AppColors.lightCanvas;
    final borderCol = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 14, 22, 22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark ? Colors.white24 : const Color(0xFFCBD5E1),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Izin Diperlukan untuk Presensi',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: titleColor,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'ABIZAR DEV memerlukan izin berikut agar proses presensi berjalan akurat:',
              style: TextStyle(
                fontSize: 13.5,
                height: 1.4,
                color: subColor,
              ),
            ),
            const SizedBox(height: 18),
            _PermissionRow(
              icon: Icons.camera_alt_rounded,
              iconColor: AppColors.electricBlue,
              title: 'Akses Kamera',
              description:
                  'Digunakan khusus untuk memindai QR Code presensi studio.',
              tileBg: tileBg,
              borderColor: borderCol,
              titleColor: titleColor,
              subColor: subColor,
            ),
            const SizedBox(height: 10),
            _PermissionRow(
              icon: Icons.location_on_rounded,
              iconColor: AppColors.tealAccent,
              title: 'Akses Lokasi (GPS)',
              description:
                  'Digunakan untuk validasi radius studio saat absensi WFO.',
              tileBg: tileBg,
              borderColor: borderCol,
              titleColor: titleColor,
              subColor: subColor,
            ),
            const SizedBox(height: 22),
            SizedBox(
              height: 50,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  gradient: const LinearGradient(
                    colors: [AppColors.electricBlue, AppColors.tealAccent],
                  ),
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => Navigator.pop(context, true),
                    child: const Center(
                      child: Text(
                        'Izinkan Akses',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 46,
              child: TextButton(
                onPressed: () => Navigator.pop(context, false),
                style: TextButton.styleFrom(
                  foregroundColor: subColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  'Nanti Saja',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PermissionRow extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String description;
  final Color tileBg;
  final Color borderColor;
  final Color titleColor;
  final Color subColor;

  const _PermissionRow({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.description,
    required this.tileBg,
    required this.borderColor,
    required this.titleColor,
    required this.subColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: tileBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: titleColor,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 1.38,
                    color: subColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
