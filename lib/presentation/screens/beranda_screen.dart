import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/date_helper.dart';
import '../../data/models/attendance_models.dart';
import '../../data/services/attendance_api_service.dart';
import '../../providers/app_provider.dart';
import '../widgets/shimmer_widgets.dart';

class BerandaScreen extends StatelessWidget {
  const BerandaScreen({super.key});

  Future<void> _handleWfhSubmit(BuildContext context) async {
    final provider = context.read<AppProvider>();
    final noteCtrl = TextEditingController();
    final todayStatus = provider.config?.todayStatus ?? 'NOT_CHECKED_IN';
    final isCheckOut = todayStatus == 'CHECKED_IN';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          isCheckOut ? 'Absen Pulang WFH' : 'Absen Masuk WFH',
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isCheckOut
                  ? 'Konfirmasi absen pulang WFH hari ini?'
                  : 'Catat kehadiran WFH Anda hari ini tanpa scan QR.',
              style: const TextStyle(
                fontSize: 13.5,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: noteCtrl,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Catatan (opsional)',
                hintText: 'Contoh: Kerja dari rumah',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(isCheckOut ? 'Absen Pulang' : 'Absen Masuk'),
          ),
        ],
      ),
    );

    final noteText = noteCtrl.text.trim();
    noteCtrl.dispose();

    if (confirmed != true || !context.mounted) return;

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
                  'Mencatat presensi WFH...',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    try {
      final result = await provider.submitWfhAttendance(
        notes: noteText,
      );
      if (!context.mounted) return;
      Navigator.pop(context); // close loading
      _showResultDialog(
        context,
        isSuccess: true,
        title: result.type == 'CHECK_OUT'
            ? 'Absen Pulang Berhasil'
            : 'Absen Masuk Berhasil',
        message: result.message,
      );
    } on ApiException catch (e) {
      if (!context.mounted) return;
      Navigator.pop(context);
      _showResultDialog(
        context,
        isSuccess: false,
        title: 'Presensi WFH Gagal',
        message: e.message,
      );
    } catch (_) {
      if (!context.mounted) return;
      Navigator.pop(context);
      _showResultDialog(
        context,
        isSuccess: false,
        title: 'Presensi WFH Gagal',
        message: 'Terjadi kesalahan saat mencatat presensi WFH. Silakan coba lagi.',
      );
    }
  }

  void _showResultDialog(
    BuildContext context, {
    required bool isSuccess,
    required String title,
    required String message,
  }) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                color: isSuccess ? AppColors.hadirBg : AppColors.dangerBg,
                shape: BoxShape.circle,
              ),
              child: Icon(
                isSuccess
                    ? Icons.check_circle_rounded
                    : Icons.error_outline_rounded,
                color: isSuccess ? AppColors.hadirFg : AppColors.dangerFg,
                size: 34,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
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
              child: const Text('Tutup'),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openApkUrl(BuildContext context, String url) async {
    final uri = Uri.tryParse(url.trim());
    if (uri == null || uri.scheme.toLowerCase() != 'https') {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Tautan unduhan APK tidak valid (harus HTTPS).'),
          ),
        );
      }
      return;
    }
    final launched = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tidak dapat membuka browser untuk mengunduh APK.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();

    if (provider.isLoadingConfig && provider.config == null) {
      return const BerandaShimmer();
    }

    if (provider.config == null) {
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
                provider.configError ?? 'Gagal memuat data beranda.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () => provider.bootstrapAfterAuth(),
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    final cfg = provider.config!;
    final dev = cfg.developer;
    final settings = cfg.settings;
    final summary = cfg.monthlySummary;
    final todayLog = cfg.todayLog;

    final checkInText = todayLog?.checkInTimeHm ?? '-';
    final checkOutText = todayLog?.checkOutTimeHm ?? '-';
    final greeting = DateHelper.greetingFromServerTime(cfg.serverTime);
    final formattedDate = DateHelper.formatShortDate(cfg.serverDate);

    final showWfhQuickButton = settings.allowWfhWithoutQr &&
        ((settings.defaultWorkMode == 'WFH') ||
            (settings.defaultWorkMode == 'HYBRID' &&
                provider.selectedWorkMode == 'WFH'));

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () => provider.loadConfig(force: true),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 110),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // APK Update Banner (optional)
            if (provider.hasApkUpdate) ...[
              Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.izinBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.izinFg.withValues(alpha: 0.25),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.system_update_rounded,
                      color: AppColors.izinFg,
                      size: 26,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Update Tersedia (v${settings.apkVersion})',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13.5,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          if (settings.apkReleaseNotes.isNotEmpty)
                            Text(
                              settings.apkReleaseNotes,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    TextButton(
                      onPressed: () =>
                          _openApkUrl(context, settings.apkDownloadUrl),
                      style: TextButton.styleFrom(
                        backgroundColor: AppColors.izinFg,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        'Unduh',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // Top Purple Gradient Header Card (matches reference screenshot)
            _HeaderGradientCard(
              developer: dev,
              greeting: greeting,
              formattedDate: formattedDate,
              checkInText: checkInText,
              checkOutText: checkOutText,
            ),
            const SizedBox(height: 14),

            // Dynamic Work Mode Control Bar (WFO / WFH / HYBRID)
            _WorkModeBar(
              settings: settings,
              selectedWorkMode: provider.selectedWorkMode,
              todayStatus: cfg.todayStatus,
              showWfhQuickButton: showWfhQuickButton,
              onModeChanged: provider.setSelectedWorkMode,
              onWfhPressed: () => _handleWfhSubmit(context),
            ),
            const SizedBox(height: 16),

            // Card "Rekap Presensi - <monthLabel>" (2x3 Grid)
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.045),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.bar_chart_rounded,
                        color: AppColors.primary,
                        size: 22,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Rekap Presensi - ${summary.monthLabel.isNotEmpty ? summary.monthLabel : DateHelper.formatMonthLabel(DateTime.now())}',
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  GridView.count(
                    crossAxisCount: 3,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.90,
                    children: [
                      _SummaryBox(
                        icon: Icons.work_outline_rounded,
                        value: '${summary.hariKerja}',
                        label: 'Hari Kerja',
                        bgColor: AppColors.hariKerjaBg,
                        fgColor: AppColors.hariKerjaFg,
                      ),
                      _SummaryBox(
                        icon: Icons.check_circle_outline_rounded,
                        value: '${summary.hadir}',
                        label: 'Hadir',
                        bgColor: AppColors.hadirBg,
                        fgColor: AppColors.hadirFg,
                      ),
                      _SummaryBox(
                        icon: Icons.edit_note_rounded,
                        value: '${summary.izin}',
                        label: 'Izin',
                        bgColor: AppColors.izinBg,
                        fgColor: AppColors.izinFg,
                      ),
                      _SummaryBox(
                        icon: Icons.local_hospital_outlined,
                        value: '${summary.sakit}',
                        label: 'Sakit',
                        bgColor: AppColors.sakitBg,
                        fgColor: AppColors.sakitFg,
                      ),
                      _SummaryBox(
                        icon: Icons.directions_car_outlined,
                        value: '${summary.dinasLuar}',
                        label: 'Dinas Luar',
                        bgColor: AppColors.dinasLuarBg,
                        fgColor: AppColors.dinasLuarFg,
                      ),
                      _SummaryBox(
                        icon: Icons.access_time_rounded,
                        value: '${summary.terlambat}',
                        label: 'Terlambat',
                        bgColor: AppColors.terlambatBg,
                        fgColor: AppColors.terlambatFg,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderGradientCard extends StatelessWidget {
  final DeveloperModel developer;
  final String greeting;
  final String formattedDate;
  final String checkInText;
  final String checkOutText;

  const _HeaderGradientCard({
    required this.developer,
    required this.greeting,
    required this.formattedDate,
    required this.checkInText,
    required this.checkOutText,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          colors: [Color(0xFF5D139E), Color(0xFF470B7F)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.25),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            // Decorative translucent circles matching screenshot
            Positioned(
              right: -36,
              top: -26,
              child: Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.08),
                ),
              ),
            ),
            Positioned(
              left: -40,
              bottom: -55,
              child: Container(
                width: 145,
                height: 145,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.06),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: ClipOval(
                          child: developer.avatarUrl.isNotEmpty
                              ? Image.network(
                                  developer.avatarUrl,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) => const Icon(
                                    Icons.person_rounded,
                                    color: AppColors.primary,
                                    size: 32,
                                  ),
                                )
                              : const Icon(
                                  Icons.person_rounded,
                                  color: AppColors.primary,
                                  size: 32,
                                ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              developer.nama,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              greeting,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.9),
                                fontSize: 12.5,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(
                                  Icons.calendar_today_outlined,
                                  size: 13,
                                  color: Colors.white.withValues(alpha: 0.85),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  formattedDate,
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.9),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 13,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.access_time_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'Masuk $checkInText / Pulang $checkOutText',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WorkModeBar extends StatelessWidget {
  final AttendanceSettingsModel settings;
  final String selectedWorkMode;
  final String todayStatus;
  final bool showWfhQuickButton;
  final ValueChanged<String> onModeChanged;
  final VoidCallback onWfhPressed;

  const _WorkModeBar({
    required this.settings,
    required this.selectedWorkMode,
    required this.todayStatus,
    required this.showWfhQuickButton,
    required this.onModeChanged,
    required this.onWfhPressed,
  });

  @override
  Widget build(BuildContext context) {
    final isHybrid = settings.defaultWorkMode == 'HYBRID';
    final isDoneToday = todayStatus == 'CHECKED_OUT';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(
                Icons.work_history_outlined,
                color: AppColors.primary,
                size: 19,
              ),
              const SizedBox(width: 8),
              const Text(
                'Mode Kerja',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const Spacer(),
              if (isHybrid)
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _ModeChip(
                        label: 'WFO',
                        selected: selectedWorkMode == 'WFO',
                        onTap: () => onModeChanged('WFO'),
                      ),
                      _ModeChip(
                        label: 'WFH',
                        selected: selectedWorkMode == 'WFH',
                        onTap: () => onModeChanged('WFH'),
                      ),
                    ],
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.hariKerjaBg,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    settings.defaultWorkMode,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                ),
            ],
          ),
          if (showWfhQuickButton) ...[
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: isDoneToday ? null : onWfhPressed,
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      isDoneToday ? Colors.grey.shade300 : AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 11),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: Icon(
                  isDoneToday
                      ? Icons.check_circle_rounded
                      : Icons.home_work_outlined,
                  size: 18,
                ),
                label: Text(
                  isDoneToday
                      ? 'Presensi Hari Ini Selesai'
                      : todayStatus == 'CHECKED_IN'
                          ? 'Absen Pulang WFH Langsung'
                          : 'Absen Masuk WFH Langsung',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ModeChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ModeChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _SummaryBox extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color bgColor;
  final Color fgColor;

  const _SummaryBox({
    required this.icon,
    required this.value,
    required this.label,
    required this.bgColor,
    required this.fgColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: fgColor, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: fgColor,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
