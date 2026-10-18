import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_share/core/errors/failures.dart';
import 'package:food_share/features/order/domain/entities/order_entity.dart';
import 'package:food_share/features/order/domain/repositories/order_repository.dart';
import 'package:food_share/features/order/domain/usecases/order_usecases.dart';
import 'package:food_share/features/order/presentation/bloc/order_bloc.dart';
import 'package:food_share/features/order/presentation/bloc/order_detail_bloc.dart';
import 'package:mocktail/mocktail.dart';

class MockOrderRepository extends Mock implements OrderRepository {}

OrderEntity order({OrderStatus status = OrderStatus.pending}) => OrderEntity(
  id: 'o1',
  batchId: 'b1',
  batchTitle: 'Плов',
  batchImageUrl: '',
  buyerId: 'buyer',
  buyerName: 'Эмиль',
  sellerId: 'seller',
  sellerName: 'Айгуль',
  quantity: 2,
  unitPrice: 250,
  totalPrice: 500,
  status: status,
  createdAt: DateTime(2026, 10, 15),
);

void main() {
  late MockOrderRepository repo;

  setUp(() => repo = MockOrderRepository());

  group('OrderBloc', () {
    blocTest<OrderBloc, OrderState>(
      'emits createdOrderId when the request succeeds',
      build: () {
        when(
          () => repo.createOrder(batchId: 'b1', quantity: 2),
        ).thenAnswer((_) async => const Right('o1'));
        return OrderBloc(createOrder: CreateOrder(repo));
      },
      act: (b) => b.add(const OrderRequested(batchId: 'b1', quantity: 2)),
      expect: () => [
        const OrderState(isSubmitting: true),
        const OrderState(createdOrderId: 'o1'),
      ],
    );

    blocTest<OrderBloc, OrderState>(
      'emits the failure message when stock is gone',
      build: () {
        when(
          () => repo.createOrder(batchId: 'b1', quantity: 9),
        ).thenAnswer((_) async => const Left(InsufficientStockFailure()));
        return OrderBloc(createOrder: CreateOrder(repo));
      },
      act: (b) => b.add(const OrderRequested(batchId: 'b1', quantity: 9)),
      expect: () => [
        const OrderState(isSubmitting: true),
        const OrderState(errorMessage: 'Not enough stock left for this batch.'),
      ],
    );
  });

  group('OrderDetailBloc', () {
    OrderDetailBloc build() => OrderDetailBloc(
      watchOrder: WatchOrder(repo),
      acceptOrder: AcceptOrder(repo),
      declineOrder: DeclineOrder(repo),
      extendResponse: ExtendOrderResponse(repo),
      markOnTheWay: MarkOnTheWay(repo),
      cancelOrder: CancelOrder(repo),
      confirmReceived: ConfirmReceived(repo),
      reportNoShow: ReportNoShow(repo),
    );

    test('shows the live order and follows status changes', () async {
      final controller =
          StreamController<Either<Failure, OrderEntity>>.broadcast();
      when(() => repo.watchOrder('o1')).thenAnswer((_) => controller.stream);
      final bloc = build()..add(const OrderDetailStarted('o1'));
      await pumpEventQueue();

      controller.add(Right(order()));
      await pumpEventQueue();
      expect(bloc.state.order?.status, OrderStatus.pending);
      expect(bloc.state.isLoading, isFalse);

      controller.add(Right(order(status: OrderStatus.accepted)));
      await pumpEventQueue();
      expect(bloc.state.order?.status, OrderStatus.accepted);

      await bloc.close();
      await controller.close();
    });

    test('accept calls the repository and stops the spinner', () async {
      final controller =
          StreamController<Either<Failure, OrderEntity>>.broadcast();
      when(() => repo.watchOrder('o1')).thenAnswer((_) => controller.stream);
      when(
        () => repo.acceptOrder('o1'),
      ).thenAnswer((_) async => const Right(null));
      final bloc = build()..add(const OrderDetailStarted('o1'));
      await pumpEventQueue(); // let the bloc subscribe first
      controller.add(Right(order()));
      await pumpEventQueue();

      bloc.add(const OrderDetailAction(OrderActionType.accept));
      await pumpEventQueue();

      verify(() => repo.acceptOrder('o1')).called(1);
      expect(bloc.state.isActing, isFalse);
      expect(bloc.state.errorMessage, isNull);

      await bloc.close();
      await controller.close();
    });

    test('decline passes the optional reason through', () async {
      final controller =
          StreamController<Either<Failure, OrderEntity>>.broadcast();
      when(() => repo.watchOrder('o1')).thenAnswer((_) => controller.stream);
      when(
        () => repo.declineOrder('o1', reason: 'Нет времени'),
      ).thenAnswer((_) async => const Right(null));
      final bloc = build()..add(const OrderDetailStarted('o1'));
      await pumpEventQueue(); // let the bloc subscribe first
      controller.add(Right(order()));
      await pumpEventQueue();

      bloc.add(
        const OrderDetailAction(OrderActionType.decline, reason: 'Нет времени'),
      );
      await pumpEventQueue();

      verify(() => repo.declineOrder('o1', reason: 'Нет времени')).called(1);

      await bloc.close();
      await controller.close();
    });

    test('a failed action surfaces the message', () async {
      final controller =
          StreamController<Either<Failure, OrderEntity>>.broadcast();
      when(() => repo.watchOrder('o1')).thenAnswer((_) => controller.stream);
      when(
        () => repo.markOnTheWay('o1'),
      ).thenAnswer((_) async => const Left(ServerFailure('Время вышло')));
      final bloc = build()..add(const OrderDetailStarted('o1'));
      await pumpEventQueue(); // let the bloc subscribe first
      controller.add(Right(order(status: OrderStatus.accepted)));
      await pumpEventQueue();

      bloc.add(const OrderDetailAction(OrderActionType.onTheWay));
      await pumpEventQueue();

      expect(bloc.state.errorMessage, 'Время вышло');
      expect(bloc.state.isActing, isFalse);

      await bloc.close();
      await controller.close();
    });

    test('actions are ignored until the order has loaded', () async {
      when(() => repo.watchOrder('o1')).thenAnswer((_) => const Stream.empty());
      final bloc = build()..add(const OrderDetailStarted('o1'));
      await pumpEventQueue();

      bloc.add(const OrderDetailAction(OrderActionType.accept));
      await pumpEventQueue();

      verifyNever(() => repo.acceptOrder(any()));
      await bloc.close();
    });
  });
}
