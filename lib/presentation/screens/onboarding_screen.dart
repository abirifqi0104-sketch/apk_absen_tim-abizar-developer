import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/theme/app_theme.dart';
import '../../main.dart';
import '../widgets/abizar_logo.dart';
import '../widgets/onboarding_mockups.dart';

class OnboardingScreen extends StatefulWidget {
  static const String seenPrefKey = 'has_seen_onboarding_v1';

  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  static const _slides = <_OnboardingSlideData>[
    _OnboardingSlideData(
      badge: 'PRESENSI FLEKSIBEL',
      title: 'Presensi Cepat, WFO & WFH',
      description:
          'Cukup scan QR studio saat WFO atau absen langsung saat WFH. Jam masuk dan pulang tercatat akurat sesuai waktu server.',
      mockup: QrPresensiMockup(),
    ),
    _OnboardingSlideData(
      badge: 'REKAP OTOMATIS',
      title: 'Pantau Kehadiran Lebih Rapi',
      description:
          'Lihat riwayat hadir harian, kalender bulanan, hingga rekap 6 kategori presensi Anda secara transparan kapan saja.',
      mockup: CalendarRecapMockup(),
    ),
    _OnboardingSlideData(
      badge: 'SINKRON WEB & TIM',
      title: 'Tugas Terhubung ke Web Studio',
      description:
          'Kelola dan perbarui progres pekerjaan dari TO DO hingga DONE langsung dari HP — otomatis tersinkron ke Dashboard Admin & Portal Klien.',
      mockup: KanbanSyncMockup(),
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(OnboardingScreen.seenPrefKey, true);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const AuthGate()),
    );
  }

  void _nextOrFinish() {
    if (_currentPage < _slides.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOutCubic,
      );
    } else {
      _completeOnboarding();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final canvasBg = isDark ? AppColors.darkCanvas : AppColors.lightCanvas;
    final cardBg = isDark ? AppColors.darkCard : Colors.white;
    final borderCol = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final titleColor = isDark ? Colors.white : AppColors.navyStart;
    final descColor = isDark ? const Color(0xFF94A3B8) : const Color(0xFF475569);
    final isLastPage = _currentPage == _slides.length - 1;

    return Scaffold(
      backgroundColor: canvasBg,
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar: Logo + ABIZAR DEV | Lewati (slides 1 & 2)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 16, 4),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: borderCol),
                    ),
                    child: const AbizarLogo(size: 24),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'ABIZAR DEV',
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.9,
                      color: titleColor,
                    ),
                  ),
                  const Spacer(),
                  if (!isLastPage)
                    TextButton(
                      onPressed: _completeOnboarding,
                      style: TextButton.styleFrom(
                        foregroundColor: descColor,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                      ),
                      child: const Text(
                        'Lewati',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    )
                  else
                    const SizedBox(height: 40),
                ],
              ),
            ),

            // Center PageView (3 Slides)
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _slides.length,
                onPageChanged: (idx) => setState(() => _currentPage = idx),
                itemBuilder: (context, idx) {
                  final slide = _slides[idx];
                  return LayoutBuilder(
                    builder: (context, constraints) {
                      final isCompact = constraints.maxHeight < 520;
                      final mockupHeight =
                          (constraints.maxHeight * (isCompact ? 0.48 : 0.52))
                              .clamp(210.0, 340.0);

                      return SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 22,
                          vertical: 8,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Soft bordered visual mockup card
                            Container(
                              width: double.infinity,
                              height: mockupHeight,
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: cardBg,
                                borderRadius: BorderRadius.circular(28),
                                border: Border.all(color: borderCol),
                                gradient: LinearGradient(
                                  colors: isDark
                                      ? [
                                          AppColors.darkCard,
                                          AppColors.navyMid.withValues(alpha: 0.45),
                                        ]
                                      : [
                                          Colors.white,
                                          const Color(0xFFEDF4FF),
                                        ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                              ),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: slide.mockup,
                              ),
                            ),
                            SizedBox(height: isCompact ? 18 : 26),

                            // Category Badge
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 11,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.electricBlue
                                    .withValues(alpha: isDark ? 0.20 : 0.10),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                slide.badge,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.8,
                                  color: AppColors.electricBlue,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),

                            // Headline (max 2 lines)
                            Text(
                              slide.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: isCompact ? 22 : 25,
                                fontWeight: FontWeight.w800,
                                height: 1.22,
                                color: titleColor,
                              ),
                            ),
                            const SizedBox(height: 10),

                            // Short readable description
                            Text(
                              slide.description,
                              style: TextStyle(
                                fontSize: isCompact ? 13.5 : 14.5,
                                height: 1.5,
                                fontWeight: FontWeight.w500,
                                color: descColor,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),

            // Bottom Action Bar: Expanding Pill Dots + Full Gradient CTA
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 8, 22, 22),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(_slides.length, (idx) {
                      final active = idx == _currentPage;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeOutCubic,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: active ? 28 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(99),
                          gradient: active
                              ? const LinearGradient(
                                  colors: [
                                    AppColors.electricBlue,
                                    AppColors.tealAccent,
                                  ],
                                )
                              : null,
                          color: active
                              ? null
                              : (isDark
                                  ? Colors.white.withValues(alpha: 0.22)
                                  : const Color(0xFFCBD5E1)),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        gradient: const LinearGradient(
                          colors: [
                            AppColors.electricBlue,
                            AppColors.tealAccent,
                          ],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.electricBlue.withValues(alpha: 0.28),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: _nextOrFinish,
                          child: Center(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  isLastPage ? 'Mulai & Masuk' : 'Lanjut',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const Icon(
                                  Icons.arrow_forward_rounded,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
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

class _OnboardingSlideData {
  final String badge;
  final String title;
  final String description;
  final Widget mockup;

  const _OnboardingSlideData({
    required this.badge,
    required this.title,
    required this.description,
    required this.mockup,
  });
}
