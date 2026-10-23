import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:get_it/get_it.dart';

import '../services/firebase_auth_service.dart';
import '../services/firestore_service.dart';
import '../services/location_service.dart';
import '../services/messaging_service.dart';
import '../services/storage_service.dart';

import '../../features/notifications/notifications_cubit.dart';
import '../../features/reviews/review_service.dart';
import '../../features/chat/chat_service.dart';
import '../../features/safety/blocked_cubit.dart';
import '../../features/follow/follow_cubit.dart';
import '../../features/follow/following_feed_cubit.dart';
import '../../features/settings/locale_cubit.dart';
import '../../features/safety/safety_service.dart';
import '../../features/auth/data/datasources/auth_remote_data_source.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../services/google_geocoding_service.dart';
import '../services/google_places_service.dart';
import '../../features/auth/domain/usecases/auth_usecases.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';

import '../../features/batch/data/datasources/batch_remote_data_source.dart';
import '../../features/batch/data/repositories/batch_repository_impl.dart';
import '../../features/batch/domain/repositories/batch_repository.dart';
import '../../features/batch/domain/usecases/batch_usecases.dart';
import '../../features/batch/presentation/bloc/batch_detail_bloc.dart';
import '../../features/batch/presentation/bloc/create_batch_bloc.dart';

import '../../features/feed/data/datasources/feed_remote_data_source.dart';
import '../../features/feed/data/repositories/feed_repository_impl.dart';
import '../../features/feed/domain/repositories/feed_repository.dart';
import '../../features/feed/domain/usecases/watch_nearby_batches.dart';
import '../../features/feed/domain/usecases/get_nearby_batches_page.dart';
import '../../features/feed/presentation/bloc/feed_bloc.dart';

import '../../features/order/data/datasources/order_remote_data_source.dart';
import '../../features/order/data/repositories/order_repository_impl.dart';
import '../../features/order/domain/repositories/order_repository.dart';
import '../../features/order/domain/usecases/order_usecases.dart';
import '../../features/order/presentation/bloc/order_bloc.dart';
import '../../features/order/presentation/bloc/order_detail_bloc.dart';

import '../../features/map/presentation/bloc/map_bloc.dart';
import '../../features/profile/presentation/bloc/profile_bloc.dart';
import '../../features/profile/presentation/bloc/seller_profile_bloc.dart';
import '../../features/settings/theme_cubit.dart';
import '../../features/settings/app_lock_cubit.dart';

/// Global service locator. `main.dart` calls [initDependencies] once before
/// `runApp`; everywhere else (blocs, one-shot pages) just does `sl<T>()`.
///
/// Lifetime convention:
/// - Firebase SDK handles, core services, data sources, repositories, and
///   use cases: `registerLazySingleton` — stateless or cheap to share.
/// - [AuthBloc]: `registerLazySingleton` — one global auth session for the
///   whole app, subscribed to `authStateChanges` for its entire lifetime.
/// - Every other BLoC (`FeedBloc`, `MapBloc`, `CreateBatchBloc`,
///   `BatchDetailBloc`, `OrderBloc`, `ProfileBloc`, `SellerProfileBloc`):
///   `registerFactory` — a fresh instance per screen/tab so its internal
///   stream subscriptions are cleanly torn down in `close()` rather than
///   leaking across visits.
final sl = GetIt.instance;

