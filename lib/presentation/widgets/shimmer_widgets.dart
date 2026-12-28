import 'package:material_ui/material_ui.dart';
import 'package:shimmer/shimmer.dart';

class ShimmerBox extends StatelessWidget {
  final double width;
  final double height;
  final double borderRadius;

  const ShimmerBox({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius = 16,
  });

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: const Color(0xFFE7E8EE),
      highlightColor: const Color(0xFFF6F7FB),
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(borderRadius),
        ),
      ),
    );
  }
}

class BerandaShimmer extends StatelessWidget {
  const BerandaShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 100),
      child: Column(
        children: [
          const ShimmerBox(width: double.infinity, height: 175, borderRadius: 24),
          const SizedBox(height: 16),
          const ShimmerBox(width: double.infinity, height: 52, borderRadius: 16),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const ShimmerBox(width: 190, height: 20, borderRadius: 8),
                const SizedBox(height: 18),
                GridView.count(
                  crossAxisCount: 3,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.92,
                  children: List.generate(
                    6,
                    (_) => const ShimmerBox(
                      width: double.infinity,
                      height: double.infinity,
                      borderRadius: 16,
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

class KehadiranShimmer extends StatelessWidget {
  const KehadiranShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          ShimmerBox(width: double.infinity, height: 74, borderRadius: 20),
          SizedBox(height: 16),
          ShimmerBox(width: double.infinity, height: 320, borderRadius: 22),
          SizedBox(height: 22),
          ShimmerBox(width: 170, height: 18, borderRadius: 8),
          SizedBox(height: 12),
          ShimmerBox(width: double.infinity, height: 84, borderRadius: 18),
        ],
      ),
    );
  }
}

class KanbanShimmer extends StatelessWidget {
  const KanbanShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      child: Row(
        children: const [
          Expanded(
            flex: 4,
            child: ShimmerBox(
              width: double.infinity,
              height: double.infinity,
              borderRadius: 20,
            ),
          ),
          SizedBox(width: 14),
          Expanded(
            flex: 1,
            child: ShimmerBox(
              width: double.infinity,
              height: double.infinity,
              borderRadius: 20,
            ),
          ),
        ],
      ),
    );
  }
}
