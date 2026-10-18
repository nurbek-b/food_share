part of 'order_bloc.dart';

class OrderState extends Equatable {
  final bool isSubmitting;

  /// Set once the request was created; the UI then opens the order screen.
  final String? createdOrderId;
  final String? errorMessage;

  const OrderState({
    this.isSubmitting = false,
    this.createdOrderId,
    this.errorMessage,
  });

  OrderState copyWith({
    bool? isSubmitting,
    String? createdOrderId,
    String? errorMessage,
    bool clearError = false,
  }) {
    return OrderState(
      isSubmitting: isSubmitting ?? this.isSubmitting,
      createdOrderId: createdOrderId ?? this.createdOrderId,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [isSubmitting, createdOrderId, errorMessage];
}
