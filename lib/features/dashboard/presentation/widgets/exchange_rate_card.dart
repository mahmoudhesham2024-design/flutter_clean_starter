import 'package:material_ui/material_ui.dart';

import '../../domain/entities/exchange_rate.dart';
import '../bloc/dashboard_state.dart';
import 'dashboard_card_shell.dart';

/// Displays the live USD -> EGP foreign exchange rate.
class ExchangeRateCard extends StatelessWidget {
  const ExchangeRateCard({
    super.key,
    required this.state,
    required this.onRetry,
  });

  final CardLoadState<ExchangeRate> state;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return DashboardCardShell<ExchangeRate>(
      title: 'سعر صرف الدولار',
      subtitle: 'USD → EGP',
      icon: Icons.currency_exchange,
      state: state,
      emptyMessage: 'لا توجد بيانات متاحة لسعر الصرف حالياً.',
      onRetry: onRetry,
      contentBuilder: (context, rate) => _ExchangeRateContent(rate: rate),
    );
  }
}

class _ExchangeRateContent extends StatelessWidget {
  const _ExchangeRateContent({required this.rate});

  final ExchangeRate rate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: colorScheme.secondaryContainer.withValues(alpha: 0.45),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '1 دولار أمريكي (USD)',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${rate.usdToEgp.toStringAsFixed(2)} ج.م',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'السعر الدقيق: ${rate.usdToEgp.toStringAsFixed(4)} EGP',
          style: theme.textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        if (rate.lastUpdatedUtc.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            'آخر تحديث: ${rate.lastUpdatedUtc}',
            style: theme.textTheme.labelSmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}
