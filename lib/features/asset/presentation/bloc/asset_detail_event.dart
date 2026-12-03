part of 'asset_detail_bloc.dart';

sealed class AssetDetailEvent extends Equatable {
  const AssetDetailEvent();

  @override
  List<Object?> get props => [];
}

/// Search tapped (or first build): load J01 asset detail for [request].
final class AssetDetailRequested extends AssetDetailEvent {
  final SearchFilterRequest request;
  const AssetDetailRequested(this.request);

  @override
  List<Object?> get props => [request];
}
