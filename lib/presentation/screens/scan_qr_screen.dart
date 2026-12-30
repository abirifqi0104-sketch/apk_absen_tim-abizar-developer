import 'package:geolocator/geolocator.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../data/services/attendance_api_service.dart';
import '../../providers/app_provider.dart';

class ScanQrScreen extends StatefulWidget {
  const ScanQrScreen({super.key});

  @override
  State<ScanQrScreen> createState() => _ScanQrScreenState();
}

class _ScanQrScreenState extends State<ScanQrScreen> {
  static const _officialQrPrefix = 'ABIZAR-ABSEN|v1|';

  final MobileScannerController _scannerController = MobileScannerController(
    detectionSpeed: DetectionSpeed.normal,
    formats: const [BarcodeFormat.qrCode],
  );

  bool _isProcessing = false;
  bool _torchOn = false;
  DateTime? _lastDetectedAt;

  @override
  void dispose() {
    _scannerController.dispose();
    super.dispose();
  }

  Future<void> _resumeScanner() async {
    try {
      await _scannerController.start();
    } catch (_) {}
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_isProcessing) return;

    final now = DateTime.now();
    if (_lastDetectedAt != null &&
        now.difference(_lastDetectedAt!).inSeconds < 3) {
      return;
    }

    final rawValue = capture.barcodes
        .map((b) => b.rawValue)
        .firstWhere((v) => v != null && v.trim().isNotEmpty, orElse: () => null);
    if (rawValue == null) return;

    final payload = rawValue.trim();
    _isProcessing = true;
    _lastDetectedAt = now;

    // Pause camera while validating/processing to prevent duplicate frames
    try {
      await _scannerController.stop();
    } catch (_) {}

    if (!mounted) return;

    // Client-side pre-validation to avoid hitting API on unrelated QR codes
    if (!payload.startsWith(_officialQrPrefix)) {
      await _showErrorDialog(
        'QR Code bukan QR presensi resmi ABIZAR DEV. Pastikan Anda memindai QR absensi yang benar.',
      );
      if (mounted) {
        _isProcessing = false;
        await _resumeScanner();
      }
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(
        child: Card(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(color: AppColors.primary),
                SizedBox(height: 14),
                Text(
                  'Memproses presensi QR...',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    try {
      final result = await context
          .read<AppProvider>()
          .submitQrScan(qrPayload: payload);

      if (!mounted) return;
      Navigator.of(context, rootNavigator: true).pop(); // close loading

      await showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: const BoxDecoration(
                  color: AppColors.hadirBg,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle_rounded,
                  color: AppColors.hadirFg,
                  size: 36,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                result.type == 'CHECK_OUT'
                    ? 'Absen Pulang Berhasil'
                    : 'Absen Masuk Berhasil',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                result.message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13.5,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          actions: [
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Selesai'),
              ),
            ),
          ],
        ),
      );

      if (mounted && Navigator.canPop(context)) {
        Navigator.pop(context);
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      Navigator.of(context, rootNavigator: true).pop(); // close loading
      if (e.isUnauthorized) {
        // Session expired -> AuthGate will redirect cleanly
        if (Navigator.canPop(context)) Navigator.pop(context);
        return;
      }
      await _showErrorDialog(e.message);
      if (mounted) {
        _isProcessing = false;
        await _resumeScanner();
      }
    } catch (_) {
      if (!mounted) return;
      Navigator.of(context, rootNavigator: true).pop();
      await _showErrorDialog(
        'Gagal memproses QR Code. Periksa koneksi internet Anda dan coba lagi.',
      );
      if (mounted) {
        _isProcessing = false;
        await _resumeScanner();
      }
    }
  }

  Future<void> _showErrorDialog(String message) {
    return showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 58,
              height: 58,
              decoration: const BoxDecoration(
                color: AppColors.dangerBg,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.error_outline_rounded,
                color: AppColors.dangerFg,
                size: 34,
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Presensi Gagal',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13.5,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Scan Ulang'),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final workMode = context.select<AppProvider, String>(
      (p) => p.selectedWorkMode,
    );

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textPrimary,
        centerTitle: false,
        title: const Text(
          'Scan QR - Presensi',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            letterSpacing: 0,
          ),
        ),
        actions: [
          Center(
            child: Container(
              margin: const EdgeInsets.only(right: 4),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.hariKerjaBg,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                workMode,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Senter',
            onPressed: () async {
              try {
                await _scannerController.toggleTorch();
                if (mounted) {
                  setState(() => _torchOn = !_torchOn);
                }
              } catch (_) {}
            },
            icon: Icon(
              _torchOn ? Icons.flash_on_rounded : Icons.flash_off_rounded,
              color: _torchOn ? AppColors.primary : AppColors.textPrimary,
            ),
          ),
        ],
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          MobileScanner(
            controller: _scannerController,
            onDetect: _onDetect,
            errorBuilder: (context, error) {
              return Container(
                color: Colors.black,
                padding: const EdgeInsets.all(28),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.no_photography_outlined,
                        color: Colors.white70,
                        size: 56,
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'Kamera Tidak Dapat Diakses',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Mohon izinkan akses kamera pada Pengaturan aplikasi untuk memindai QR Code presensi.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton.icon(
                        onPressed: () => Geolocator.openAppSettings(),
                        icon: const Icon(Icons.settings_outlined),
                        label: const Text('Buka Pengaturan'),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          // Subtle scan area guide
          IgnorePointer(
            child: Center(
              child: Container(
                width: 240,
                height: 240,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.75),
                    width: 2.5,
                  ),
                ),
              ),
            ),
          ),
          // Bottom dark translucent pill matching screenshot
          Positioned(
            left: 0,
            right: 0,
            bottom: 34,
            child: Center(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 22, vertical: 13),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.62),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text(
                  'Arahkan kamera ke QR Code',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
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
