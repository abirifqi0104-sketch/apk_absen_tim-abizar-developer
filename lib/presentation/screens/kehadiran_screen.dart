import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/date_helper.dart';
import '../../data/models/attendance_models.dart';
import '../../providers/app_provider.dart';
import '../widgets/shimmer_widgets.dart';

class KehadiranScreen extends StatelessWidget {
  const KehadiranScreen({super.key});

  static const _weekDays = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();

    if (provider.isLoadingCalendar && provider.calendar == null) {
      return const KehadiranShimmer();
    }

    if (provider.calendar == null && provider.calendarError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.cloud_off_rounded,
                size: 48,
                color: AppColors.textMuted,
              ),
              const SizedBox(height: 12),
              Text(
                provider.calendarError!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () => provider.loadCalendar(provider.focusedMonth),
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    final cal = provider.calendar;
    final focused = provider.focusedMonth;
    final monthLabel = cal?.monthLabel.isNotEmpty == true
        ? cal!.monthLabel
        : DateHelper.formatMonthLabel(focused);

    final todayIso = cal?.todayDate.isNotEmpty == true
        ? cal!.todayDate
        : DateHelper.formatIsoDate(DateTime.now());
    final selectedIso = provider.selectedDateIso ?? todayIso;
    final selectedLog = cal?.days[selectedIso] ??
        (selectedIso == todayIso ? cal?.todayLog : null);
    final isTodaySelected = selectedIso == todayIso;

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () => provider.loadCalendar(focused),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 110),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Month Switcher Card
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 16,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Row(
                children: [
                  IconButton(
                    onPressed: provider.isLoadingCalendar
                        ? null
                        : () => provider.changeCalendarMonth(-1),
                    icon: const Icon(Icons.chevron_left_rounded, size: 26),
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        Text(
                          monthLabel,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'Kalender Kehadiran',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: provider.isLoadingCalendar
                        ? null
                        : () => provider.changeCalendarMonth(1),
                    icon: const Icon(Icons.chevron_right_rounded, size: 26),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Monthly Calendar Grid Card
            Container(
              padding: const EdgeInsets.fromLTRB(14, 18, 14, 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 16,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    children: _weekDays
                        .map(
                          (d) => Expanded(
                            child: Center(
                              child: Text(
                                d,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 14),
                  _buildCalendarGrid(
                    focused: focused,
                    daysMap: cal?.days ?? const {},
                    todayIso: todayIso,
                    selectedIso: selectedIso,
                    onSelect: provider.selectCalendarDate,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),

            // Section Header: Daftar Hadir Hari Ini + date
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  isTodaySelected ? 'Daftar Hadir Hari Ini' : 'Detail Kehadiran',
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  DateHelper.formatShortDate(selectedIso),
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Selected Day Attendance Card
            if (selectedLog == null)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.035),
                      blurRadius: 14,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Text(
                  isTodaySelected
                      ? 'Belum ada presensi hari ini'
                      : 'Tidak ada data presensi pada tanggal ini',
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                ),
              )
            else
              _AttendanceLogCard(log: selectedLog),
          ],
        ),
      ),
    );
  }

  Widget _buildCalendarGrid({
    required DateTime focused,
    required Map<String, AttendanceLogModel> daysMap,
    required String todayIso,
    required String selectedIso,
    required ValueChanged<String> onSelect,
  }) {
    final firstDay = DateTime(focused.year, focused.month, 1);
    final daysInMonth = DateTime(focused.year, focused.month + 1, 0).day;
    // DateTime.weekday: Monday=1 .. Sunday=7
    final leadingBlanks = firstDay.weekday - 1;
    final totalCells = leadingBlanks + daysInMonth;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: totalCells,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        mainAxisSpacing: 8,
        crossAxisSpacing: 6,
        childAspectRatio: 0.92,
      ),
      itemBuilder: (context, index) {
        if (index < leadingBlanks) {
          return const SizedBox.shrink();
        }
        final dayNum = index - leadingBlanks + 1;
        final date = DateTime(focused.year, focused.month, dayNum);
        final iso = DateHelper.formatIsoDate(date);
        final log = daysMap[iso];
        final isToday = iso == todayIso;
        final isSelected = iso == selectedIso;

        Color bgColor = Colors.white;
        Color textColor = AppColors.textPrimary;
        Border? border = Border.all(color: AppColors.border);

        if (log != null) {
          switch (log.status) {
            case 'TEPAT_WAKTU':
            case 'TERLAMBAT':
              bgColor = AppColors.calendarHadir;
              textColor = Colors.white;
              border = null;
              break;
            case 'IZIN':
              bgColor = AppColors.izinBg;
              textColor = AppColors.izinFg;
              border = Border.all(color: AppColors.izinFg.withValues(alpha: 0.3));
              break;
            case 'SAKIT':
              bgColor = AppColors.sakitBg;
              textColor = AppColors.sakitFg;
              border = Border.all(color: AppColors.sakitFg.withValues(alpha: 0.3));
              break;
            case 'DINAS_LUAR':
              bgColor = AppColors.dinasLuarBg;
              textColor = AppColors.dinasLuarFg;
              border = Border.all(
                color: AppColors.dinasLuarFg.withValues(alpha: 0.3),
              );
              break;
          }
        } else if (isToday) {
          bgColor = AppColors.calendarTodayBg;
          textColor = AppColors.calendarTodayFg;
          border = null;
        }

        if (isSelected) {
          border = Border.all(color: AppColors.primary, width: 2);
        }

        return GestureDetector(
          onTap: () => onSelect(iso),
          child: Container(
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(11),
              border: border,
            ),
            child: Center(
              child: Text(
                '$dayNum',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: textColor,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _AttendanceLogCard extends StatelessWidget {
  final AttendanceLogModel log;

  const _AttendanceLogCard({required this.log});

  (String, Color, Color) _statusStyle(String status, int lateMinutes) {
    switch (status) {
      case 'TEPAT_WAKTU':
        return ('Tepat Waktu', AppColors.hadirBg, AppColors.hadirFg);
      case 'TERLAMBAT':
        final suffix = lateMinutes > 0 ? ' +${lateMinutes}m' : '';
        return ('Terlambat$suffix', AppColors.terlambatBg, AppColors.terlambatFg);
      case 'IZIN':
        return ('Izin', AppColors.izinBg, AppColors.izinFg);
      case 'SAKIT':
        return ('Sakit', AppColors.sakitBg, AppColors.sakitFg);
      case 'DINAS_LUAR':
        return ('Dinas Luar', AppColors.dinasLuarBg, AppColors.dinasLuarFg);
      default:
        return (status, AppColors.hariKerjaBg, AppColors.primary);
    }
  }

  @override
  Widget build(BuildContext context) {
    final (statusLabel, statusBg, statusFg) =
        _statusStyle(log.status, log.lateMinutes);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.hariKerjaBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  log.workMode,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  statusLabel,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: statusFg,
                  ),
                ),
              ),
              const Spacer(),
              if (log.workDurationMinutes > 0)
                Text(
                  DateHelper.formatDurationMinutes(log.workDurationMinutes),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _TimePill(
                  label: 'Masuk',
                  time: log.checkInTimeHm ?? '-',
                  icon: Icons.login_rounded,
                  color: AppColors.hadirFg,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _TimePill(
                  label: 'Pulang',
                  time: log.checkOutTimeHm ?? '-',
                  icon: Icons.logout_rounded,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          if (log.notes.trim().isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              'Catatan: ${log.notes}',
              style: const TextStyle(
                fontSize: 12.5,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _TimePill extends StatelessWidget {
  final String label;
  final String time;
  final IconData icon;
  final Color color;

  const _TimePill({
    required this.label,
    required this.time,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                ),
              ),
              Text(
                time,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
