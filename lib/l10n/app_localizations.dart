import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ky.dart';
import 'app_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ru'),
    Locale('ky'),
  ];

  /// No description provided for @appName.
  ///
  /// In ru, this message translates to:
  /// **'Koshuna'**
  String get appName;

  /// No description provided for @feed.
  ///
  /// In ru, this message translates to:
  /// **'Лента'**
  String get feed;

  /// No description provided for @map.
  ///
  /// In ru, this message translates to:
  /// **'Карта'**
  String get map;

  /// No description provided for @profile.
  ///
  /// In ru, this message translates to:
  /// **'Профиль'**
  String get profile;

  /// No description provided for @tryAgain.
  ///
  /// In ru, this message translates to:
  /// **'Повторить'**
  String get tryAgain;

  /// No description provided for @soldOut.
  ///
  /// In ru, this message translates to:
  /// **'Распродано'**
  String get soldOut;

  /// No description provided for @stockRemaining.
  ///
  /// In ru, this message translates to:
  /// **'Осталось: {count}'**
  String stockRemaining(int count);

  /// No description provided for @justCooked.
  ///
  /// In ru, this message translates to:
  /// **'Только приготовлено'**
  String get justCooked;

  /// No description provided for @hot.
  ///
  /// In ru, this message translates to:
  /// **'Горячее'**
  String get hot;

  /// No description provided for @freshToday.
  ///
  /// In ru, this message translates to:
  /// **'Свежее сегодня'**
  String get freshToday;

  /// No description provided for @aging.
  ///
  /// In ru, this message translates to:
  /// **'Срок подходит'**
  String get aging;

  /// No description provided for @planned.
  ///
  /// In ru, this message translates to:
  /// **'Запланировано'**
  String get planned;

  /// No description provided for @cooking.
  ///
  /// In ru, this message translates to:
  /// **'Готовится'**
  String get cooking;

  /// No description provided for @available.
  ///
  /// In ru, this message translates to:
  /// **'Доступно'**
  String get available;

  /// No description provided for @confirmed.
  ///
  /// In ru, this message translates to:
  /// **'Подтверждён'**
  String get confirmed;

  /// No description provided for @pickedUp.
  ///
  /// In ru, this message translates to:
  /// **'Получен'**
  String get pickedUp;

  /// No description provided for @cancelled.
  ///
  /// In ru, this message translates to:
  /// **'Отменён'**
  String get cancelled;

  /// No description provided for @categoryAll.
  ///
  /// In ru, this message translates to:
  /// **'Все'**
  String get categoryAll;

  /// No description provided for @categoryMain.
  ///
  /// In ru, this message translates to:
  /// **'Основные блюда'**
  String get categoryMain;

  /// No description provided for @categoryDessert.
  ///
  /// In ru, this message translates to:
  /// **'Десерты'**
  String get categoryDessert;

  /// No description provided for @categorySnack.
  ///
  /// In ru, this message translates to:
  /// **'Закуски'**
  String get categorySnack;

  /// No description provided for @categoryDrink.
  ///
  /// In ru, this message translates to:
  /// **'Напитки'**
  String get categoryDrink;

  /// No description provided for @categoryOther.
  ///
  /// In ru, this message translates to:
  /// **'Другое'**
  String get categoryOther;

  /// No description provided for @loginTagline.
  ///
  /// In ru, this message translates to:
  /// **'Домашняя еда от ваших соседей.'**
  String get loginTagline;

  /// No description provided for @phoneNumber.
  ///
  /// In ru, this message translates to:
  /// **'Номер телефона'**
  String get phoneNumber;

  /// No description provided for @phoneHint.
  ///
  /// In ru, this message translates to:
  /// **'+996 555 555 555'**
  String get phoneHint;

  /// No description provided for @phoneFormatError.
  ///
  /// In ru, this message translates to:
  /// **'Введите номер в формате +996 555 123 456'**
  String get phoneFormatError;

  /// No description provided for @phoneFormatHelp.
  ///
  /// In ru, this message translates to:
  /// **'9 цифр без нуля в начале'**
  String get phoneFormatHelp;

  /// No description provided for @codeLengthError.
  ///
  /// In ru, this message translates to:
  /// **'Введите 6 цифр из SMS'**
  String get codeLengthError;

  /// No description provided for @changeNumber.
  ///
  /// In ru, this message translates to:
  /// **'Изменить номер'**
  String get changeNumber;

  /// No description provided for @sendCode.
  ///
  /// In ru, this message translates to:
  /// **'Отправить код'**
  String get sendCode;

  /// No description provided for @enterCode.
  ///
  /// In ru, this message translates to:
  /// **'Введите код'**
  String get enterCode;

  /// No description provided for @otpSentMessage.
  ///
  /// In ru, this message translates to:
  /// **'Мы отправили вам шестизначный код.'**
  String get otpSentMessage;

  /// No description provided for @verify.
  ///
  /// In ru, this message translates to:
  /// **'Подтвердить'**
  String get verify;

  /// No description provided for @noBatchesNearby.
  ///
  /// In ru, this message translates to:
  /// **'Поблизости пока нет предложений — загляните позже!'**
  String get noBatchesNearby;

  /// No description provided for @availableOnly.
  ///
  /// In ru, this message translates to:
  /// **'Только доступные'**
  String get availableOnly;

  /// No description provided for @radiusKm.
  ///
  /// In ru, this message translates to:
  /// **'{value} м'**
  String radiusKm(String value);

  /// No description provided for @you.
  ///
  /// In ru, this message translates to:
  /// **'Вы'**
  String get you;

  /// No description provided for @signInForProfile.
  ///
  /// In ru, this message translates to:
  /// **'Войдите, чтобы открыть профиль.'**
  String get signInForProfile;

  /// No description provided for @sellerMode.
  ///
  /// In ru, this message translates to:
  /// **'Режим продавца'**
  String get sellerMode;

  /// No description provided for @sellerModeSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Публикуйте блюда для соседей'**
  String get sellerModeSubtitle;

  /// No description provided for @publishNewBatch.
  ///
  /// In ru, this message translates to:
  /// **'Опубликовать новое блюдо'**
  String get publishNewBatch;

  /// No description provided for @myBatches.
  ///
  /// In ru, this message translates to:
  /// **'Мои блюда'**
  String get myBatches;

  /// No description provided for @editProfile.
  ///
  /// In ru, this message translates to:
  /// **'Редактировать профиль'**
  String get editProfile;

  /// No description provided for @orderHistory.
  ///
  /// In ru, this message translates to:
  /// **'История заказов'**
  String get orderHistory;

  /// No description provided for @viewPublicProfile.
  ///
  /// In ru, this message translates to:
  /// **'Открыть публичный профиль'**
  String get viewPublicProfile;

  /// No description provided for @signOut.
  ///
  /// In ru, this message translates to:
  /// **'Выйти'**
  String get signOut;

  /// No description provided for @signOutQuestion.
  ///
  /// In ru, this message translates to:
  /// **'Выйти из аккаунта?'**
  String get signOutQuestion;

  /// No description provided for @signOutDescription.
  ///
  /// In ru, this message translates to:
  /// **'Вы сможете войти снова в любое время.'**
  String get signOutDescription;

  /// No description provided for @cancel.
  ///
  /// In ru, this message translates to:
  /// **'Отмена'**
  String get cancel;

  /// No description provided for @sellerProfile.
  ///
  /// In ru, this message translates to:
  /// **'Профиль продавца'**
  String get sellerProfile;

  /// No description provided for @sellerNotFound.
  ///
  /// In ru, this message translates to:
  /// **'Профиль этого продавца не найден.'**
  String get sellerNotFound;

  /// No description provided for @neighbourhoodCook.
  ///
  /// In ru, this message translates to:
  /// **'Повар по соседству'**
  String get neighbourhoodCook;

  /// No description provided for @kitchen.
  ///
  /// In ru, this message translates to:
  /// **'Кухня'**
  String get kitchen;

  /// No description provided for @availableNow.
  ///
  /// In ru, this message translates to:
  /// **'Доступно сейчас'**
  String get availableNow;

  /// No description provided for @nothingPublished.
  ///
  /// In ru, this message translates to:
  /// **'Сейчас ничего не опубликовано — загляните позже.'**
  String get nothingPublished;

  /// No description provided for @signInForOrders.
  ///
  /// In ru, this message translates to:
  /// **'Войдите, чтобы увидеть свои заказы.'**
  String get signInForOrders;

  /// No description provided for @noOrders.
  ///
  /// In ru, this message translates to:
  /// **'Заказов пока нет.'**
  String get noOrders;

  /// No description provided for @orderQuantityPrice.
  ///
  /// In ru, this message translates to:
  /// **'{quantity} шт. · {price}'**
  String orderQuantityPrice(int quantity, String price);

  /// No description provided for @noPublishedBatches.
  ///
  /// In ru, this message translates to:
  /// **'Вы ещё не публиковали блюда.'**
  String get noPublishedBatches;

  /// No description provided for @batchInventory.
  ///
  /// In ru, this message translates to:
  /// **'Осталось {remaining} из {total}'**
  String batchInventory(int remaining, int total);

  /// No description provided for @batchRemainingPrice.
  ///
  /// In ru, this message translates to:
  /// **'Осталось {remaining} · {price}'**
  String batchRemainingPrice(int remaining, String price);

  /// No description provided for @batchInventoryPrice.
  ///
  /// In ru, this message translates to:
  /// **'Осталось {remaining} из {total} · {price}'**
  String batchInventoryPrice(int remaining, int total, String price);

  /// No description provided for @profileUpdated.
  ///
  /// In ru, this message translates to:
  /// **'Профиль обновлён.'**
  String get profileUpdated;

  /// No description provided for @kitchenPhotos.
  ///
  /// In ru, this message translates to:
  /// **'Фотографии кухни'**
  String get kitchenPhotos;

  /// No description provided for @kitchenPhotosHint.
  ///
  /// In ru, this message translates to:
  /// **'Добавьте хотя бы одну фотографию — она помогает покупателям доверять вам.'**
  String get kitchenPhotosHint;

  /// No description provided for @name.
  ///
  /// In ru, this message translates to:
  /// **'Имя'**
  String get name;

  /// No description provided for @email.
  ///
  /// In ru, this message translates to:
  /// **'Эл. почта'**
  String get email;

  /// No description provided for @address.
  ///
  /// In ru, this message translates to:
  /// **'Адрес'**
  String get address;

  /// No description provided for @bio.
  ///
  /// In ru, this message translates to:
  /// **'О себе'**
  String get bio;

  /// No description provided for @bioHint.
  ///
  /// In ru, this message translates to:
  /// **'Расскажите соседям немного о себе и своей кухне'**
  String get bioHint;

  /// No description provided for @saveChanges.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить изменения'**
  String get saveChanges;

  /// No description provided for @checkout.
  ///
  /// In ru, this message translates to:
  /// **'Оформление заказа'**
  String get checkout;

  /// No description provided for @priceEach.
  ///
  /// In ru, this message translates to:
  /// **'{price} за штуку'**
  String priceEach(String price);

  /// No description provided for @total.
  ///
  /// In ru, this message translates to:
  /// **'Итого: {price}'**
  String total(String price);

  /// No description provided for @reserveFor15Minutes.
  ///
  /// In ru, this message translates to:
  /// **'Зарезервировать на 15 минут'**
  String get reserveFor15Minutes;

  /// No description provided for @holdExpired.
  ///
  /// In ru, this message translates to:
  /// **'Срок резерва истёк — откройте блюдо снова, чтобы повторить.'**
  String get holdExpired;

  /// No description provided for @holdActive.
  ///
  /// In ru, this message translates to:
  /// **'Зарезервировано на {minutes} мин {seconds} сек'**
  String holdActive(int minutes, String seconds);

  /// No description provided for @confirmCashPickup.
  ///
  /// In ru, this message translates to:
  /// **'Подтвердить заказ (оплата при получении)'**
  String get confirmCashPickup;

  /// No description provided for @nearby.
  ///
  /// In ru, this message translates to:
  /// **'Рядом'**
  String get nearby;

  /// No description provided for @sellerBy.
  ///
  /// In ru, this message translates to:
  /// **'от {name}'**
  String sellerBy(String name);

  /// No description provided for @preOrder.
  ///
  /// In ru, this message translates to:
  /// **'Предзаказ'**
  String get preOrder;

  /// No description provided for @orderNow.
  ///
  /// In ru, this message translates to:
  /// **'Заказать'**
  String get orderNow;

  /// No description provided for @comments.
  ///
  /// In ru, this message translates to:
  /// **'Комментарии'**
  String get comments;

  /// No description provided for @addComment.
  ///
  /// In ru, this message translates to:
  /// **'Добавить комментарий…'**
  String get addComment;

  /// No description provided for @neighbour.
  ///
  /// In ru, this message translates to:
  /// **'Сосед'**
  String get neighbour;

  /// No description provided for @filmNewVideo.
  ///
  /// In ru, this message translates to:
  /// **'Снять новое видео'**
  String get filmNewVideo;

  /// No description provided for @chooseFromLibrary.
  ///
  /// In ru, this message translates to:
  /// **'Выбрать из галереи'**
  String get chooseFromLibrary;

  /// No description provided for @enableLocation.
  ///
  /// In ru, this message translates to:
  /// **'Включите геолокацию, чтобы опубликовать блюдо.'**
  String get enableLocation;

  /// No description provided for @newBatch.
  ///
  /// In ru, this message translates to:
  /// **'Новое блюдо'**
  String get newBatch;

  /// No description provided for @title.
  ///
  /// In ru, this message translates to:
  /// **'Название'**
  String get title;

  /// No description provided for @description.
  ///
  /// In ru, this message translates to:
  /// **'Описание'**
  String get description;

  /// No description provided for @price.
  ///
  /// In ru, this message translates to:
  /// **'Цена'**
  String get price;

  /// No description provided for @totalQuantity.
  ///
  /// In ru, this message translates to:
  /// **'Количество'**
  String get totalQuantity;

  /// No description provided for @availableFrom.
  ///
  /// In ru, this message translates to:
  /// **'Доступно с'**
  String get availableFrom;

  /// No description provided for @publishBatch.
  ///
  /// In ru, this message translates to:
  /// **'Опубликовать блюдо'**
  String get publishBatch;

  /// No description provided for @sameBuilding.
  ///
  /// In ru, this message translates to:
  /// **'В вашем доме'**
  String get sameBuilding;

  /// No description provided for @walkingDistance.
  ///
  /// In ru, this message translates to:
  /// **'Можно дойти пешком'**
  String get walkingDistance;

  /// No description provided for @aBitFurther.
  ///
  /// In ru, this message translates to:
  /// **'Немного дальше'**
  String get aBitFurther;

  /// No description provided for @orderStatusPending.
  ///
  /// In ru, this message translates to:
  /// **'Ждёт ответа'**
  String get orderStatusPending;

  /// No description provided for @orderStatusAccepted.
  ///
  /// In ru, this message translates to:
  /// **'Принят'**
  String get orderStatusAccepted;

  /// No description provided for @orderStatusDeclined.
  ///
  /// In ru, this message translates to:
  /// **'Отклонён'**
  String get orderStatusDeclined;

  /// No description provided for @orderStatusOnTheWay.
  ///
  /// In ru, this message translates to:
  /// **'Иду'**
  String get orderStatusOnTheWay;

  /// No description provided for @orderStatusCompleted.
  ///
  /// In ru, this message translates to:
  /// **'Завершён'**
  String get orderStatusCompleted;

  /// No description provided for @orderStatusCancelled.
  ///
  /// In ru, this message translates to:
  /// **'Отменён'**
  String get orderStatusCancelled;

  /// No description provided for @orderStatusExpired.
  ///
  /// In ru, this message translates to:
  /// **'Время истекло'**
  String get orderStatusExpired;

  /// No description provided for @orderStatusNoShow.
  ///
  /// In ru, this message translates to:
  /// **'Не пришёл'**
  String get orderStatusNoShow;

  /// No description provided for @sendRequestToSeller.
  ///
  /// In ru, this message translates to:
  /// **'Отправить запрос продавцу'**
  String get sendRequestToSeller;

  /// No description provided for @requestHint.
  ///
  /// In ru, this message translates to:
  /// **'Продавец ответит в течение 10 минут. Оплата при получении.'**
  String get requestHint;

  /// No description provided for @orderTitle.
  ///
  /// In ru, this message translates to:
  /// **'Заказ'**
  String get orderTitle;

  /// No description provided for @waitingForSeller.
  ///
  /// In ru, this message translates to:
  /// **'Ждём ответа продавца'**
  String get waitingForSeller;

  /// No description provided for @answerWithin.
  ///
  /// In ru, this message translates to:
  /// **'Ответ в течение {time}'**
  String answerWithin(String time);

  /// No description provided for @acceptedPressGo.
  ///
  /// In ru, this message translates to:
  /// **'Продавец принял заказ. Нажмите «Иду» в течение {time}'**
  String acceptedPressGo(String time);

  /// No description provided for @actionGo.
  ///
  /// In ru, this message translates to:
  /// **'Иду'**
  String get actionGo;

  /// No description provided for @actionReceived.
  ///
  /// In ru, this message translates to:
  /// **'Я получил заказ'**
  String get actionReceived;

  /// No description provided for @actionCancelOrder.
  ///
  /// In ru, this message translates to:
  /// **'Отменить заказ'**
  String get actionCancelOrder;

  /// No description provided for @actionAccept.
  ///
  /// In ru, this message translates to:
  /// **'Принять'**
  String get actionAccept;

  /// No description provided for @actionDecline.
  ///
  /// In ru, this message translates to:
  /// **'Отклонить'**
  String get actionDecline;

  /// No description provided for @actionExtend.
  ///
  /// In ru, this message translates to:
  /// **'Ещё 10 минут'**
  String get actionExtend;

  /// No description provided for @actionNoShow.
  ///
  /// In ru, this message translates to:
  /// **'Покупатель не пришёл'**
  String get actionNoShow;

  /// No description provided for @declineReasonHint.
  ///
  /// In ru, this message translates to:
  /// **'Причина (необязательно)'**
  String get declineReasonHint;

  /// No description provided for @pickupPlaceLabel.
  ///
  /// In ru, this message translates to:
  /// **'Место выдачи'**
  String get pickupPlaceLabel;

  /// No description provided for @pickupPlaceHidden.
  ///
  /// In ru, this message translates to:
  /// **'Точное место откроется после «Иду».'**
  String get pickupPlaceHidden;

  /// No description provided for @pickupWindow.
  ///
  /// In ru, this message translates to:
  /// **'Забрать {from}–{to}'**
  String pickupWindow(String from, String to);

  /// No description provided for @orderDeclinedText.
  ///
  /// In ru, this message translates to:
  /// **'Продавец отклонил заказ.'**
  String get orderDeclinedText;

  /// No description provided for @orderDeclinedReason.
  ///
  /// In ru, this message translates to:
  /// **'Причина: {reason}'**
  String orderDeclinedReason(String reason);

  /// No description provided for @orderExpiredSeller.
  ///
  /// In ru, this message translates to:
  /// **'Продавец не ответил вовремя.'**
  String get orderExpiredSeller;

  /// No description provided for @orderExpiredBuyer.
  ///
  /// In ru, this message translates to:
  /// **'Заказ не подтверждён: «Иду» не нажали за 15 минут.'**
  String get orderExpiredBuyer;

  /// No description provided for @orderNoShowText.
  ///
  /// In ru, this message translates to:
  /// **'Продавец отметил, что покупатель не пришёл.'**
  String get orderNoShowText;

  /// No description provided for @orderCompletedText.
  ///
  /// In ru, this message translates to:
  /// **'Заказ завершён. Приятного аппетита!'**
  String get orderCompletedText;

  /// No description provided for @orderCancelledText.
  ///
  /// In ru, this message translates to:
  /// **'Заказ отменён.'**
  String get orderCancelledText;

  /// No description provided for @cancelOrderWarning.
  ///
  /// In ru, this message translates to:
  /// **'Продавец мог уже начать готовить. Отменить заказ?'**
  String get cancelOrderWarning;

  /// No description provided for @keepOrder.
  ///
  /// In ru, this message translates to:
  /// **'Оставить'**
  String get keepOrder;

  /// No description provided for @paymentOnPickup.
  ///
  /// In ru, this message translates to:
  /// **'Оплата при получении'**
  String get paymentOnPickup;

  /// No description provided for @salesTitle.
  ///
  /// In ru, this message translates to:
  /// **'Продажи'**
  String get salesTitle;

  /// No description provided for @noSales.
  ///
  /// In ru, this message translates to:
  /// **'Заказов от покупателей пока нет.'**
  String get noSales;

  /// No description provided for @buyerLabel.
  ///
  /// In ru, this message translates to:
  /// **'Покупатель: {name}'**
  String buyerLabel(String name);

  /// No description provided for @sellerLabel.
  ///
  /// In ru, this message translates to:
  /// **'Продавец: {name}'**
  String sellerLabel(String name);

  /// No description provided for @pickAddressTitle.
  ///
  /// In ru, this message translates to:
  /// **'Где забирать'**
  String get pickAddressTitle;

  /// No description provided for @addressFieldLabel.
  ///
  /// In ru, this message translates to:
  /// **'Адрес'**
  String get addressFieldLabel;

  /// No description provided for @addressFieldHint.
  ///
  /// In ru, this message translates to:
  /// **'Улица, дом, подъезд, этаж'**
  String get addressFieldHint;

  /// No description provided for @addressRequired.
  ///
  /// In ru, this message translates to:
  /// **'Укажите адрес (минимум 3 символа)'**
  String get addressRequired;

  /// No description provided for @myLocation.
  ///
  /// In ru, this message translates to:
  /// **'Моё местоположение'**
  String get myLocation;

  /// No description provided for @addressPrivacyNote.
  ///
  /// In ru, this message translates to:
  /// **'Точный адрес увидит только покупатель, который нажмёт «Иду».'**
  String get addressPrivacyNote;

  /// No description provided for @saveAddressConsent.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить адрес в моём профиле'**
  String get saveAddressConsent;

  /// No description provided for @confirmAddress.
  ///
  /// In ru, this message translates to:
  /// **'Готово'**
  String get confirmAddress;

  /// No description provided for @pickupAddressSection.
  ///
  /// In ru, this message translates to:
  /// **'Место выдачи'**
  String get pickupAddressSection;

  /// No description provided for @chooseOnMap.
  ///
  /// In ru, this message translates to:
  /// **'Выбрать на карте'**
  String get chooseOnMap;

  /// No description provided for @sessionExpired.
  ///
  /// In ru, this message translates to:
  /// **'Сессия закончилась. Войдите снова — ваши заказы и блюда сохранены.'**
  String get sessionExpired;

  /// No description provided for @openSettings.
  ///
  /// In ru, this message translates to:
  /// **'Настройки'**
  String get openSettings;

  /// No description provided for @locationDeniedHelp.
  ///
  /// In ru, this message translates to:
  /// **'Доступ к геолокации выключен. Укажите адрес вручную или включите доступ в настройках.'**
  String get locationDeniedHelp;

  /// No description provided for @noBatchesForFilters.
  ///
  /// In ru, this message translates to:
  /// **'По выбранным фильтрам ничего не найдено.'**
  String get noBatchesForFilters;

  /// No description provided for @resetFilters.
  ///
  /// In ru, this message translates to:
  /// **'Сбросить фильтры'**
  String get resetFilters;

  /// No description provided for @blockedUsers.
  ///
  /// In ru, this message translates to:
  /// **'Заблокированные'**
  String get blockedUsers;

  /// No description provided for @noBlockedUsers.
  ///
  /// In ru, this message translates to:
  /// **'Вы никого не блокировали. Заблокированные продавцы не показываются в ленте и на карте.'**
  String get noBlockedUsers;

  /// No description provided for @blockedSince.
  ///
  /// In ru, this message translates to:
  /// **'с {date}'**
  String blockedSince(String date);

  /// No description provided for @unblock.
  ///
  /// In ru, this message translates to:
  /// **'Разблокировать'**
  String get unblock;

  /// No description provided for @blockUser.
  ///
  /// In ru, this message translates to:
  /// **'Заблокировать'**
  String get blockUser;

  /// No description provided for @blockUserQuestion.
  ///
  /// In ru, this message translates to:
  /// **'Заблокировать {name}?'**
  String blockUserQuestion(String name);

  /// No description provided for @blockUserDescription.
  ///
  /// In ru, this message translates to:
  /// **'Его блюда пропадут из вашей ленты и с карты. Разблокировать можно в профиле.'**
  String get blockUserDescription;

  /// No description provided for @reportTitle.
  ///
  /// In ru, this message translates to:
  /// **'Пожаловаться'**
  String get reportTitle;

  /// No description provided for @reportSpam.
  ///
  /// In ru, this message translates to:
  /// **'Спам'**
  String get reportSpam;

  /// No description provided for @reportUnsafeFood.
  ///
  /// In ru, this message translates to:
  /// **'Небезопасная еда'**
  String get reportUnsafeFood;

  /// No description provided for @reportRude.
  ///
  /// In ru, this message translates to:
  /// **'Грубое поведение'**
  String get reportRude;

  /// No description provided for @reportFake.
  ///
  /// In ru, this message translates to:
  /// **'Ненастоящее объявление'**
  String get reportFake;

  /// No description provided for @reportOther.
  ///
  /// In ru, this message translates to:
  /// **'Другое'**
  String get reportOther;

  /// No description provided for @reportPickReason.
  ///
  /// In ru, this message translates to:
  /// **'Выберите причину.'**
  String get reportPickReason;

  /// No description provided for @reportCommentHint.
  ///
  /// In ru, this message translates to:
  /// **'Что случилось? (необязательно)'**
  String get reportCommentHint;

  /// No description provided for @reportSend.
  ///
  /// In ru, this message translates to:
  /// **'Отправить жалобу'**
  String get reportSend;

  /// No description provided for @reportSent.
  ///
  /// In ru, this message translates to:
  /// **'Жалоба отправлена. Спасибо!'**
  String get reportSent;

  /// No description provided for @reportFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось отправить. Попробуйте ещё раз.'**
  String get reportFailed;

  /// No description provided for @notificationsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Уведомления'**
  String get notificationsTitle;

  /// No description provided for @markAllRead.
  ///
  /// In ru, this message translates to:
  /// **'Прочитать все'**
  String get markAllRead;

  /// No description provided for @noNotifications.
  ///
  /// In ru, this message translates to:
  /// **'Пока ничего нет.'**
  String get noNotifications;

  /// No description provided for @notifOrderNew.
  ///
  /// In ru, this message translates to:
  /// **'Новая заявка: {title}'**
  String notifOrderNew(String title);

  /// No description provided for @notifOrderAccepted.
  ///
  /// In ru, this message translates to:
  /// **'Продавец принял заявку: {title}. Нажмите «Иду» в течение 15 минут.'**
  String notifOrderAccepted(String title);

  /// No description provided for @notifOrderDeclined.
  ///
  /// In ru, this message translates to:
  /// **'Продавец отклонил заявку: {title}'**
  String notifOrderDeclined(String title);

  /// No description provided for @notifOrderExtended.
  ///
  /// In ru, this message translates to:
  /// **'Продавец продлил ответ ещё на 10 минут: {title}'**
  String notifOrderExtended(String title);

  /// No description provided for @notifOrderOnTheWay.
  ///
  /// In ru, this message translates to:
  /// **'Покупатель идёт за заказом: {title}'**
  String notifOrderOnTheWay(String title);

  /// No description provided for @notifOrderCancelled.
  ///
  /// In ru, this message translates to:
  /// **'Покупатель отменил заказ: {title}'**
  String notifOrderCancelled(String title);

  /// No description provided for @notifOrderCompleted.
  ///
  /// In ru, this message translates to:
  /// **'Заказ выдан: {title}'**
  String notifOrderCompleted(String title);

  /// No description provided for @notifOrderNoShow.
  ///
  /// In ru, this message translates to:
  /// **'Продавец отметил, что вы не пришли: {title}'**
  String notifOrderNoShow(String title);

  /// No description provided for @notifOrderExpired.
  ///
  /// In ru, this message translates to:
  /// **'Время вышло, заказ закрыт: {title}'**
  String notifOrderExpired(String title);

  /// No description provided for @reviewTitle.
  ///
  /// In ru, this message translates to:
  /// **'Оцените заказ'**
  String get reviewTitle;

  /// No description provided for @reviewPickRating.
  ///
  /// In ru, this message translates to:
  /// **'Поставьте оценку от 1 до 5.'**
  String get reviewPickRating;

  /// No description provided for @reviewCommentHint.
  ///
  /// In ru, this message translates to:
  /// **'Комментарий (необязательно)'**
  String get reviewCommentHint;

  /// No description provided for @reviewSend.
  ///
  /// In ru, this message translates to:
  /// **'Отправить отзыв'**
  String get reviewSend;

  /// No description provided for @reviewLeave.
  ///
  /// In ru, this message translates to:
  /// **'Оставить отзыв'**
  String get reviewLeave;

  /// No description provided for @reviewThanks.
  ///
  /// In ru, this message translates to:
  /// **'Спасибо за отзыв!'**
  String get reviewThanks;

  /// No description provided for @reviewsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Отзывы'**
  String get reviewsTitle;

  /// No description provided for @noReviewsYet.
  ///
  /// In ru, this message translates to:
  /// **'Отзывов пока нет.'**
  String get noReviewsYet;

  /// No description provided for @settingsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Настройки'**
  String get settingsTitle;

  /// No description provided for @appLanguage.
  ///
  /// In ru, this message translates to:
  /// **'Язык приложения'**
  String get appLanguage;

  /// No description provided for @favoriteSellers.
  ///
  /// In ru, this message translates to:
  /// **'Избранные продавцы'**
  String get favoriteSellers;

  /// No description provided for @noFavorites.
  ///
  /// In ru, this message translates to:
  /// **'Здесь появятся продавцы, которых вы отметили сердечком.'**
  String get noFavorites;

  /// No description provided for @deleteAccount.
  ///
  /// In ru, this message translates to:
  /// **'Удалить аккаунт'**
  String get deleteAccount;

  /// No description provided for @deleteAccountWarning.
  ///
  /// In ru, this message translates to:
  /// **'Это действие нельзя отменить.'**
  String get deleteAccountWarning;

  /// No description provided for @deleteAccountWhat.
  ///
  /// In ru, this message translates to:
  /// **'Исчезнут профиль, избранное и ваши блюда. Ваши отзывы останутся без имени.'**
  String get deleteAccountWhat;

  /// No description provided for @deleteAccountConfirm.
  ///
  /// In ru, this message translates to:
  /// **'Я понимаю, что данные нельзя будет восстановить'**
  String get deleteAccountConfirm;

  /// No description provided for @keepAccount.
  ///
  /// In ru, this message translates to:
  /// **'Оставить аккаунт'**
  String get keepAccount;

  /// No description provided for @deleteBlockedByOrders.
  ///
  /// In ru, this message translates to:
  /// **'Сначала завершите или отмените активные заказы.'**
  String get deleteBlockedByOrders;

  /// No description provided for @chatsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Чаты'**
  String get chatsTitle;

  /// No description provided for @noChats.
  ///
  /// In ru, this message translates to:
  /// **'Чат появляется, когда вы заказываете или принимаете заказ.'**
  String get noChats;

  /// No description provided for @openChat.
  ///
  /// In ru, this message translates to:
  /// **'Открыть чат'**
  String get openChat;

  /// No description provided for @chatEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Напишите первое сообщение.'**
  String get chatEmpty;

  /// No description provided for @chatClosed.
  ///
  /// In ru, this message translates to:
  /// **'Заказ закрыт — писать больше нельзя.'**
  String get chatClosed;

  /// No description provided for @chatMessageHint.
  ///
  /// In ru, this message translates to:
  /// **'Сообщение'**
  String get chatMessageHint;

  /// No description provided for @chatSend.
  ///
  /// In ru, this message translates to:
  /// **'Отправить'**
  String get chatSend;

  /// No description provided for @chatNotSent.
  ///
  /// In ru, this message translates to:
  /// **'Не отправлено.'**
  String get chatNotSent;

  /// No description provided for @chatRetry.
  ///
  /// In ru, this message translates to:
  /// **'Повторить'**
  String get chatRetry;

  /// No description provided for @chatTooLong.
  ///
  /// In ru, this message translates to:
  /// **'Сообщение длиннее {max} символов ({count}/{max})'**
  String chatTooLong(int count, int max);

  /// No description provided for @quickComeIn10.
  ///
  /// In ru, this message translates to:
  /// **'Я подойду через 10 минут'**
  String get quickComeIn10;

  /// No description provided for @quickWhereFind.
  ///
  /// In ru, this message translates to:
  /// **'Где вас найти?'**
  String get quickWhereFind;

  /// No description provided for @quickIsReady.
  ///
  /// In ru, this message translates to:
  /// **'Заказ уже готов?'**
  String get quickIsReady;

  /// No description provided for @quickReadyWaiting.
  ///
  /// In ru, this message translates to:
  /// **'Заказ готов, жду у подъезда'**
  String get quickReadyWaiting;

  /// No description provided for @notifChatMessage.
  ///
  /// In ru, this message translates to:
  /// **'Сообщение: {text}'**
  String notifChatMessage(String text);

  /// No description provided for @open.
  ///
  /// In ru, this message translates to:
  /// **'Открыть'**
  String get open;

  /// No description provided for @notifAskTitle.
  ///
  /// In ru, this message translates to:
  /// **'Включить уведомления?'**
  String get notifAskTitle;

  /// No description provided for @notifAskBody.
  ///
  /// In ru, this message translates to:
  /// **'Мы сообщим, когда продавец ответит на заявку и когда пора идти за заказом. Больше ничего.'**
  String get notifAskBody;

  /// No description provided for @notifAskLater.
  ///
  /// In ru, this message translates to:
  /// **'Позже'**
  String get notifAskLater;

  /// No description provided for @notifAskEnable.
  ///
  /// In ru, this message translates to:
  /// **'Включить'**
  String get notifAskEnable;

  /// No description provided for @notifStatusOn.
  ///
  /// In ru, this message translates to:
  /// **'Включены'**
  String get notifStatusOn;

  /// No description provided for @notifStatusOff.
  ///
  /// In ru, this message translates to:
  /// **'Выключены — вы не узнаете об ответе продавца'**
  String get notifStatusOff;

  /// No description provided for @titleLengthError.
  ///
  /// In ru, this message translates to:
  /// **'Название: от 3 до 60 символов'**
  String get titleLengthError;

  /// No description provided for @priceInvalidError.
  ///
  /// In ru, this message translates to:
  /// **'Цена: целое число от 1 сом'**
  String get priceInvalidError;

  /// No description provided for @portionsInvalidError.
  ///
  /// In ru, this message translates to:
  /// **'Порции: целое число от 1'**
  String get portionsInvalidError;

  /// No description provided for @tooLongError.
  ///
  /// In ru, this message translates to:
  /// **'Слишком длинный текст'**
  String get tooLongError;

  /// No description provided for @rulesAndPrivacy.
  ///
  /// In ru, this message translates to:
  /// **'Правила и конфиденциальность'**
  String get rulesAndPrivacy;

  /// No description provided for @rulesTab.
  ///
  /// In ru, this message translates to:
  /// **'Правила'**
  String get rulesTab;

  /// No description provided for @privacyTab.
  ///
  /// In ru, this message translates to:
  /// **'Данные'**
  String get privacyTab;

  /// No description provided for @helpTitle.
  ///
  /// In ru, this message translates to:
  /// **'Помощь'**
  String get helpTitle;

  /// No description provided for @helpIntro.
  ///
  /// In ru, this message translates to:
  /// **'Что-то пошло не так или есть вопрос? Напишите нам — отвечаем в течение дня.'**
  String get helpIntro;

  /// No description provided for @consentTitle.
  ///
  /// In ru, this message translates to:
  /// **'Добро пожаловать'**
  String get consentTitle;

  /// No description provided for @consentIntro.
  ///
  /// In ru, this message translates to:
  /// **'Прежде чем начать, прочитайте правила сервиса и как мы обращаемся с данными.'**
  String get consentIntro;

  /// No description provided for @consentAgree.
  ///
  /// In ru, this message translates to:
  /// **'Я принимаю правила и политику конфиденциальности'**
  String get consentAgree;

  /// No description provided for @consentContinue.
  ///
  /// In ru, this message translates to:
  /// **'Продолжить'**
  String get consentContinue;

  /// No description provided for @batchPaused.
  ///
  /// In ru, this message translates to:
  /// **'Приостановлено'**
  String get batchPaused;

  /// No description provided for @manageBatch.
  ///
  /// In ru, this message translates to:
  /// **'Управление блюдом'**
  String get manageBatch;

  /// No description provided for @editBatch.
  ///
  /// In ru, this message translates to:
  /// **'Редактировать'**
  String get editBatch;

  /// No description provided for @pauseBatch.
  ///
  /// In ru, this message translates to:
  /// **'Поставить на паузу'**
  String get pauseBatch;

  /// No description provided for @pauseBatchHint.
  ///
  /// In ru, this message translates to:
  /// **'Блюдо скроется из ленты, новые заявки не придут.'**
  String get pauseBatchHint;

  /// No description provided for @resumeBatch.
  ///
  /// In ru, this message translates to:
  /// **'Возобновить'**
  String get resumeBatch;

  /// No description provided for @resumeBatchHint.
  ///
  /// In ru, this message translates to:
  /// **'Блюдо снова появится в ленте.'**
  String get resumeBatchHint;

  /// No description provided for @editBatchTitle.
  ///
  /// In ru, this message translates to:
  /// **'Редактирование блюда'**
  String get editBatchTitle;

  /// No description provided for @editBatchNote.
  ///
  /// In ru, this message translates to:
  /// **'Количество порций изменить нельзя. Уже созданные заказы сохранят прежнюю цену.'**
  String get editBatchNote;

  /// No description provided for @batchSaved.
  ///
  /// In ru, this message translates to:
  /// **'Сохранено'**
  String get batchSaved;

  /// No description provided for @noCommentsYet.
  ///
  /// In ru, this message translates to:
  /// **'Пока нет комментариев'**
  String get noCommentsYet;

  /// No description provided for @activeOrderPending.
  ///
  /// In ru, this message translates to:
  /// **'Ждём ответа продавца'**
  String get activeOrderPending;

  /// No description provided for @activeOrderAccepted.
  ///
  /// In ru, this message translates to:
  /// **'Продавец принял — нажмите «Иду»'**
  String get activeOrderAccepted;

  /// No description provided for @activeOrderOnTheWay.
  ///
  /// In ru, this message translates to:
  /// **'Вы идёте за заказом'**
  String get activeOrderOnTheWay;

  /// No description provided for @activeOrdersMore.
  ///
  /// In ru, this message translates to:
  /// **'+{count}'**
  String activeOrdersMore(int count);

  /// No description provided for @incomingOrderOne.
  ///
  /// In ru, this message translates to:
  /// **'Новая заявка — ответьте в течение 10 минут'**
  String get incomingOrderOne;

  /// No description provided for @incomingOrdersMany.
  ///
  /// In ru, this message translates to:
  /// **'Новых заявок: {count}'**
  String incomingOrdersMany(int count);

  /// No description provided for @incomingOrderLine.
  ///
  /// In ru, this message translates to:
  /// **'{buyer} · {title} × {qty}'**
  String incomingOrderLine(String buyer, String title, int qty);

  /// No description provided for @batchUnavailable.
  ///
  /// In ru, this message translates to:
  /// **'Недоступно'**
  String get batchUnavailable;

  /// No description provided for @radiusAny.
  ///
  /// In ru, this message translates to:
  /// **'Любое'**
  String get radiusAny;

  /// No description provided for @radiusLabel.
  ///
  /// In ru, this message translates to:
  /// **'Радиус'**
  String get radiusLabel;

  /// No description provided for @showMore.
  ///
  /// In ru, this message translates to:
  /// **'Показать ещё'**
  String get showMore;

  /// No description provided for @errNetwork.
  ///
  /// In ru, this message translates to:
  /// **'Нет соединения с интернетом. Проверьте сеть и повторите.'**
  String get errNetwork;

  /// No description provided for @errTimeout.
  ///
  /// In ru, this message translates to:
  /// **'Сервер долго не отвечает. Попробуйте ещё раз.'**
  String get errTimeout;

  /// No description provided for @errPermission.
  ///
  /// In ru, this message translates to:
  /// **'Нет доступа к этим данным. Войдите заново или обратитесь в поддержку.'**
  String get errPermission;

  /// No description provided for @errIndexBuilding.
  ///
  /// In ru, this message translates to:
  /// **'Обновляем данные — это займёт пару минут. Попробуйте чуть позже.'**
  String get errIndexBuilding;

  /// No description provided for @errNotFound.
  ///
  /// In ru, this message translates to:
  /// **'Ничего не найдено — возможно, это уже удалено.'**
  String get errNotFound;

  /// No description provided for @errTooMany.
  ///
  /// In ru, this message translates to:
  /// **'Слишком много попыток. Подождите немного и повторите.'**
  String get errTooMany;

  /// No description provided for @errLocationDisabled.
  ///
  /// In ru, this message translates to:
  /// **'Геолокация выключена. Включите её в настройках телефона.'**
  String get errLocationDisabled;

  /// No description provided for @errLocationDenied.
  ///
  /// In ru, this message translates to:
  /// **'Нет доступа к геолокации. Разрешите его в настройках приложения.'**
  String get errLocationDenied;

  /// No description provided for @errOutOfStock.
  ///
  /// In ru, this message translates to:
  /// **'Столько порций уже не осталось.'**
  String get errOutOfStock;

  /// No description provided for @errInvalidCode.
  ///
  /// In ru, this message translates to:
  /// **'Неверный код. Проверьте и введите ещё раз.'**
  String get errInvalidCode;

  /// No description provided for @errCodeExpired.
  ///
  /// In ru, this message translates to:
  /// **'Код устарел. Запросите новый.'**
  String get errCodeExpired;

  /// No description provided for @errInvalidPhone.
  ///
  /// In ru, this message translates to:
  /// **'Неверный номер телефона.'**
  String get errInvalidPhone;

  /// No description provided for @errAuth.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось войти. Попробуйте ещё раз.'**
  String get errAuth;

  /// No description provided for @errServer.
  ///
  /// In ru, this message translates to:
  /// **'Что-то пошло не так на сервере. Попробуйте позже.'**
  String get errServer;

  /// No description provided for @errUnknown.
  ///
  /// In ru, this message translates to:
  /// **'Что-то пошло не так. Попробуйте ещё раз.'**
  String get errUnknown;

  /// No description provided for @errFillRequired.
  ///
  /// In ru, this message translates to:
  /// **'Заполните все обязательные поля.'**
  String get errFillRequired;

  /// No description provided for @startConversation.
  ///
  /// In ru, this message translates to:
  /// **'Начните обсуждение.'**
  String get startConversation;

  /// No description provided for @selectAction.
  ///
  /// In ru, this message translates to:
  /// **'Выбрать'**
  String get selectAction;

  /// No description provided for @mapsKeyMissing.
  ///
  /// In ru, this message translates to:
  /// **'Не задан ключ Google Maps (GOOGLE_MAPS_API_KEY).'**
  String get mapsKeyMissing;

  /// No description provided for @searchAddressHint.
  ///
  /// In ru, this message translates to:
  /// **'Поиск адреса или места'**
  String get searchAddressHint;

  /// No description provided for @changeOnMap.
  ///
  /// In ru, this message translates to:
  /// **'Изменить на карте'**
  String get changeOnMap;

  /// No description provided for @errOwnDish.
  ///
  /// In ru, this message translates to:
  /// **'Нельзя заказать своё блюдо.'**
  String get errOwnDish;

  /// No description provided for @ownDishLabel.
  ///
  /// In ru, this message translates to:
  /// **'Это ваше блюдо'**
  String get ownDishLabel;

  /// No description provided for @addDish.
  ///
  /// In ru, this message translates to:
  /// **'Добавить блюдо'**
  String get addDish;

  /// No description provided for @addCover.
  ///
  /// In ru, this message translates to:
  /// **'Добавить обложку'**
  String get addCover;

  /// No description provided for @changeCover.
  ///
  /// In ru, this message translates to:
  /// **'Сменить обложку'**
  String get changeCover;

  /// No description provided for @coverHint.
  ///
  /// In ru, this message translates to:
  /// **'Фото кухни или мастерской'**
  String get coverHint;

  /// No description provided for @bioPlaceholder.
  ///
  /// In ru, this message translates to:
  /// **'Расскажите о себе и своей кухне'**
  String get bioPlaceholder;

  /// No description provided for @editShort.
  ///
  /// In ru, this message translates to:
  /// **'Редактировать'**
  String get editShort;

  /// No description provided for @appearance.
  ///
  /// In ru, this message translates to:
  /// **'Оформление'**
  String get appearance;

  /// No description provided for @themeSystem.
  ///
  /// In ru, this message translates to:
  /// **'Как в системе'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In ru, this message translates to:
  /// **'Светлая'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In ru, this message translates to:
  /// **'Тёмная'**
  String get themeDark;

  /// No description provided for @shareDish.
  ///
  /// In ru, this message translates to:
  /// **'Поделиться'**
  String get shareDish;

  /// No description provided for @shareDishMessage.
  ///
  /// In ru, this message translates to:
  /// **'🍲 {title} — {price}\nОт {seller} на Koshuna: домашняя еда по соседству'**
  String shareDishMessage(String title, String price, String seller);

  /// No description provided for @chatPhoto.
  ///
  /// In ru, this message translates to:
  /// **'Фото'**
  String get chatPhoto;

  /// No description provided for @chatCamera.
  ///
  /// In ru, this message translates to:
  /// **'Камера'**
  String get chatCamera;

  /// No description provided for @chatGallery.
  ///
  /// In ru, this message translates to:
  /// **'Галерея'**
  String get chatGallery;

  /// No description provided for @chatAttach.
  ///
  /// In ru, this message translates to:
  /// **'Прикрепить фото (например, чек)'**
  String get chatAttach;

  /// No description provided for @chatPhotoFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось загрузить фото'**
  String get chatPhotoFailed;

  /// No description provided for @photoCamera.
  ///
  /// In ru, this message translates to:
  /// **'Сделать фото'**
  String get photoCamera;

  /// No description provided for @photoGallery.
  ///
  /// In ru, this message translates to:
  /// **'Выбрать из галереи'**
  String get photoGallery;

  /// No description provided for @paymentQrTitle.
  ///
  /// In ru, this message translates to:
  /// **'QR для оплаты'**
  String get paymentQrTitle;

  /// No description provided for @paymentQrSellerHint.
  ///
  /// In ru, this message translates to:
  /// **'Загрузите QR-код вашего банка или кошелька (Mbank, Optima, О!Деньги и др.). Покупатель увидит его в заказе и в чате, оплатит и отправит чек фото в чат.'**
  String get paymentQrSellerHint;

  /// No description provided for @paymentQrUpload.
  ///
  /// In ru, this message translates to:
  /// **'Загрузить QR'**
  String get paymentQrUpload;

  /// No description provided for @paymentQrReplace.
  ///
  /// In ru, this message translates to:
  /// **'Заменить QR'**
  String get paymentQrReplace;

  /// No description provided for @paymentQrPay.
  ///
  /// In ru, this message translates to:
  /// **'Оплатить по QR'**
  String get paymentQrPay;

  /// No description provided for @paymentQrBuyerHint.
  ///
  /// In ru, this message translates to:
  /// **'Отсканируйте QR в банковском приложении, затем отправьте чек продавцу в чат.'**
  String get paymentQrBuyerHint;

  /// No description provided for @paymentQrMissing.
  ///
  /// In ru, this message translates to:
  /// **'Продавец ещё не добавил QR. Спросите о способе оплаты в чате.'**
  String get paymentQrMissing;

  /// No description provided for @close.
  ///
  /// In ru, this message translates to:
  /// **'Закрыть'**
  String get close;

  /// No description provided for @appLockTitle.
  ///
  /// In ru, this message translates to:
  /// **'Вход по Face ID / отпечатку'**
  String get appLockTitle;

  /// No description provided for @appLockSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Запрашивать при открытии приложения'**
  String get appLockSubtitle;

  /// No description provided for @appLockReason.
  ///
  /// In ru, this message translates to:
  /// **'Подтвердите, что это вы, чтобы открыть Koshuna'**
  String get appLockReason;

  /// No description provided for @appLockUnlock.
  ///
  /// In ru, this message translates to:
  /// **'Разблокировать'**
  String get appLockUnlock;

  /// No description provided for @appLockLocked.
  ///
  /// In ru, this message translates to:
  /// **'Приложение заблокировано'**
  String get appLockLocked;

  /// No description provided for @deliverySwitch.
  ///
  /// In ru, this message translates to:
  /// **'С доставкой'**
  String get deliverySwitch;

  /// No description provided for @deliverySwitchHint.
  ///
  /// In ru, this message translates to:
  /// **'Если выключено — только самовывоз'**
  String get deliverySwitchHint;

  /// No description provided for @deliveryRadiusLabel.
  ///
  /// In ru, this message translates to:
  /// **'Радиус доставки'**
  String get deliveryRadiusLabel;

  /// No description provided for @deliveryRadiusSuffix.
  ///
  /// In ru, this message translates to:
  /// **'м'**
  String get deliveryRadiusSuffix;

  /// No description provided for @deliveryRadiusError.
  ///
  /// In ru, this message translates to:
  /// **'Укажите радиус от 100 до 30000 м'**
  String get deliveryRadiusError;

  /// No description provided for @deliveryPickupOnly.
  ///
  /// In ru, this message translates to:
  /// **'Самовывоз'**
  String get deliveryPickupOnly;

  /// No description provided for @deliveryUpTo.
  ///
  /// In ru, this message translates to:
  /// **'Доставка до {km}'**
  String deliveryUpTo(String km);

  /// No description provided for @ingredientsLabel.
  ///
  /// In ru, this message translates to:
  /// **'Состав / ингредиенты'**
  String get ingredientsLabel;

  /// No description provided for @ingredientsError.
  ///
  /// In ru, this message translates to:
  /// **'Укажите состав (от 3 символов)'**
  String get ingredientsError;

  /// No description provided for @portionGramsLabel.
  ///
  /// In ru, this message translates to:
  /// **'Порция, г'**
  String get portionGramsLabel;

  /// No description provided for @portionGramsError.
  ///
  /// In ru, this message translates to:
  /// **'Вес порции: 10–5000 г'**
  String get portionGramsError;

  /// No description provided for @caloriesLabel.
  ///
  /// In ru, this message translates to:
  /// **'Ккал на 100 г'**
  String get caloriesLabel;

  /// No description provided for @caloriesError.
  ///
  /// In ru, this message translates to:
  /// **'От 1 до 900 ккал'**
  String get caloriesError;

  /// No description provided for @dietaryTitle.
  ///
  /// In ru, this message translates to:
  /// **'Диетические метки'**
  String get dietaryTitle;

  /// No description provided for @allergensTitle.
  ///
  /// In ru, this message translates to:
  /// **'Аллергены (содержит)'**
  String get allergensTitle;

  /// No description provided for @tagHalal.
  ///
  /// In ru, this message translates to:
  /// **'Халяль'**
  String get tagHalal;

  /// No description provided for @tagVegetarian.
  ///
  /// In ru, this message translates to:
  /// **'Вегетарианское'**
  String get tagVegetarian;

  /// No description provided for @tagVegan.
  ///
  /// In ru, this message translates to:
  /// **'Веганское'**
  String get tagVegan;

  /// No description provided for @tagGlutenFree.
  ///
  /// In ru, this message translates to:
  /// **'Без глютена'**
  String get tagGlutenFree;

  /// No description provided for @tagLactoseFree.
  ///
  /// In ru, this message translates to:
  /// **'Без лактозы'**
  String get tagLactoseFree;

  /// No description provided for @tagSugarFree.
  ///
  /// In ru, this message translates to:
  /// **'Без сахара'**
  String get tagSugarFree;

  /// No description provided for @allergenGluten.
  ///
  /// In ru, this message translates to:
  /// **'Глютен'**
  String get allergenGluten;

  /// No description provided for @allergenMilk.
  ///
  /// In ru, this message translates to:
  /// **'Молоко'**
  String get allergenMilk;

  /// No description provided for @allergenEggs.
  ///
  /// In ru, this message translates to:
  /// **'Яйца'**
  String get allergenEggs;

  /// No description provided for @allergenNuts.
  ///
  /// In ru, this message translates to:
  /// **'Орехи'**
  String get allergenNuts;

  /// No description provided for @allergenPeanuts.
  ///
  /// In ru, this message translates to:
  /// **'Арахис'**
  String get allergenPeanuts;

  /// No description provided for @allergenFish.
  ///
  /// In ru, this message translates to:
  /// **'Рыба'**
  String get allergenFish;

  /// No description provided for @allergenShellfish.
  ///
  /// In ru, this message translates to:
  /// **'Морепродукты'**
  String get allergenShellfish;

  /// No description provided for @allergenSoy.
  ///
  /// In ru, this message translates to:
  /// **'Соя'**
  String get allergenSoy;

  /// No description provided for @allergenSesame.
  ///
  /// In ru, this message translates to:
  /// **'Кунжут'**
  String get allergenSesame;

  /// No description provided for @addonsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Дополнения'**
  String get addonsTitle;

  /// No description provided for @addonsHint.
  ///
  /// In ru, this message translates to:
  /// **'Например: сметана, сухарики'**
  String get addonsHint;

  /// No description provided for @addonName.
  ///
  /// In ru, this message translates to:
  /// **'Название'**
  String get addonName;

  /// No description provided for @addonPrice.
  ///
  /// In ru, this message translates to:
  /// **'Цена'**
  String get addonPrice;

  /// No description provided for @addonAdd.
  ///
  /// In ru, this message translates to:
  /// **'Добавить дополнение'**
  String get addonAdd;

  /// No description provided for @addonError.
  ///
  /// In ru, this message translates to:
  /// **'Укажите название и цену дополнения'**
  String get addonError;

  /// No description provided for @readyAt.
  ///
  /// In ru, this message translates to:
  /// **'Будет готово'**
  String get readyAt;

  /// No description provided for @portionView.
  ///
  /// In ru, this message translates to:
  /// **'Порция'**
  String get portionView;

  /// No description provided for @gramsUnit.
  ///
  /// In ru, this message translates to:
  /// **'г'**
  String get gramsUnit;

  /// No description provided for @ingredientsView.
  ///
  /// In ru, this message translates to:
  /// **'Состав'**
  String get ingredientsView;

  /// No description provided for @caloriesView.
  ///
  /// In ru, this message translates to:
  /// **'{kcal} ккал на 100 г'**
  String caloriesView(String kcal);

  /// No description provided for @caloriesPerPortion.
  ///
  /// In ru, this message translates to:
  /// **'≈ {kcal} ккал на порцию'**
  String caloriesPerPortion(String kcal);

  /// No description provided for @packagingNotice.
  ///
  /// In ru, this message translates to:
  /// **'Цена должна включать стоимость тары (контейнер, пакет, коробка). Покупатель платит только указанную цену.'**
  String get packagingNotice;

  /// No description provided for @packagingConfirm.
  ///
  /// In ru, this message translates to:
  /// **'Я учёл(а) стоимость тары в цене'**
  String get packagingConfirm;

  /// No description provided for @packagingRequired.
  ///
  /// In ru, this message translates to:
  /// **'Подтвердите, что цена включает тару'**
  String get packagingRequired;

  /// No description provided for @fulfillmentPickup.
  ///
  /// In ru, this message translates to:
  /// **'Самовывоз'**
  String get fulfillmentPickup;

  /// No description provided for @fulfillmentDelivery.
  ///
  /// In ru, this message translates to:
  /// **'Доставка'**
  String get fulfillmentDelivery;

  /// No description provided for @deliveryAddressLabel.
  ///
  /// In ru, this message translates to:
  /// **'Адрес доставки'**
  String get deliveryAddressLabel;

  /// No description provided for @deliveryAddressChoose.
  ///
  /// In ru, this message translates to:
  /// **'Выбрать адрес на карте'**
  String get deliveryAddressChoose;

  /// No description provided for @deliveryAddressRequired.
  ///
  /// In ru, this message translates to:
  /// **'Укажите адрес доставки'**
  String get deliveryAddressRequired;

  /// No description provided for @deliveryDistance.
  ///
  /// In ru, this message translates to:
  /// **'{km} от продавца'**
  String deliveryDistance(String km);

  /// No description provided for @deliveryOutOfRange.
  ///
  /// In ru, this message translates to:
  /// **'Адрес вне радиуса доставки (до {km})'**
  String deliveryOutOfRange(String km);

  /// No description provided for @orderDeliveryTo.
  ///
  /// In ru, this message translates to:
  /// **'Доставка по адресу'**
  String get orderDeliveryTo;

  /// No description provided for @orderPickupLabel.
  ///
  /// In ru, this message translates to:
  /// **'Самовывоз'**
  String get orderPickupLabel;

  /// No description provided for @orderAddonsTotal.
  ///
  /// In ru, this message translates to:
  /// **'Дополнения'**
  String get orderAddonsTotal;

  /// No description provided for @deliveryFeeLabel.
  ///
  /// In ru, this message translates to:
  /// **'Стоимость доставки'**
  String get deliveryFeeLabel;

  /// No description provided for @deliveryFree.
  ///
  /// In ru, this message translates to:
  /// **'бесплатно'**
  String get deliveryFree;

  /// No description provided for @editPhotoRequired.
  ///
  /// In ru, this message translates to:
  /// **'Нужно хотя бы одно фото'**
  String get editPhotoRequired;

  /// No description provided for @editQuantityLabel.
  ///
  /// In ru, this message translates to:
  /// **'Порций всего'**
  String get editQuantityLabel;

  /// No description provided for @editQuantityHint.
  ///
  /// In ru, this message translates to:
  /// **'Уже заказано или продано: {n}'**
  String editQuantityHint(String n);

  /// No description provided for @editQuantityError.
  ///
  /// In ru, this message translates to:
  /// **'От {n} до 500'**
  String editQuantityError(String n);

  /// No description provided for @editPickupUnchanged.
  ///
  /// In ru, this message translates to:
  /// **'Не менять (нажмите, чтобы выбрать новый)'**
  String get editPickupUnchanged;

  /// No description provided for @dishStatusTitle.
  ///
  /// In ru, this message translates to:
  /// **'Статус блюда'**
  String get dishStatusTitle;

  /// No description provided for @stageScheduled.
  ///
  /// In ru, this message translates to:
  /// **'Запланировано'**
  String get stageScheduled;

  /// No description provided for @stageCooking.
  ///
  /// In ru, this message translates to:
  /// **'Готовится'**
  String get stageCooking;

  /// No description provided for @stageReady.
  ///
  /// In ru, this message translates to:
  /// **'Готово'**
  String get stageReady;

  /// No description provided for @stageSoldOut.
  ///
  /// In ru, this message translates to:
  /// **'Распродано'**
  String get stageSoldOut;

  /// No description provided for @stagePaused.
  ///
  /// In ru, this message translates to:
  /// **'Продавец приостановил продажу'**
  String get stagePaused;

  /// No description provided for @stageActionCooking.
  ///
  /// In ru, this message translates to:
  /// **'Начал готовить'**
  String get stageActionCooking;

  /// No description provided for @stageActionReady.
  ///
  /// In ru, this message translates to:
  /// **'Готово — можно забирать'**
  String get stageActionReady;

  /// No description provided for @stageActionSoldOut.
  ///
  /// In ru, this message translates to:
  /// **'Всё раздал'**
  String get stageActionSoldOut;

  /// No description provided for @stageBack.
  ///
  /// In ru, this message translates to:
  /// **'Вернуть на этап «{name}»'**
  String stageBack(String name);

  /// No description provided for @notifBatchCooking.
  ///
  /// In ru, this message translates to:
  /// **'Продавец начал готовить: {title}'**
  String notifBatchCooking(String title);

  /// No description provided for @notifBatchReady.
  ///
  /// In ru, this message translates to:
  /// **'Готово, можно забирать: {title}'**
  String notifBatchReady(String title);

  /// No description provided for @repeatDish.
  ///
  /// In ru, this message translates to:
  /// **'Повторить прошлое блюдо'**
  String get repeatDish;

  /// No description provided for @repeatDishTitle.
  ///
  /// In ru, this message translates to:
  /// **'Выберите блюдо'**
  String get repeatDishTitle;

  /// No description provided for @repeatDishEmpty.
  ///
  /// In ru, this message translates to:
  /// **'У вас пока нет опубликованных блюд'**
  String get repeatDishEmpty;

  /// No description provided for @photoRequiredHint.
  ///
  /// In ru, this message translates to:
  /// **'Нужно хотя бы одно фото. Блюдо ещё не готово? Сфотографируйте кухню или ингредиенты: покажите, где и из чего вы готовите. Фото готового блюда добавите позже.'**
  String get photoRequiredHint;

  /// No description provided for @photoRequiredError.
  ///
  /// In ru, this message translates to:
  /// **'Добавьте хотя бы одно фото: кухни, ингредиентов или блюда'**
  String get photoRequiredError;

  /// No description provided for @photoPlaceholderText.
  ///
  /// In ru, this message translates to:
  /// **'Фото появится, когда блюдо приготовят'**
  String get photoPlaceholderText;

  /// No description provided for @readyPhotoTitle.
  ///
  /// In ru, this message translates to:
  /// **'Добавьте фото готового блюда'**
  String get readyPhotoTitle;

  /// No description provided for @readyPhotoBody.
  ///
  /// In ru, this message translates to:
  /// **'Сейчас в карточке фото кухни или ингредиентов. Добавьте фото готового блюда: покупатели охотнее заказывают, когда видят результат.'**
  String get readyPhotoBody;

  /// No description provided for @readyPhotoAdd.
  ///
  /// In ru, this message translates to:
  /// **'Добавить фото'**
  String get readyPhotoAdd;

  /// No description provided for @readyPhotoLater.
  ///
  /// In ru, this message translates to:
  /// **'Позже'**
  String get readyPhotoLater;

  /// No description provided for @stageEta.
  ///
  /// In ru, this message translates to:
  /// **'Примерно будет готово: {time}'**
  String stageEta(String time);

  /// No description provided for @stageEtaLate.
  ///
  /// In ru, this message translates to:
  /// **'Ожидалось к {time}, продавец ещё готовит'**
  String stageEtaLate(String time);

  /// No description provided for @etaChange.
  ///
  /// In ru, this message translates to:
  /// **'Изменить время готовности'**
  String get etaChange;

  /// No description provided for @etaSheetTitle.
  ///
  /// In ru, this message translates to:
  /// **'Когда примерно будет готово?'**
  String get etaSheetTitle;

  /// No description provided for @etaIn15.
  ///
  /// In ru, this message translates to:
  /// **'Через 15 минут'**
  String get etaIn15;

  /// No description provided for @etaIn30.
  ///
  /// In ru, this message translates to:
  /// **'Через 30 минут'**
  String get etaIn30;

  /// No description provided for @etaIn1h.
  ///
  /// In ru, this message translates to:
  /// **'Через 1 час'**
  String get etaIn1h;

  /// No description provided for @etaIn2h.
  ///
  /// In ru, this message translates to:
  /// **'Через 2 часа'**
  String get etaIn2h;

  /// No description provided for @etaPick.
  ///
  /// In ru, this message translates to:
  /// **'Выбрать время'**
  String get etaPick;

  /// No description provided for @etaSkip.
  ///
  /// In ru, this message translates to:
  /// **'Пропустить'**
  String get etaSkip;

  /// No description provided for @notifBatchEta.
  ///
  /// In ru, this message translates to:
  /// **'Новое время готовности {time}: {title}'**
  String notifBatchEta(String time, String title);

  /// No description provided for @notifBatchEtaDue.
  ///
  /// In ru, this message translates to:
  /// **'Время готовности прошло. Отметьте статус: {title}'**
  String notifBatchEtaDue(String title);

  /// No description provided for @categoryFirst.
  ///
  /// In ru, this message translates to:
  /// **'Первое'**
  String get categoryFirst;

  /// No description provided for @categorySecond.
  ///
  /// In ru, this message translates to:
  /// **'Второе'**
  String get categorySecond;

  /// No description provided for @categorySoup.
  ///
  /// In ru, this message translates to:
  /// **'Суп'**
  String get categorySoup;

  /// No description provided for @categorySalad.
  ///
  /// In ru, this message translates to:
  /// **'Салат'**
  String get categorySalad;

  /// No description provided for @categoryPastry.
  ///
  /// In ru, this message translates to:
  /// **'Выпечка'**
  String get categoryPastry;

  /// No description provided for @categoryCake.
  ///
  /// In ru, this message translates to:
  /// **'Торт'**
  String get categoryCake;

  /// No description provided for @dishType.
  ///
  /// In ru, this message translates to:
  /// **'Тип блюда'**
  String get dishType;

  /// No description provided for @dishTypeRequired.
  ///
  /// In ru, this message translates to:
  /// **'Выберите тип блюда'**
  String get dishTypeRequired;

  /// No description provided for @filterStatusAll.
  ///
  /// In ru, this message translates to:
  /// **'Все статусы'**
  String get filterStatusAll;

  /// No description provided for @filterStatusPaused.
  ///
  /// In ru, this message translates to:
  /// **'Приостановлено'**
  String get filterStatusPaused;

  /// No description provided for @distanceM.
  ///
  /// In ru, this message translates to:
  /// **'{value} м'**
  String distanceM(String value);

  /// No description provided for @distanceKm.
  ///
  /// In ru, this message translates to:
  /// **'{value} км'**
  String distanceKm(String value);

  /// No description provided for @follow.
  ///
  /// In ru, this message translates to:
  /// **'Подписаться'**
  String get follow;

  /// No description provided for @followingBtn.
  ///
  /// In ru, this message translates to:
  /// **'Вы подписаны'**
  String get followingBtn;

  /// No description provided for @unfollow.
  ///
  /// In ru, this message translates to:
  /// **'Отписаться'**
  String get unfollow;

  /// No description provided for @followersCount.
  ///
  /// In ru, this message translates to:
  /// **'Подписчиков: {count}'**
  String followersCount(int count);

  /// No description provided for @followingTitle.
  ///
  /// In ru, this message translates to:
  /// **'Подписки'**
  String get followingTitle;

  /// No description provided for @noFollowing.
  ///
  /// In ru, this message translates to:
  /// **'Вы пока ни на кого не подписаны. Откройте профиль продавца и нажмите «Подписаться».'**
  String get noFollowing;

  /// No description provided for @manageFollowing.
  ///
  /// In ru, this message translates to:
  /// **'Управление подписками'**
  String get manageFollowing;

  /// No description provided for @followingFeedEmpty.
  ///
  /// In ru, this message translates to:
  /// **'У продавцов, на которых вы подписаны, пока нет свежих блюд.'**
  String get followingFeedEmpty;

  /// No description provided for @followingFeedHint.
  ///
  /// In ru, this message translates to:
  /// **'Вы пока ни на кого не подписаны. Пока показываем популярное рядом: подпишитесь на продавцов, и здесь появятся их блюда.'**
  String get followingFeedHint;

  /// No description provided for @notifNewFollower.
  ///
  /// In ru, this message translates to:
  /// **'{name} подписался на вас'**
  String notifNewFollower(String name);

  /// No description provided for @notifFollowedNewDish.
  ///
  /// In ru, this message translates to:
  /// **'{seller} добавил новое блюдо: {title}'**
  String notifFollowedNewDish(String seller, String title);

  /// No description provided for @notifBatchDelayed.
  ///
  /// In ru, this message translates to:
  /// **'Блюдо задерживается, продавец ещё готовит: {title}'**
  String notifBatchDelayed(String title);

  /// No description provided for @orderFoodResponsibilityNote.
  ///
  /// In ru, this message translates to:
  /// **'Состав и аллергены уточняйте у продавца в чате. За качество и безопасность блюда отвечает продавец.'**
  String get orderFoodResponsibilityNote;

  /// No description provided for @feedEmptyHint.
  ///
  /// In ru, this message translates to:
  /// **'Как только соседи опубликуют блюда, они появятся здесь.'**
  String get feedEmptyHint;

  /// No description provided for @feedEmptyRefresh.
  ///
  /// In ru, this message translates to:
  /// **'Обновить'**
  String get feedEmptyRefresh;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ky', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ky':
      return AppLocalizationsKy();
    case 'ru':
      return AppLocalizationsRu();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
