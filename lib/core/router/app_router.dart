import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:food_share/core/di/injection_container.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/batch/domain/entities/batch_entity.dart';
import '../../features/batch/presentation/bloc/batch_detail_bloc.dart';
import '../../features/batch/presentation/bloc/create_batch_bloc.dart';
import '../../features/batch/presentation/pages/batch_detail_page.dart';
import '../../features/batch/presentation/pages/create_batch_page.dart';
import '../../features/feed/presentation/bloc/feed_bloc.dart';
import '../../features/feed/presentation/pages/feed_page.dart';
import '../../features/map/presentation/bloc/map_bloc.dart';
import '../../features/map/presentation/pages/map_page.dart';
import '../../features/map/presentation/pages/address_picker_page.dart';
import '../../features/order/presentation/bloc/order_bloc.dart';
import '../../features/notifications/notifications_page.dart';
import '../../features/batch/presentation/pages/edit_batch_page.dart';
import '../../features/chat/chat_list_page.dart';
import '../../features/legal/legal_pages.dart';
import '../../features/chat/chat_page.dart';
import '../../features/safety/blocked_users_page.dart';
import '../../features/follow/following_page.dart';
import '../../features/follow/following_feed_page.dart';
import '../../features/settings/settings_page.dart';
import '../../features/order/presentation/bloc/order_detail_bloc.dart';
import '../../features/order/presentation/pages/cart_page.dart';
import '../../features/order/presentation/pages/order_detail_page.dart';
import '../../features/order/presentation/pages/order_history_page.dart';
import '../../features/order/presentation/pages/sales_page.dart';
import '../../features/profile/presentation/bloc/profile_bloc.dart';
import '../../features/profile/presentation/bloc/seller_profile_bloc.dart';
import '../../features/profile/presentation/pages/edit_seller_profile_page.dart';
import '../../features/profile/presentation/pages/my_batches_page.dart';
import '../../features/profile/presentation/pages/payment_qr_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../features/profile/presentation/pages/seller_profile_page.dart';
import '../../shared/widgets/main_shell.dart';
import '../../shared/widgets/splash_page.dart';
import '../services/analytics_service.dart';
import '../utils/app_logger.dart';

