import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../batch/domain/entities/batch_entity.dart';
import '../../../batch/domain/usecases/batch_usecases.dart';

part 'profile_event.dart';
part 'profile_state.dart';

/// Loads the signed-in seller's own batches for the "My batches" tab.
/// Buyer/seller mode toggling and sign-out live on [AuthBloc] since they're
/// really auth/account concerns — this bloc only owns the batches list.
class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final GetBatchesBySeller getBatchesBySeller;

  ProfileBloc({required this.getBatchesBySeller})
    : super(const ProfileState()) {
    on<ProfileMyBatchesRequested>(_onMyBatchesRequested);
  }

  Future<void> _onMyBatchesRequested(
    ProfileMyBatchesRequested event,
    Emitter<ProfileState> emit,
  ) async {
    emit(state.copyWith(isLoading: true));
    final result = await getBatchesBySeller(event.sellerId);
    result.fold(
      (failure) =>
          emit(state.copyWith(isLoading: false, errorMessage: failure.message)),
      (batches) => emit(state.copyWith(isLoading: false, myBatches: batches)),
    );
  }
}
