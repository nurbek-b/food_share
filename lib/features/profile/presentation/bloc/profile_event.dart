part of 'profile_bloc.dart';

sealed class ProfileEvent extends Equatable {
  const ProfileEvent();
  @override
  List<Object?> get props => [];
}

class ProfileMyBatchesRequested extends ProfileEvent {
  final String sellerId;
  const ProfileMyBatchesRequested(this.sellerId);
  @override
  List<Object?> get props => [sellerId];
}
