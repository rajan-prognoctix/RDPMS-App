part of 'asset_utilization_bloc.dart';

sealed class AssetUtilizationEvent extends Equatable {
  const AssetUtilizationEvent();

  @override
  List<Object?> get props => [];
}

/// Search tapped (or first build): load J02 asset utilization for [request].
final class AssetUtilizationRequested extends AssetUtilizationEvent {
  final SearchFilterRequest request;
  const AssetUtilizationRequested(this.request);

  @override
  List<Object?> get props => [request];
}
