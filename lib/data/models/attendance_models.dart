class DeveloperModel {
  final String id;
  final String nama;
  final String email;
  final String noHp;
  final String roleTitle;
  final String avatarUrl;
  final String portfolioUrl;
  final String boundDeviceId;
  final String boundDeviceName;

  const DeveloperModel({
    required this.id,
    required this.nama,
    required this.email,
    required this.noHp,
    required this.roleTitle,
    required this.avatarUrl,
    required this.portfolioUrl,
    required this.boundDeviceId,
    required this.boundDeviceName,
  });

  factory DeveloperModel.fromJson(Map<String, dynamic> json) {
    return DeveloperModel(
      id: (json['id'] ?? '').toString(),
      nama: (json['nama'] ?? 'Tim Developer').toString(),
      email: (json['email'] ?? '-').toString(),
      noHp: (json['noHp'] ?? '-').toString(),
      roleTitle: (json['roleTitle'] ?? 'Developer').toString(),
      avatarUrl: (json['avatarUrl'] ?? '').toString(),
      portfolioUrl: (json['portfolioUrl'] ?? '').toString(),
      boundDeviceId: (json['boundDeviceId'] ?? '').toString(),
      boundDeviceName: (json['boundDeviceName'] ?? '').toString(),
    );
  }
}

class AttendanceSettingsModel {
  final String defaultWorkMode; // WFO | WFH | HYBRID
  final bool allowWfhWithoutQr;
  final String workStartTime;
  final String workEndTime;
  final int lateToleranceMinutes;
  final String timezone;
  final bool requireGpsForWfo;
  final String officeName;
  final double? officeLat;
  final double? officeLng;
  final int officeRadiusMeters;
  final bool enforceDeviceBinding;
  final String apkDownloadUrl;
  final String apkVersion;
  final String apkReleaseNotes;

  const AttendanceSettingsModel({
    required this.defaultWorkMode,
    required this.allowWfhWithoutQr,
    required this.workStartTime,
    required this.workEndTime,
    required this.lateToleranceMinutes,
    required this.timezone,
    required this.requireGpsForWfo,
    required this.officeName,
    required this.officeLat,
    required this.officeLng,
    required this.officeRadiusMeters,
    required this.enforceDeviceBinding,
    required this.apkDownloadUrl,
    required this.apkVersion,
    required this.apkReleaseNotes,
  });

  factory AttendanceSettingsModel.fromJson(Map<String, dynamic> json) {
    return AttendanceSettingsModel(
      defaultWorkMode:
          (json['defaultWorkMode'] ?? 'HYBRID').toString().toUpperCase(),
      allowWfhWithoutQr: json['allowWfhWithoutQr'] == true,
      workStartTime: (json['workStartTime'] ?? '09:00').toString(),
      workEndTime: (json['workEndTime'] ?? '17:00').toString(),
      lateToleranceMinutes: _asInt(json['lateToleranceMinutes'], 15),
      timezone: (json['timezone'] ?? 'Asia/Jakarta').toString(),
      requireGpsForWfo: json['requireGpsForWfo'] == true,
      officeName: (json['officeName'] ?? 'Studio ABIZAR DEV').toString(),
      officeLat: _asDouble(json['officeLat']),
      officeLng: _asDouble(json['officeLng']),
      officeRadiusMeters: _asInt(json['officeRadiusMeters'], 100),
      enforceDeviceBinding: json['enforceDeviceBinding'] == true,
      apkDownloadUrl: (json['apkDownloadUrl'] ?? '').toString(),
      apkVersion: (json['apkVersion'] ?? '1.0.0').toString(),
      apkReleaseNotes: (json['apkReleaseNotes'] ?? '').toString(),
    );
  }
}

class ActiveSessionModel {
  final String id;
  final String label;
  final String periodType;
  final String workMode;
  final String validFrom;
  final String validUntil;
  final bool isDynamic;

