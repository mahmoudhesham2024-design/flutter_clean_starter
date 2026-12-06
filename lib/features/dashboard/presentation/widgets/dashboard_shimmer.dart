import 'package:material_ui/material_ui.dart';

/// Lightweight, dependency-free shimmer placeholder adapted to Material 3
/// light and dark themes.
class DashboardShimmerBox extends StatefulWidget {
  const DashboardShimmerBox({
    super.key,
    required this.height,
    this.width = double.infinity,
    this.borderRadius = 8,
  });

  final double height;
  final double width;
  final double borderRadius;

  @override
  State<DashboardShimmerBox> createState() => _DashboardShimmerBoxState();
}

class _DashboardShimmerBoxState extends State<DashboardShimmerBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final baseColor = colorScheme.surfaceContainerHighest;
    final highlightColor = colorScheme.surfaceContainerLow;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final slide = (_controller.value * 2) - 1;
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            gradient: LinearGradient(
              begin: Alignment(slide - 1, -0.3),
              end: Alignment(slide + 1, 0.3),
              colors: [baseColor, highlightColor, baseColor],
              stops: const [0.1, 0.5, 0.9],
            ),
          ),
        );
      },
    );
  }
}

/// Skeleton shimmer body displayed inside a dashboard card while loading.
class DashboardCardShimmer extends StatelessWidget {
  const DashboardCardShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DashboardShimmerBox(height: 32, width: 170),
        SizedBox(height: 12),
        DashboardShimmerBox(height: 18, width: 220),
        SizedBox(height: 16),
        Row(
          children: [
            Expanded(child: DashboardShimmerBox(height: 52, borderRadius: 12)),
            SizedBox(width: 12),
            Expanded(child: DashboardShimmerBox(height: 52, borderRadius: 12)),
          ],
        ),
      ],
    );
  }
}
