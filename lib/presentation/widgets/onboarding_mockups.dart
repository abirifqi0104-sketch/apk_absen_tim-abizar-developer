import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';

/// Slide 1 Mini-Mockup: Animated QR Scanner Frame + WFO/WFH floating chips
class QrPresensiMockup extends StatefulWidget {
  const QrPresensiMockup({super.key});

  @override
  State<QrPresensiMockup> createState() => _QrPresensiMockupState();
}

class _QrPresensiMockupState extends State<QrPresensiMockup>
    with SingleTickerProviderStateMixin {
  late final AnimationController _laserCtrl;

  @override
  void initState() {
    super.initState();
    _laserCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _laserCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppColors.darkCard : Colors.white;
    final borderCol = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Scanner frame with 4 corner brackets + animated laser
        Container(
          width: 152,
          height: 152,
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: borderCol),
            boxShadow: [
              BoxShadow(
                color: AppColors.electricBlue.withValues(alpha: isDark ? 0.18 : 0.10),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // 4 Teal Corner Brackets
              Positioned.fill(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: CustomPaint(
                    painter: _CornerBracketPainter(color: AppColors.tealBright),
                  ),
                ),
              ),
              Icon(
                Icons.qr_code_2_rounded,
                size: 82,
                color: isDark ? Colors.white.withValues(alpha: 0.9) : AppColors.navyMid,
              ),
              // Moving laser beam
              AnimatedBuilder(
                animation: _laserCtrl,
                builder: (context, _) {
                  final topOffset = 22 + (_laserCtrl.value * 104);
                  return Positioned(
                    top: topOffset,
                    left: 20,
                    right: 20,
                    child: Container(
                      height: 3,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(4),
                        gradient: const LinearGradient(
                          colors: [
                            Colors.transparent,
                            AppColors.tealBright,
                            AppColors.electricBlue,
                            AppColors.tealBright,
                            Colors.transparent,
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.tealBright.withValues(alpha: 0.65),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        // Floating WFO & WFH chips
        Wrap(
          spacing: 10,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            _ModePill(
              icon: Icons.qr_code_scanner_rounded,
              label: 'WFO • Scan QR',
              accent: AppColors.electricBlue,
              isDark: isDark,
            ),
            _ModePill(
              icon: Icons.home_work_rounded,
              label: 'WFH • 1 Klik',
              accent: AppColors.tealAccent,
              isDark: isDark,
            ),
          ],
        ),
      ],
    );
  }
}

class _ModePill extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color accent;
  final bool isDark;

  const _ModePill({
    required this.icon,
    required this.label,
    required this.accent,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: accent.withValues(alpha: isDark ? 0.45 : 0.28),
        ),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: 0.10),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: accent),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.white : AppColors.navyStart,
            ),
          ),
        ],
      ),
    );
  }
}

class _CornerBracketPainter extends CustomPainter {
  final Color color;

  _CornerBracketPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 3.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    const len = 18.0;
    final w = size.width;
    final h = size.height;