  const ActiveSessionModel({
    required this.id,
    required this.label,
    required this.periodType,
    required this.workMode,
    required this.validFrom,
    required this.validUntil,
    required this.isDynamic,
  });

  factory ActiveSessionModel.fromJson(Map<String, dynamic> json) {
    return ActiveSessionModel(
      id: (json['id'] ?? '').toString(),
      label: (json['label'] ?? '').toString(),
      periodType: (json['periodType'] ?? '').toString(),
      workMode: (json['workMode'] ?? 'HYBRID').toString(),
      validFrom: (json['validFrom'] ?? '').toString(),
      validUntil: (json['validUntil'] ?? '').toString(),
      isDynamic: json['isDynamic'] == true,
    );
  }
}

class MonthlySummaryModel {
  final String month;
  final String monthLabel;
  final int hariKerja;
  final int hadir;
  final int totalMasuk;
  final int tepatWaktu;
  final int terlambat;
  final int izin;
  final int sakit;
  final int dinasLuar;
  final int totalWfo;
  final int totalWfh;
  final int totalWorkMinutes;

  const MonthlySummaryModel({
    required this.month,
    required this.monthLabel,
    required this.hariKerja,
    required this.hadir,
    required this.totalMasuk,
    required this.tepatWaktu,
    required this.terlambat,
    required this.izin,
    required this.sakit,
    required this.dinasLuar,
    required this.totalWfo,
    required this.totalWfh,
    required this.totalWorkMinutes,
  });

  factory MonthlySummaryModel.fromJson(Map<String, dynamic> json) {
    return MonthlySummaryModel(
      month: (json['month'] ?? '').toString(),
      monthLabel: (json['monthLabel'] ?? '').toString(),
      hariKerja: _asInt(json['hariKerja']),
      hadir: _asInt(json['hadir']),
      totalMasuk: _asInt(json['totalMasuk']),
      tepatWaktu: _asInt(json['tepatWaktu']),
      terlambat: _asInt(json['terlambat']),
      izin: _asInt(json['izin']),
      sakit: _asInt(json['sakit']),
      dinasLuar: _asInt(json['dinasLuar']),
      totalWfo: _asInt(json['totalWfo']),
      totalWfh: _asInt(json['totalWfh']),
      totalWorkMinutes: _asInt(json['totalWorkMinutes']),
    );
  }
}

class AttendanceLogModel {
  final String id;
  final String attendanceDate;
  final String workMode;
  final String? checkInTimeHm;
  final String? checkOutTimeHm;
  final String status;
  final int lateMinutes;
  final int workDurationMinutes;
  final String notes;
  final int? checkInDistanceMeters;

  const AttendanceLogModel({
    required this.id,
    required this.attendanceDate,
    required this.workMode,
    required this.checkInTimeHm,
    required this.checkOutTimeHm,
    required this.status,
    required this.lateMinutes,
    required this.workDurationMinutes,
    required this.notes,
    this.checkInDistanceMeters,
  });

  factory AttendanceLogModel.fromJson(Map<String, dynamic> json) {
    return AttendanceLogModel(
      id: (json['id'] ?? '').toString(),
      attendanceDate: (json['attendanceDate'] ?? '').toString(),
      workMode: (json['workMode'] ?? 'WFO').toString().toUpperCase(),
      checkInTimeHm: json['checkInTimeHm']?.toString(),
      checkOutTimeHm: json['checkOutTimeHm']?.toString(),
      status: (json['status'] ?? 'TEPAT_WAKTU').toString().toUpperCase(),
      lateMinutes: _asInt(json['lateMinutes']),
      workDurationMinutes: _asInt(json['workDurationMinutes']),
      notes: (json['notes'] ?? '').toString(),
      checkInDistanceMeters: json['checkInDistanceMeters'] != null
          ? _asInt(json['checkInDistanceMeters'])
          : null,
    );
  }
}