/// Top-level navigation graph. Redirect logic gates everything on
/// [AuthBloc]'s status: `unknown` -> splash (still resolving the persisted
/// session), `unauthenticated` -> login, `authenticated` -> the bottom-nav
/// shell. Each per-screen BLoC (CreateBatch/BatchDetail/Order/Profile/
/// SellerProfile/Feed/Map) is provided right at its route so a fresh
/// instance — and fresh stream subscriptions — exist per visit.
GoRouter buildAppRouter(AuthBloc authBloc) {
  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: _AuthBlocListenable(authBloc),
    redirect: (context, state) {
      final status = authBloc.state.status;
      final location = state.matchedLocation;
      AppLogger.page(location);

      final String? to;
      if (status == AuthStatus.unknown) {
        to = location == '/splash' ? null : '/splash';
      } else if (status == AuthStatus.unauthenticated) {
        to = location == '/login' ? null : '/login';
      } else if (location == '/splash' || location == '/login') {
        // Authenticated — keep users off splash/login.
        to = '/';
      } else {
        to = null;
      }
      // Only a screen the user actually lands on counts as a screen view;
      // `fullPath` is the route pattern (/batch/:id), never a concrete id.
      if (to == null) Analytics.screen(state.fullPath ?? location);
      return to;
    },
    routes: [
      GoRoute(path: '/splash', builder: (context, state) => const SplashPage()),
      GoRoute(path: '/login', builder: (context, state) => const LoginPage()),

      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            MainShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/',
                builder: (context, state) => BlocProvider(
                  create: (_) => sl<FeedBloc>(),
                  child: const FeedPage(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/subscriptions',
                builder: (context, state) => const FollowingFeedPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/chats',
                builder: (context, state) => const ChatListPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const ProfilePage(),
              ),
            ],
          ),
        ],
      ),

      GoRoute(
        path: '/batch/:id',
        builder: (context, state) => BlocProvider(
          create: (_) => sl<BatchDetailBloc>(),
          child: BatchDetailPage(batchId: state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/create-batch',
        builder: (context, state) => BlocProvider(
          create: (_) => sl<CreateBatchBloc>(),
          child: const CreateBatchPage(),
        ),
      ),
      GoRoute(
        path: '/cart',
        builder: (context, state) => BlocProvider(
          create: (_) => sl<OrderBloc>(),
          child: CartPage(batch: state.extra as BatchEntity),
        ),
      ),
      GoRoute(
        path: '/orders',
        builder: (context, state) => const OrderHistoryPage(),
      ),
      GoRoute(
        path: '/pick-address',
        builder: (context, state) {
          final init = state.extra as AddressPick?;
          return AddressPickerPage(
            initialLat: init?.latitude,
            initialLng: init?.longitude,
            initialText: init?.text,
          );
        },
      ),
      GoRoute(
        path: '/notifications',
        builder: (context, state) => const NotificationsPage(),
      ),
      GoRoute(
        path: '/batch/:id/edit',
        builder: (context, state) =>
            EditBatchPage(batch: state.extra as BatchEntity),
      ),
      GoRoute(path: '/rules', builder: (context, state) => const RulesPage()),
      GoRoute(path: '/help', builder: (context, state) => const HelpPage()),
      GoRoute(
        path: '/consent',
        builder: (context, state) => ConsentPage(userId: state.extra as String),
      ),
      // Map: opened from the icon on the feed (no longer a tab).
      GoRoute(
        path: '/map',
        builder: (context, state) =>
            BlocProvider(create: (_) => sl<MapBloc>(), child: const MapPage()),
      ),
      GoRoute(
        path: '/chat/:id',
        builder: (context, state) =>
            ChatPage(orderId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsPage(),
      ),
      GoRoute(
        path: '/delete-account',
        builder: (context, state) => const DeleteAccountPage(),
      ),
      GoRoute(
        path: '/following',
        builder: (context, state) => const FollowingPage(),
      ),
      GoRoute(
        path: '/blocked',
        builder: (context, state) => const BlockedUsersPage(),
      ),
      GoRoute(path: '/sales', builder: (context, state) => const SalesPage()),
      GoRoute(
        path: '/order/:id',
        builder: (context, state) => BlocProvider(
          create: (_) =>
              sl<OrderDetailBloc>()
                ..add(OrderDetailStarted(state.pathParameters['id']!)),
          child: const OrderDetailPage(),
        ),
      ),
      GoRoute(
        path: '/payment-qr',
        builder: (context, state) => const PaymentQrPage(),
      ),
      GoRoute(
        path: '/my-batches',
        builder: (context, state) => BlocProvider(
          create: (_) => sl<ProfileBloc>(),
          child: const MyBatchesPage(),
        ),
      ),
      GoRoute(
        path: '/profile/edit',
        builder: (context, state) => BlocProvider(
          create: (_) => sl<SellerProfileBloc>(),
          child: const EditSellerProfilePage(),
        ),
      ),
      GoRoute(
        path: '/seller/:id',
        builder: (context, state) =>
            SellerProfilePage(sellerId: state.pathParameters['id']!),
      ),
    ],
  );
}

/// Bridges [AuthBloc]'s stream into a [Listenable] so go_router re-runs its
/// `redirect` callback every time auth status changes (sign-in, sign-out,
/// the initial "unknown" -> resolved transition).
class _AuthBlocListenable extends ChangeNotifier {
  final AuthBloc authBloc;
  late final StreamSubscription _sub;

  _AuthBlocListenable(this.authBloc) {
    _sub = authBloc.stream.listen((_) => notifyListeners());
  }

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}