    // Top-left
    canvas.drawLine(const Offset(0, len), Offset.zero, paint);
    canvas.drawLine(Offset.zero, const Offset(len, 0), paint);
    // Top-right
    canvas.drawLine(Offset(w - len, 0), Offset(w, 0), paint);
    canvas.drawLine(Offset(w, 0), Offset(w, len), paint);
    // Bottom-left
    canvas.drawLine(Offset(0, h - len), Offset(0, h), paint);
    canvas.drawLine(Offset(0, h), Offset(len, h), paint);
    // Bottom-right
    canvas.drawLine(Offset(w - len, h), Offset(w, h), paint);
    canvas.drawLine(Offset(w, h), Offset(w, h - len), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Slide 2 Mini-Mockup: Mini Monthly Calendar + 4 Stat Tiles
class CalendarRecapMockup extends StatelessWidget {
  const CalendarRecapMockup({super.key});

  static const _attendedDays = {1, 2, 3, 4, 7, 8, 9, 10, 11, 14, 15, 16};
  static const _todayDay = 17;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppColors.darkCard : Colors.white;
    final borderCol = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final mutedTile = isDark
        ? Colors.white.withValues(alpha: 0.06)
        : const Color(0xFFF1F5F9);

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 276),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Mini Calendar Card
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: borderCol),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.06),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_month_rounded,
                      size: 16,
                      color: AppColors.electricBlue,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Kalender Kehadiran',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: isDark ? Colors.white : AppColors.navyStart,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.tealAccent.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'Aktif',
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.tealBright,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: 21,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 7,
                    mainAxisSpacing: 5,
                    crossAxisSpacing: 5,
                    childAspectRatio: 1.0,
                  ),
                  itemBuilder: (_, idx) {
                    final day = idx + 1;
                    final isAttended = _attendedDays.contains(day);
                    final isToday = day == _todayDay;

                    Color bg = mutedTile;
                    Color fg = isDark ? Colors.white54 : AppColors.textSecondary;
                    if (isToday) {
                      bg = AppColors.electricBlue;
                      fg = Colors.white;
                    } else if (isAttended) {
                      bg = AppColors.calendarHadir;
                      fg = Colors.white;
                    }

                    return Container(
                      decoration: BoxDecoration(
                        color: bg,
                        borderRadius: BorderRadius.circular(7),
                        gradient: isToday
                            ? const LinearGradient(
                                colors: [
                                  AppColors.electricBlue,
                                  AppColors.tealAccent,
                                ],
                              )
                            : null,
                      ),
                      child: Center(
                        child: Text(
                          '$day',
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w700,
                            color: fg,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          // 4 Mini Stat Tiles
          Row(
            children: [
              _MiniStatChip(
                label: 'Hadir',
                value: '16',
                color: AppColors.hadirFg,
                isDark: isDark,
              ),
              const SizedBox(width: 6),
              _MiniStatChip(
                label: 'Tepat',
                value: '14',
                color: AppColors.electricBlue,
                isDark: isDark,
              ),
              const SizedBox(width: 6),
              _MiniStatChip(
                label: 'Dinas',
                value: '1',
                color: AppColors.dinasLuarFg,
                isDark: isDark,
              ),
              const SizedBox(width: 6),
              _MiniStatChip(
                label: 'Telat',
                value: '2',
                color: AppColors.terlambatFg,
                isDark: isDark,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniStatChip extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final bool isDark;

  const _MiniStatChip({
    required this.label,
    required this.value,
    required this.color,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          ),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white70 : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Slide 3 Mini-Mockup: 3 Kanban Task Cards (TO DO, DOING, DONE) + Sync badge
class KanbanSyncMockup extends StatelessWidget {
  const KanbanSyncMockup({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 278),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _MiniKanbanRow(
            columnLabel: 'TO DO',
            title: 'Integrasi API Presensi v2',
            pillText: 'High',
            pillBg: AppColors.priorityHighBg,
            pillFg: AppColors.priorityHighFg,
            isDark: isDark,
          ),
          const SizedBox(height: 8),
          _MiniKanbanRow(
            columnLabel: 'DOING',
            title: 'Polish UI Kalender & Rekap',
            pillText: 'Medium',
            pillBg: AppColors.priorityMediumBg,
            pillFg: AppColors.priorityMediumFg,
            isDark: isDark,
          ),
          const SizedBox(height: 8),
          _MiniKanbanRow(
            columnLabel: 'DONE',
            title: 'Keamanan JWT & Anti-Fake GPS',
            pillText: 'Selesai',
            pillBg: AppColors.priorityLowBg,
            pillFg: AppColors.priorityLowFg,
            isDone: true,
            isDark: isDark,
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.electricBlue.withValues(alpha: isDark ? 0.24 : 0.12),
                  AppColors.tealAccent.withValues(alpha: isDark ? 0.24 : 0.12),
                ],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppColors.tealBright.withValues(alpha: 0.35),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.sync_rounded,
                  size: 14,
                  color: AppColors.tealBright,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    'Sinkron Real-Time ke Web Admin',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: isDark ? Colors.white : AppColors.navyMid,
                    ),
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

class _MiniKanbanRow extends StatelessWidget {
  final String columnLabel;
  final String title;
  final String pillText;
  final Color pillBg;
  final Color pillFg;
  final bool isDone;
  final bool isDark;

  const _MiniKanbanRow({
    required this.columnLabel,
    required this.title,
    required this.pillText,
    required this.pillBg,
    required this.pillFg,
    this.isDone = false,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.22 : 0.045),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            padding: const EdgeInsets.symmetric(vertical: 4),
            decoration: BoxDecoration(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.07)
                  : const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Text(
                columnLabel,
                style: TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w800,
                  color: isDark ? Colors.white70 : AppColors.navyMid,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: isDark ? Colors.white : AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: isDark ? pillFg.withValues(alpha: 0.2) : pillBg,
              borderRadius: BorderRadius.circular(7),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isDone) ...[
                  Icon(Icons.check_circle_rounded, size: 11, color: pillFg),
                  const SizedBox(width: 3),
                ],
                Text(
                  pillText,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: pillFg,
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
