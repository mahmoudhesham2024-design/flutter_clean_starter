import 'package:material_ui/material_ui.dart';

import '../../domain/entities/weather_info.dart';
import '../bloc/dashboard_state.dart';
import 'dashboard_card_shell.dart';

/// Displays current weather in Cairo with Arabic condition label and matching
/// Material icon.
class WeatherCard extends StatelessWidget {
  const WeatherCard({super.key, required this.state, required this.onRetry});

  final CardLoadState<WeatherInfo> state;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return DashboardCardShell<WeatherInfo>(
      title: 'الطقس في القاهرة',
      subtitle: 'بيانات حية (Open-Meteo)',
      icon: Icons.wb_sunny_outlined,
      state: state,
      emptyMessage: 'لا توجد بيانات طقس متاحة للقاهرة حالياً.',
      onRetry: onRetry,
      contentBuilder: (context, weather) => _WeatherContent(weather: weather),
    );
  }
}

class _WeatherContent extends StatelessWidget {
  const _WeatherContent({required this.weather});

  final WeatherInfo weather;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              _iconForCondition(weather.conditionType),
              size: 44,
              color: colorScheme.primary,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${weather.temperatureC.toStringAsFixed(1)}°C',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    weather.conditionLabelAr,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _WeatherMetricTile(
                icon: Icons.water_drop_outlined,
                label: 'الرطوبة',
                value: '${weather.humidityPercent}%',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _WeatherMetricTile(
                icon: Icons.air,
                label: 'الرياح',
                value: '${weather.windSpeedKmh.toStringAsFixed(1)} كم/س',
              ),
            ),
          ],
        ),
        if (weather.time.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(
            'وقت القياس: ${weather.time}',
            style: theme.textTheme.labelSmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }

  IconData _iconForCondition(WeatherConditionType type) {
    return switch (type) {
      WeatherConditionType.clear => Icons.wb_sunny_outlined,
      WeatherConditionType.partlyCloudy => Icons.wb_cloudy_outlined,
      WeatherConditionType.cloudy => Icons.cloud_outlined,
      WeatherConditionType.fog => Icons.blur_on,
      WeatherConditionType.drizzle => Icons.grain,
      WeatherConditionType.rain => Icons.water_drop_outlined,
      WeatherConditionType.snow => Icons.ac_unit,
      WeatherConditionType.thunderstorm => Icons.thunderstorm_outlined,
      WeatherConditionType.unknown => Icons.thermostat_outlined,
    };
  }
}

class _WeatherMetricTile extends StatelessWidget {
  const _WeatherMetricTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: colorScheme.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  value,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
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
