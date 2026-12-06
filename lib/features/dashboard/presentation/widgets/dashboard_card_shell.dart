import 'package:material_ui/material_ui.dart';

import '../bloc/dashboard_state.dart';
import 'dashboard_shimmer.dart';

/// Shared card container that renders all four mandatory UI states:
/// shimmer loading, error with Retry, empty state, and loaded content.
class DashboardCardShell<T> extends StatelessWidget {
  const DashboardCardShell({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.state,
    required this.emptyMessage,
    required this.onRetry,
    required this.contentBuilder,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final CardLoadState<T> state;
  final String emptyMessage;
  final VoidCallback onRetry;
  final Widget Function(BuildContext context, T data) contentBuilder;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    icon,
                    size: 22,
                    color: colorScheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: theme.textTheme.titleMedium),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(height: 1),
            const SizedBox(height: 16),
            _buildBody(context),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    return switch (state.status) {
      CardLoadStatus.initial ||
      CardLoadStatus.loading => const DashboardCardShimmer(),
      CardLoadStatus.error => _DashboardCardError(
        message: state.errorMessage ?? 'حدث خطأ أثناء تحميل البيانات.',
        onRetry: onRetry,
      ),
      CardLoadStatus.empty => _DashboardCardEmpty(
        message: emptyMessage,
        onRetry: onRetry,
      ),
      CardLoadStatus.loaded => _buildLoaded(context),
    };
  }

  Widget _buildLoaded(BuildContext context) {
    final data = state.data;
    if (data == null) {
      return _DashboardCardEmpty(message: emptyMessage, onRetry: onRetry);
    }
    return contentBuilder(context, data);
  }
}

class _DashboardCardError extends StatelessWidget {
  const _DashboardCardError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.errorContainer.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.error_outline, color: colorScheme.error, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  message,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onErrorContainer,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          FilledButton.tonalIcon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh, size: 18),
            label: const Text('إعادة المحاولة'),
          ),
        ],
      ),
    );
  }
}

class _DashboardCardEmpty extends StatelessWidget {
  const _DashboardCardEmpty({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.inbox_outlined,
                color: colorScheme.onSurfaceVariant,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  message,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh, size: 18),
            label: const Text('تحديث'),
          ),
        ],
      ),
    );
  }
}
