import 'package:material_ui/material_ui.dart';

/// Lightweight Material 3 shimmer box requiring no external packages.
class TaskShimmerBox extends StatefulWidget {
  const TaskShimmerBox({
    super.key,
    required this.height,
    this.width = double.infinity,
    this.borderRadius = 8,
  });

  final double height;
  final double width;
  final double borderRadius;

  @override
  State<TaskShimmerBox> createState() => _TaskShimmerBoxState();
}

class _TaskShimmerBoxState extends State<TaskShimmerBox>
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

/// Shimmer placeholder board shown while connecting to the Firestore stream.
class TaskBoardShimmer extends StatelessWidget {
  const TaskBoardShimmer({super.key, required this.columns});

  final int columns;

  @override
  Widget build(BuildContext context) {
    final cards = List<Widget>.generate(
      columns == 1 ? 3 : columns * 2,
      (_) => const _ShimmerTaskCard(),
    );

    if (columns == 1) {
      return Column(
        children: [
          for (var i = 0; i < cards.length; i++) ...[
            if (i > 0) const SizedBox(height: 16),
            cards[i],
          ],
        ],
      );
    }

    final rows = <Widget>[];
    for (var i = 0; i < cards.length; i += columns) {
      final rowChildren = <Widget>[];
      for (var col = 0; col < columns; col++) {
        if (col > 0) {
          rowChildren.add(const SizedBox(width: 16));
        }
        final index = i + col;
        if (index < cards.length) {
          rowChildren.add(Expanded(child: cards[index]));
        } else {
          rowChildren.add(const Expanded(child: SizedBox.shrink()));
        }
      }
      if (rows.isNotEmpty) {
        rows.add(const SizedBox(height: 16));
      }
      rows.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: rowChildren,
        ),
      );
    }

    return Column(children: rows);
  }
}

class _ShimmerTaskCard extends StatelessWidget {
  const _ShimmerTaskCard();

  @override
  Widget build(BuildContext context) {
    return const Card(
      child: Padding(
        padding: EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TaskShimmerBox(height: 20, width: 160),
            SizedBox(height: 10),
            TaskShimmerBox(height: 14, width: 220),
            SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: TaskShimmerBox(height: 34, borderRadius: 10)),
                SizedBox(width: 8),
                Expanded(child: TaskShimmerBox(height: 34, borderRadius: 10)),
                SizedBox(width: 8),
                Expanded(child: TaskShimmerBox(height: 34, borderRadius: 10)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
