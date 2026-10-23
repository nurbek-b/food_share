import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/services/analytics_service.dart';
import '../../domain/entities/order_entity.dart';
import '../../domain/usecases/order_usecases.dart';

part 'order_event.dart';
part 'order_state.dart';

/// Drives one checkout attempt: the buyer sends a request, stock is held by
/// the `createOrder` Cloud Function, and the seller then has 10 minutes to
/// answer. After creation the screen hands over to the order detail page.
class OrderBloc extends Bloc<OrderEvent, OrderState> {
  final CreateOrder createOrder;

  OrderBloc({required this.createOrder}) : super(const OrderState()) {
    on<OrderRequested>(_onRequested, transformer: droppable());
  }

  Future<void> _onRequested(
    OrderRequested event,
    Emitter<OrderState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true, clearError: true));
    final result = await createOrder(
      batchId: event.batchId,
      quantity: event.quantity,
      addons: event.addons,
      delivery: event.delivery,
    );
    result.fold(
      (f) => Analytics.event(AnalyticsEvents.orderFailed, {
        'kind': f.kind.name,
        'batch_id': event.batchId,
      }),
      (orderId) => Analytics.event(AnalyticsEvents.orderCreated, {
        'batch_id': event.batchId,
        'order_id': orderId,
        'quantity': event.quantity,
      }),
    );
    result.fold(
      (failure) => emit(
        state.copyWith(isSubmitting: false, errorMessage: failure.message),
      ),
      (orderId) =>
          emit(state.copyWith(isSubmitting: false, createdOrderId: orderId)),
    );
  }
}
