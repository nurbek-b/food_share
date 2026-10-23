import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/services/analytics_service.dart';
import '../../domain/entities/order_entity.dart';
import '../../domain/usecases/order_usecases.dart';

/// One order, live. Shows its state to both sides and runs the actions each
/// side is allowed to take (the Cloud Functions re-check every rule).
class OrderDetailBloc extends Bloc<OrderDetailEvent, OrderDetailState> {
  final WatchOrder watchOrder;
  final AcceptOrder acceptOrder;
  final DeclineOrder declineOrder;
  final ExtendOrderResponse extendResponse;
  final MarkOnTheWay markOnTheWay;
  final CancelOrder cancelOrder;
  final ConfirmReceived confirmReceived;
  final ReportNoShow reportNoShow;

  StreamSubscription<Either<Failure, OrderEntity>>? _sub;
  OrderStatus? _lastStatus;

  OrderDetailBloc({
    required this.watchOrder,
    required this.acceptOrder,
    required this.declineOrder,
    required this.extendResponse,
    required this.markOnTheWay,
    required this.cancelOrder,
    required this.confirmReceived,
    required this.reportNoShow,
  }) : super(const OrderDetailState()) {
    on<OrderDetailStarted>(_onStarted);
    on<_OrderDetailUpdated>((e, emit) {
      // Every status the user actually sees (accepted, expired, cancelled...)
      // — this is how seller/buyer timeouts show up in the funnel.
      if (_lastStatus != e.order.status) {
        _lastStatus = e.order.status;
        Analytics.event(AnalyticsEvents.orderStatus, {
          'status': e.order.status.name,
          'order_id': e.order.id,
        });
      }
      emit(state.copyWith(order: e.order, isLoading: false, clearError: true));
    });
    on<_OrderDetailFailed>((e, emit) {
      emit(state.copyWith(isLoading: false, errorMessage: e.message));
    });
    on<OrderDetailAction>(_onAction, transformer: droppable());
  }

  Future<void> _onStarted(
    OrderDetailStarted event,
    Emitter<OrderDetailState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, clearError: true));
    await _sub?.cancel();
    _sub = watchOrder(event.orderId).listen((result) {
      result.fold(
        (failure) => add(_OrderDetailFailed(failure.message)),
        (order) => add(_OrderDetailUpdated(order)),
      );
    });
  }

  Future<void> _onAction(
    OrderDetailAction event,
    Emitter<OrderDetailState> emit,
  ) async {
    final order = state.order;
    if (order == null) return;
    emit(state.copyWith(isActing: true, clearError: true));
    final Either<Failure, void> result = switch (event.type) {
      OrderActionType.accept => await acceptOrder(order.id),
      OrderActionType.decline => await declineOrder(
        order.id,
        reason: event.reason,
      ),
      OrderActionType.extend => await extendResponse(order.id),
      OrderActionType.onTheWay => await markOnTheWay(order.id),
      OrderActionType.cancel => await cancelOrder(order.id),
      OrderActionType.received => await confirmReceived(order.id),
      OrderActionType.noShow => await reportNoShow(order.id),
    };
    result.fold(
      (f) => Analytics.event(AnalyticsEvents.orderActionFailed, {
        'action': event.type.name,
        'kind': f.kind.name,
        'order_id': order.id,
      }),
      (_) => Analytics.event(_actionEvent(event.type), {'order_id': order.id}),
    );
    result.fold(
      (failure) =>
          emit(state.copyWith(isActing: false, errorMessage: failure.message)),
      // The listener delivers the new status; just stop the spinner.
      (_) => emit(state.copyWith(isActing: false)),
    );
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}

String _actionEvent(OrderActionType t) => switch (t) {
  OrderActionType.accept => AnalyticsEvents.orderAccepted,
  OrderActionType.decline => AnalyticsEvents.orderDeclined,
  OrderActionType.extend => AnalyticsEvents.orderExtended,
  OrderActionType.onTheWay => AnalyticsEvents.buyerGoing,
  OrderActionType.cancel => AnalyticsEvents.orderCancelled,
  OrderActionType.received => AnalyticsEvents.orderReceived,
  OrderActionType.noShow => AnalyticsEvents.orderNoShow,
};

enum OrderActionType {
  accept,
  decline,
  extend,
  onTheWay,
  cancel,
  received,
  noShow,
}

sealed class OrderDetailEvent extends Equatable {
  const OrderDetailEvent();
  @override
  List<Object?> get props => [];
}

class OrderDetailStarted extends OrderDetailEvent {
  final String orderId;
  const OrderDetailStarted(this.orderId);
  @override
  List<Object?> get props => [orderId];
}

class OrderDetailAction extends OrderDetailEvent {
  final OrderActionType type;
  final String? reason; // decline only, optional
  const OrderDetailAction(this.type, {this.reason});
  @override
  List<Object?> get props => [type, reason];
}

class _OrderDetailUpdated extends OrderDetailEvent {
  final OrderEntity order;
  const _OrderDetailUpdated(this.order);
  @override
  List<Object?> get props => [order];
}

class _OrderDetailFailed extends OrderDetailEvent {
  final String message;
  const _OrderDetailFailed(this.message);
  @override
  List<Object?> get props => [message];
}

class OrderDetailState extends Equatable {
  final OrderEntity? order;
  final bool isLoading;
  final bool isActing;
  final String? errorMessage;

  const OrderDetailState({
    this.order,
    this.isLoading = true,
    this.isActing = false,
    this.errorMessage,
  });

  OrderDetailState copyWith({
    OrderEntity? order,
    bool? isLoading,
    bool? isActing,
    String? errorMessage,
    bool clearError = false,
  }) {
    return OrderDetailState(
      order: order ?? this.order,
      isLoading: isLoading ?? this.isLoading,
      isActing: isActing ?? this.isActing,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [order, isLoading, isActing, errorMessage];
}
