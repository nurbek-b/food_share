part of 'profile_bloc.dart';

class ProfileState extends Equatable {
  final List<BatchEntity> myBatches;
  final bool isLoading;
  final String? errorMessage;

  const ProfileState({
    this.myBatches = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  ProfileState copyWith({
    List<BatchEntity>? myBatches,
    bool? isLoading,
    String? errorMessage,
  }) {
    return ProfileState(
      myBatches: myBatches ?? this.myBatches,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [myBatches, isLoading, errorMessage];
}