class AppConfigData {
  final String serverDate;
  final String serverTime;
  final String serverTimestamp;
  final DeveloperModel developer;
  final AttendanceSettingsModel settings;
  final ActiveSessionModel? activeSession;
  final String todayStatus;
  final AttendanceLogModel? todayLog;
  final MonthlySummaryModel monthlySummary;
  final int activeTaskCount;
  final int unreadNotificationsCount;

  const AppConfigData({
    required this.serverDate,
    required this.serverTime,
    required this.serverTimestamp,
    required this.developer,
    required this.settings,
    required this.activeSession,
    required this.todayStatus,
    required this.todayLog,
    required this.monthlySummary,
    required this.activeTaskCount,
    required this.unreadNotificationsCount,
  });

  factory AppConfigData.fromJson(Map<String, dynamic> json) {
    return AppConfigData(
      serverDate: (json['serverDate'] ?? '').toString(),
      serverTime: (json['serverTime'] ?? '').toString(),
      serverTimestamp: (json['serverTimestamp'] ?? '').toString(),
      developer: DeveloperModel.fromJson(
        (json['developer'] as Map<String, dynamic>?) ?? const {},
      ),
      settings: AttendanceSettingsModel.fromJson(
        (json['settings'] as Map<String, dynamic>?) ?? const {},
      ),
      activeSession: json['activeSession'] is Map<String, dynamic>
          ? ActiveSessionModel.fromJson(
              json['activeSession'] as Map<String, dynamic>,
            )
          : null,
      todayStatus: (json['todayStatus'] ?? 'NOT_CHECKED_IN').toString(),
      todayLog: json['todayLog'] is Map<String, dynamic>
          ? AttendanceLogModel.fromJson(
              json['todayLog'] as Map<String, dynamic>,
            )
          : null,
      monthlySummary: MonthlySummaryModel.fromJson(
        (json['monthlySummary'] as Map<String, dynamic>?) ?? const {},
      ),
      activeTaskCount: _asInt(json['activeTaskCount']),
      unreadNotificationsCount: _asInt(json['unreadNotificationsCount']),
    );
  }
}

class CalendarData {
  final String month;
  final String monthLabel;
  final String startDate;
  final String endDate;
  final String todayDate;
  final MonthlySummaryModel summary;
  final Map<String, AttendanceLogModel> days;
  final AttendanceLogModel? todayLog;

  const CalendarData({
    required this.month,
    required this.monthLabel,
    required this.startDate,
    required this.endDate,
    required this.todayDate,
    required this.summary,
    required this.days,
    required this.todayLog,
  });

  factory CalendarData.fromJson(Map<String, dynamic> json) {
    final rawDays = (json['days'] as Map<String, dynamic>?) ?? const {};
    final parsedDays = <String, AttendanceLogModel>{};
    rawDays.forEach((key, value) {
      if (value is Map<String, dynamic>) {
        parsedDays[key] = AttendanceLogModel.fromJson(value);
      }
    });

    return CalendarData(
      month: (json['month'] ?? '').toString(),
      monthLabel: (json['monthLabel'] ?? '').toString(),
      startDate: (json['startDate'] ?? '').toString(),
      endDate: (json['endDate'] ?? '').toString(),
      todayDate: (json['todayDate'] ?? '').toString(),
      summary: MonthlySummaryModel.fromJson(
        (json['summary'] as Map<String, dynamic>?) ?? const {},
      ),
      days: parsedDays,
      todayLog: json['todayLog'] is Map<String, dynamic>
          ? AttendanceLogModel.fromJson(
              json['todayLog'] as Map<String, dynamic>,
            )
          : null,
    );
  }
}

class ScanResultData {
  final String code;
  final String message;
  final String type; // CHECK_IN | CHECK_OUT
  final AttendanceLogModel? log;

  const ScanResultData({
    required this.code,
    required this.message,
    required this.type,
    required this.log,
  });
}

int _asInt(dynamic value, [int fallback = 0]) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value) ?? fallback;
  return fallback;
}

double? _asDouble(dynamic value) {
  if (value is double) return value;
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value);
  return null;
}
