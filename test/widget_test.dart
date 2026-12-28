import 'package:flutter_test/flutter_test.dart';

import 'package:abizar_absensi/core/utils/api_error_mapper.dart';
import 'package:abizar_absensi/core/utils/date_helper.dart';
import 'package:abizar_absensi/data/models/attendance_models.dart';

void main() {
  test('DateHelper formats Indonesian dates and version comparisons', () {
    expect(DateHelper.formatShortDate('2026-12-28'), '28 Des 2026');
    expect(DateHelper.greetingFromServerTime('08:30'), 'Selamat Pagi');
    expect(DateHelper.greetingFromServerTime('13:15'), 'Selamat Siang');
    expect(DateHelper.isNewerVersion('1.1.0', '1.0.0'), isTrue);
    expect(DateHelper.isNewerVersion('1.0.0', '1.0.0'), isFalse);
  });

  test('ApiErrorMapper maps known error codes cleanly', () {
    final msg = ApiErrorMapper.mapMessage(
      code: 'OUT_OF_RADIUS',
      data: {'distanceMeters': 250, 'maxRadiusMeters': 100},
    );
    expect(msg, contains('250m'));
    expect(msg, contains('100m'));
  });

  test('AppConfigData parses API v2 /config payload', () {
    final cfg = AppConfigData.fromJson({
      'serverDate': '2026-12-28',
      'serverTime': '08:52',
      'developer': {
        'id': 'dev-1',
        'nama': 'Muhammad Rifqy Arrifai',
        'email': 'abirifqi0104@gmail.com',
        'noHp': '085723594965',
        'roleTitle': 'Lead Developer',
      },
      'settings': {
        'defaultWorkMode': 'HYBRID',
        'allowWfhWithoutQr': true,
        'requireGpsForWfo': false,
      },
      'monthlySummary': {
        'month': '2026-12',
        'monthLabel': 'Des 2026',
        'hariKerja': 20,
        'hadir': 16,
        'terlambat': 11,
      },
      'unreadNotificationsCount': 2,
    });

    expect(cfg.developer.nama, 'Muhammad Rifqy Arrifai');
    expect(cfg.settings.defaultWorkMode, 'HYBRID');
    expect(cfg.monthlySummary.hadir, 16);
    expect(cfg.unreadNotificationsCount, 2);
  });
}