Future<void> initDependencies() async {
  // ---- Firebase SDK singletons ----
  sl.registerLazySingleton(() => FirebaseFirestore.instance);
  sl.registerLazySingleton(() => FirebaseFunctions.instance);

  // ---- Core services ----
  sl.registerLazySingleton(() => FirestoreService(firestore: sl()));
  sl.registerLazySingleton(() => SafetyService(sl()));
  sl.registerLazySingleton(() => ChatService(sl(), sl()));
  sl.registerLazySingleton(() => FollowCubit(sl()));
  sl.registerFactory(() => FollowingFeedCubit(sl()));
  sl.registerLazySingleton(() => LocaleCubit());
  sl.registerLazySingleton(() => ThemeCubit());
  sl.registerLazySingleton(() => AppLockCubit());
  sl.registerLazySingleton(() => ReviewService(sl(), sl()));
  sl.registerLazySingleton(() => NotificationsCubit(sl()));
  sl.registerLazySingleton(() => BlockedCubit(sl()));
  sl.registerLazySingleton(() => FirebaseAuthService());
  sl.registerLazySingleton(() => StorageService());
  sl.registerLazySingleton(() => LocationService());
  sl.registerLazySingleton(() => MessagingService());

  // ================= Auth feature =================
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(
      authService: sl(),
      firestoreService: sl(),
      storageService: sl(),
    ),
  );
  sl.registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(sl()));

  sl.registerLazySingleton(() => SendPhoneOtp(sl()));
  sl.registerLazySingleton(() => VerifyOtp(sl()));
  sl.registerLazySingleton(() => SignOut(sl()));
  sl.registerLazySingleton(() => GetCurrentUser(sl()));
  sl.registerLazySingleton(() => ToggleSellerMode(sl()));
  sl.registerLazySingleton(() => GetUserProfile(sl()));
  sl.registerLazySingleton(() => UpdateSellerProfile(sl()));
  sl.registerLazySingleton(() => UploadKitchenPhotos(sl()));
  sl.registerLazySingleton(() => UpdateProfileImage(sl()));
  sl.registerLazySingleton(() => RemoveKitchenPhoto(sl()));

  sl.registerLazySingleton(
    () => AuthBloc(
      sendPhoneOtp: sl(),
      verifyOtp: sl(),
      signOut: sl(),
      getCurrentUser: sl(),
      toggleSellerMode: sl(),
      authStateChanges: sl<AuthRepository>().authStateChanges,
    ),
  );

  // ================= Batch feature =================
  sl.registerLazySingleton<BatchRemoteDataSource>(
    () =>
        BatchRemoteDataSourceImpl(firestoreService: sl(), storageService: sl()),
  );
  sl.registerLazySingleton<BatchRepository>(() => BatchRepositoryImpl(sl()));
  sl.registerLazySingleton<BatchRepositoryLikeWatcher>(
    () => _BatchLikeWatcherAdapter(sl()),
  );

  sl.registerLazySingleton(() => WatchBatch(sl()));
  sl.registerLazySingleton(() => GetBatch(sl()));
  sl.registerLazySingleton(() => UploadBatchImages(sl()));
  sl.registerLazySingleton(() => UploadBatchVideos(sl()));
  sl.registerLazySingleton(() => CreateBatch(sl()));
  sl.registerLazySingleton(() => UpdateBatchStatus(sl()));
  sl.registerLazySingleton(() => UpdateBatch(sl()));
  sl.registerLazySingleton(() => GoogleGeocodingService());
  sl.registerLazySingleton(() => GooglePlacesService());
  sl.registerLazySingleton(() => WatchComments(sl()));
  sl.registerLazySingleton(() => AddComment(sl()));
  sl.registerLazySingleton(() => ToggleLike(sl()));
  sl.registerLazySingleton(() => GetBatchesBySeller(sl()));

  sl.registerFactory(
    () => CreateBatchBloc(
      uploadBatchImages: sl(),
      uploadBatchVideos: sl(),
      createBatch: sl(),
    ),
  );
  sl.registerFactory(
    () => BatchDetailBloc(
      watchBatch: sl(),
      watchComments: sl(),
      addComment: sl(),
      toggleLike: sl(),
      likeWatcher: sl(),
    ),
  );

  // ================= Feed feature =================
  sl.registerLazySingleton<FeedRemoteDataSource>(
    () => FeedRemoteDataSourceImpl(firestoreService: sl()),
  );
  sl.registerLazySingleton<FeedRepository>(() => FeedRepositoryImpl(sl()));
  sl.registerLazySingleton(() => WatchNearbyBatches(sl()));
  sl.registerLazySingleton(() => GetNearbyBatchesPage(sl()));

  sl.registerFactory(
    () => FeedBloc(getNearbyBatchesPage: sl(), locationService: sl()),
  );

  // ================= Order feature =================
  sl.registerLazySingleton<OrderRemoteDataSource>(
    () => OrderRemoteDataSourceImpl(functions: sl(), firestoreService: sl()),
  );
  sl.registerLazySingleton<OrderRepository>(() => OrderRepositoryImpl(sl()));

  sl.registerLazySingleton(() => CreateOrder(sl()));
  sl.registerLazySingleton(() => AcceptOrder(sl()));
  sl.registerLazySingleton(() => DeclineOrder(sl()));
  sl.registerLazySingleton(() => ExtendOrderResponse(sl()));
  sl.registerLazySingleton(() => MarkOnTheWay(sl()));
  sl.registerLazySingleton(() => CancelOrder(sl()));
  sl.registerLazySingleton(() => ConfirmReceived(sl()));
  sl.registerLazySingleton(() => ReportNoShow(sl()));
  sl.registerLazySingleton(() => WatchBuyerOrders(sl()));
  sl.registerLazySingleton(() => WatchSellerOrders(sl()));
  sl.registerLazySingleton(() => WatchOrder(sl()));

  sl.registerFactory(() => OrderBloc(createOrder: sl()));
  sl.registerFactory(
    () => OrderDetailBloc(
      watchOrder: sl(),
      acceptOrder: sl(),
      declineOrder: sl(),
      extendResponse: sl(),
      markOnTheWay: sl(),
      cancelOrder: sl(),
      confirmReceived: sl(),
      reportNoShow: sl(),
    ),
  );

  // ================= Profile / seller-profile / map =================
  sl.registerFactory(() => ProfileBloc(getBatchesBySeller: sl()));
  sl.registerFactory(
    () => SellerProfileBloc(
      updateSellerProfile: sl(),
      uploadKitchenPhotos: sl(),
      removeKitchenPhoto: sl(),
    ),
  );
  sl.registerFactory(
    () => MapBloc(watchNearbyBatches: sl(), locationService: sl()),
  );
}

/// Adapts the full [BatchRepository] surface down to the one stream
/// [BatchDetailBloc] actually needs, so that bloc's constructor doesn't
/// have to depend on the whole repository interface.
class _BatchLikeWatcherAdapter implements BatchRepositoryLikeWatcher {
  final BatchRepository repository;
  _BatchLikeWatcherAdapter(this.repository);

  @override
  Stream<bool> watch({required String batchId, required String userId}) {
    return repository.watchIsLikedByUser(batchId: batchId, userId: userId);
  }
}
