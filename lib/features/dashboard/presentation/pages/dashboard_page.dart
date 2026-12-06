import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/responsive.dart';
import '../bloc/dashboard_bloc.dart';
import '../bloc/dashboard_event.dart';
import '../bloc/dashboard_state.dart';
import '../widgets/exchange_rate_card.dart';
import '../widgets/gold_price_card.dart';
import '../widgets/weather_card.dart';

/// Main responsive dashboard screen displaying three live cards:
/// Egypt gold prices (24k/21k), USD -> EGP exchange rate, and Cairo weather.
class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  Future<void> _onRefresh(BuildContext context) async {
    final bloc = context.read<DashboardBloc>();
    final nextDone = bloc.stream.firstWhere(
      (state) => !state.isAnyLoading,
      orElse: () => bloc.state,
    );
    bloc.add(const DashboardLoadAllRequested());
    await nextDone;
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('لوحة المتابعة اليومية'),
          actions: [
            IconButton(
              tooltip: 'تحديث الكل',
              onPressed: () {
                context.read<DashboardBloc>().add(
                  const DashboardLoadAllRequested(),
                );
              },
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        body: BlocBuilder<DashboardBloc, DashboardState>(
          builder: (context, state) {
            final cards = <Widget>[
              GoldPriceCard(
                state: state.gold,
                onRetry: () {
                  context.read<DashboardBloc>().add(
                    const DashboardGoldRequested(),
                  );
                },
              ),
              ExchangeRateCard(
                state: state.exchangeRate,
                onRetry: () {
                  context.read<DashboardBloc>().add(
                    const DashboardExchangeRateRequested(),
                  );
                },
              ),
              WeatherCard(
                state: state.weather,
                onRetry: () {
                  context.read<DashboardBloc>().add(
                    const DashboardWeatherRequested(),
                  );
                },
              ),
            ];

            return RefreshIndicator(
              onRefresh: () => _onRefresh(context),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(20),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1200),
                    child: ResponsiveLayout(
                      mobile: (_) => _DashboardGrid(columns: 1, cards: cards),
                      tablet: (_) => _DashboardGrid(columns: 2, cards: cards),
                      desktop: (_) => _DashboardGrid(columns: 3, cards: cards),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _DashboardGrid extends StatelessWidget {
  const _DashboardGrid({required this.columns, required this.cards});

  final int columns;
  final List<Widget> cards;

  @override
  Widget build(BuildContext context) {
    if (columns == 1) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: rows,
    );
  }
}
