class DateHelper {
  static const List<String> _shortMonths = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  static String formatShortDate(String? isoDate) {
    if (isoDate == null || isoDate.isEmpty) return '-';
    final parsed = DateTime.tryParse(isoDate);
    if (parsed == null) return isoDate;
    return '${parsed.day} ${_shortMonths[parsed.month - 1]} ${parsed.year}';
  }

  static String formatMonthLabel(DateTime date) {
    return '${_shortMonths[date.month - 1]} ${date.year}';
  }

  static String formatYearMonth(DateTime date) {
    final m = date.month.toString().padLeft(2, '0');
    return '${date.year}-$m';
  }

  static String formatIsoDate(DateTime date) {
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '${date.year}-$m-$d';
  }

  static String greetingFromServerTime(String? serverTime) {
    int hour = DateTime.now().hour;
    if (serverTime != null && serverTime.contains(':')) {
      final parsedHour = int.tryParse(serverTime.split(':').first);
      if (parsedHour != null) hour = parsedHour;
    }
    if (hour >= 4 && hour < 11) return 'Selamat Pagi';
    if (hour >= 11 && hour < 15) return 'Selamat Siang';
    if (hour >= 15 && hour < 18) return 'Selamat Sore';
    return 'Selamat Malam';
  }

  static String formatRelativeDueDate(String? dueDateStr) {
    if (dueDateStr == null || dueDateStr.isEmpty) return 'Tanpa tenggat';
    final parsed = DateTime.tryParse(dueDateStr);
    if (parsed == null) return dueDateStr;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(parsed.year, parsed.month, parsed.day);
    final diff = target.difference(today).inDays;

    if (diff == 0) return 'Hari ini';
    if (diff == 1) return 'Besok';
    if (diff == 2) return 'Lusa';
    if (diff == -1) return 'Kemarin';
    if (diff < -1 && diff >= -7) return '${diff.abs()} hari lalu';
    if (diff > 2 && diff <= 7) return 'Minggu depan';
    return formatShortDate(dueDateStr);
  }

  static String formatDurationMinutes(int minutes) {
    if (minutes <= 0) return '-';
    final h = minutes ~/ 60;
    final m = minutes % 60;
    if (h == 0) return '${m}m';
    if (m == 0) return '${h}j';
    return '${h}j ${m}m';
  }

  static bool isNewerVersion(String latest, String current) {
    final lParts =
        latest.split('.').map((e) => int.tryParse(e) ?? 0).toList();
    final cParts =
        current.split('.').map((e) => int.tryParse(e) ?? 0).toList();
    final maxLen =
        lParts.length > cParts.length ? lParts.length : cParts.length;
    for (int i = 0; i < maxLen; i++) {
      final l = i < lParts.length ? lParts[i] : 0;
      final c = i < cParts.length ? cParts[i] : 0;
      if (l > c) return true;
      if (l < c) return false;
    }
    return false;
  }
}
