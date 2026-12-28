class ApiErrorMapper {
  static String mapMessage({
    required String? code,
    String? serverMessage,
    Map<String, dynamic>? data,
  }) {
    if (serverMessage != null && serverMessage.trim().isNotEmpty) {
      // Enhance specific codes with extra metadata when available
      switch (code) {
        case 'OUT_OF_RADIUS':
          final dist = data?['distanceMeters'];
          final maxRad = data?['maxRadiusMeters'];
          if (dist != null && maxRad != null) {
            return '$serverMessage (Jarak Anda: ${dist}m, maksimal: ${maxRad}m)';
          }
          return serverMessage;
        case 'QR_NOT_STARTED_YET':
          final validFrom = data?['validFrom'];
          if (validFrom != null) {
            return '$serverMessage (Mulai berlaku: $validFrom)';
          }
          return serverMessage;
        case 'QR_EXPIRED':
          final validUntil = data?['validUntil'];
          if (validUntil != null) {
            return '$serverMessage (Berakhir: $validUntil)';
          }
          return serverMessage;
        default:
          return serverMessage;
      }
    }

    switch (code) {
      case 'UNAUTHORIZED':
        return 'Sesi Anda telah berakhir. Silakan masuk kembali.';
      case 'ROLE_NOT_DEVELOPER':
        return 'Akun ini bukan akun Tim Developer ABIZAR DEV.';
      case 'ACCOUNT_INACTIVE':
        return 'Akun developer Anda sedang nonaktif. Silakan hubungi Admin.';
      case 'QR_INVALID':
        return 'QR Code tidak valid. Pastikan Anda memindai QR resmi ABIZAR-ABSEN.';
      case 'QR_INACTIVE':
        return 'Sesi QR Code sedang dinonaktifkan oleh Admin.';
      case 'QR_NOT_STARTED_YET':
        final validFrom = data?['validFrom'] ?? '';
        return 'Periode QR Code belum dimulai${validFrom.toString().isNotEmpty ? ' ($validFrom)' : ''}.';
      case 'QR_EXPIRED':
        final validUntil = data?['validUntil'] ?? '';
        return 'Masa berlaku QR Code sudah berakhir${validUntil.toString().isNotEmpty ? ' ($validUntil)' : ''}.';
      case 'QR_TOKEN_EXPIRED':
        return 'Token QR dinamis telah berganti. Silakan scan ulang QR Code.';
      case 'WORK_MODE_NOT_ALLOWED':
        return 'Mode kerja ini tidak diizinkan oleh pengaturan Admin saat ini.';
      case 'QR_REQUIRED_FOR_WFH':
        return 'Absensi WFH saat ini tetap mewajibkan scan QR Code.';
      case 'GPS_REQUIRED':
        return 'Lokasi GPS wajib diaktifkan untuk presensi WFO.';
      case 'OUT_OF_RADIUS':
        final dist = data?['distanceMeters'];
        final maxRad = data?['maxRadiusMeters'];
        if (dist != null && maxRad != null) {
          return 'Anda berada di luar radius studio (${dist}m dari maksimal ${maxRad}m).';
        }
        return 'Lokasi Anda berada di luar radius studio yang diizinkan.';
      case 'DEVICE_MISMATCH':
        return 'Akun Anda terkunci di perangkat lain. Hubungi Admin untuk Reset HP.';
      case 'ALREADY_CHECKED_IN_RECENTLY':
        return 'Anda baru saja melakukan scan. Tunggu beberapa saat sebelum mencoba lagi.';
      case 'ALREADY_CHECKED_OUT':
        return 'Presensi hari ini sudah tuntas (Masuk & Pulang sudah tercatat).';
      case 'NO_ASSIGNED_PROJECT':
      case 'FORBIDDEN_PROJECT':
        return 'Anda belum ditugaskan pada proyek ini.';
      default:
        return 'Terjadi kesalahan. Silakan coba beberapa saat lagi.';
    }
  }
}
