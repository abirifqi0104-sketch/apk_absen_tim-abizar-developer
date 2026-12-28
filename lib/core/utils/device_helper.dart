import 'dart:io';
import 'dart:math';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class DeviceIdentity {
  final String deviceId;
  final String deviceName;

  const DeviceIdentity({
    required this.deviceId,
    required this.deviceName,
  });
}

class DeviceHelper {
  static const _storageKey = 'abizar_bound_device_id';
  static const _storage = FlutterSecureStorage();
  static DeviceIdentity? _cached;

  static Future<DeviceIdentity> getDeviceIdentity() async {
    if (_cached != null) return _cached!;

    String? deviceId = await _storage.read(key: _storageKey);
    if (deviceId == null || deviceId.isEmpty) {
      deviceId = _generateStableId();
      await _storage.write(key: _storageKey, value: deviceId);
    }

    String deviceName = 'Android Device';
    try {
      final deviceInfo = DeviceInfoPlugin();
      if (Platform.isAndroid) {
        final android = await deviceInfo.androidInfo;
        final brand = android.brand.trim();
        final model = android.model.trim();
        if (brand.isNotEmpty && model.isNotEmpty) {
          final capBrand =
              brand[0].toUpperCase() + brand.substring(1).toLowerCase();
          deviceName = model.toLowerCase().startsWith(brand.toLowerCase())
              ? model
              : '$capBrand $model';
        } else if (model.isNotEmpty) {
          deviceName = model;
        }
      }
    } catch (_) {
      // Fallback to default deviceName
    }

    _cached = DeviceIdentity(deviceId: deviceId, deviceName: deviceName);
    return _cached!;
  }

  static String _generateStableId() {
    final rand = Random.secure();
    const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
    final seg1 =
        List.generate(8, (_) => chars[rand.nextInt(chars.length)]).join();
    final seg2 =
        List.generate(8, (_) => chars[rand.nextInt(chars.length)]).join();
    final ts = DateTime.now().millisecondsSinceEpoch.toRadixString(36);
    return 'android-$ts-$seg1-$seg2';
  }
}
