import 'package:material_ui/material_ui.dart';

import '../../domain/entities/gold_price.dart';
import '../bloc/dashboard_state.dart';
import 'dashboard_card_shell.dart';

/// Displays live Egypt gold prices (24k and 21k in EGP per gram).
class GoldPriceCard extends StatelessWidget {
  const GoldPriceCard({super.key, required this.state, required this.onRetry});

  final CardLoadState<GoldPrice> state;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return DashboardCardShell<GoldPrice>(
      title: 'أسعار الذهب في مصر',
      subtitle: 'بالجنيه المصري للجرام (24k / 21k)',
      icon: Icons.monetization_on_outlined,
      state: state,
      emptyMessage: 'لا توجد بيانات متاحة لأسعار الذهب حالياً.',
      onRetry: onRetry,
      contentBuilder: (context, gold) => _GoldContent(gold: gold),
    );
  }
}

class _GoldContent extends StatelessWidget {
  const _GoldContent({required this.gold});

  final GoldPrice gold;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: _KaratTile(
                label: 'عيار 24',
                value: '${gold.egpPerGram24k.toStringAsFixed(2)} ج.م',
                highlighted: true,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _KaratTile(
                label: 'عيار 21',
                value: '${gold.egpPerGram21k.toStringAsFixed(2)} ج.م',
                highlighted: false,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Text(
          'الأونصة عالمياً: \$${gold.priceUsdPerOunce.toStringAsFixed(2)} USD',
          style: theme.textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        if (gold.updatedAt.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            'آخر تحديث: ${gold.updatedAt}',
            style: theme.textTheme.labelSmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}

class _KaratTile extends StatelessWidget {
  const _KaratTile({
    required this.label,
    required this.value,
    required this.highlighted,
  });

  final String label;
  final String value;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: highlighted
            ? colorScheme.primaryContainer.withValues(alpha: 0.5)
            : colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
