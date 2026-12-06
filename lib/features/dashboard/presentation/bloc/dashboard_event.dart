import 'package:equatable/equatable.dart';

/// Events dispatched to [DashboardBloc].
sealed class DashboardEvent extends Equatable {
  const DashboardEvent();

  @override
  List<Object?> get props => [];
}

/// Loads or refreshes all three dashboard cards concurrently.
final class DashboardLoadAllRequested extends DashboardEvent {
  const DashboardLoadAllRequested();
}

/// Loads or retries only the Egypt gold price card.
final class DashboardGoldRequested extends DashboardEvent {
  const DashboardGoldRequested();
}

/// Loads or retries only the USD -> EGP exchange rate card.
final class DashboardExchangeRateRequested extends DashboardEvent {
  const DashboardExchangeRateRequested();
}

/// Loads or retries only the Cairo current weather card.
final class DashboardWeatherRequested extends DashboardEvent {
  const DashboardWeatherRequested();
}
