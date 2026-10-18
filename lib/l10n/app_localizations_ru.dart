// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appName => 'Koshuna';

  @override
  String get feed => 'Лента';

  @override
  String get map => 'Карта';

  @override
  String get profile => 'Профиль';

  @override
  String get tryAgain => 'Повторить';

  @override
  String get soldOut => 'Распродано';

  @override
  String stockRemaining(int count) {
    return 'Осталось: $count';
  }

  @override
  String get justCooked => 'Только приготовлено';

  @override
  String get hot => 'Горячее';

  @override
  String get freshToday => 'Свежее сегодня';

  @override
  String get aging => 'Срок подходит';

  @override
  String get planned => 'Запланировано';

  @override
  String get cooking => 'Готовится';

  @override
  String get available => 'Доступно';

  @override
  String get confirmed => 'Подтверждён';

  @override
  String get pickedUp => 'Получен';

  @override
  String get cancelled => 'Отменён';

  @override
  String get categoryAll => 'Все';

  @override
  String get categoryMain => 'Основные блюда';

  @override
  String get categoryDessert => 'Десерты';

  @override
  String get categorySnack => 'Закуски';

  @override
  String get categoryDrink => 'Напитки';

  @override
  String get categoryOther => 'Другое';

  @override
  String get loginTagline => 'Домашняя еда от ваших соседей.';

  @override
  String get phoneNumber => 'Номер телефона';

  @override
  String get phoneHint => '+996 555 555 555';

  @override
  String get phoneFormatError => 'Введите номер в формате +996 555 123 456';

  @override
  String get phoneFormatHelp => '9 цифр без нуля в начале';

  @override
  String get codeLengthError => 'Введите 6 цифр из SMS';

  @override
  String get changeNumber => 'Изменить номер';

  @override
  String get sendCode => 'Отправить код';

  @override
  String get enterCode => 'Введите код';

  @override
  String get otpSentMessage => 'Мы отправили вам шестизначный код.';

  @override
  String get verify => 'Подтвердить';

  @override
  String get noBatchesNearby =>
      'Поблизости пока нет предложений — загляните позже!';

  @override
  String get availableOnly => 'Только доступные';

  @override
  String radiusKm(String value) {
    return '$value км';
  }

  @override
  String get you => 'Вы';

  @override
  String get signInForProfile => 'Войдите, чтобы открыть профиль.';

  @override
  String get sellerMode => 'Режим продавца';

  @override
  String get sellerModeSubtitle => 'Публикуйте блюда для соседей';

  @override
  String get publishNewBatch => 'Опубликовать новое блюдо';

  @override
  String get myBatches => 'Мои блюда';

  @override
  String get editProfile => 'Редактировать профиль';

  @override
  String get orderHistory => 'История заказов';

  @override
  String get viewPublicProfile => 'Открыть публичный профиль';

  @override
  String get signOut => 'Выйти';

  @override
  String get signOutQuestion => 'Выйти из аккаунта?';

  @override
  String get signOutDescription => 'Вы сможете войти снова в любое время.';

  @override
  String get cancel => 'Отмена';

  @override
  String get sellerProfile => 'Профиль продавца';

  @override
  String get sellerNotFound => 'Профиль этого продавца не найден.';

  @override
  String get neighbourhoodCook => 'Повар по соседству';

  @override
  String get kitchen => 'Кухня';

  @override
  String get availableNow => 'Доступно сейчас';

  @override
  String get nothingPublished =>
      'Сейчас ничего не опубликовано — загляните позже.';

  @override
  String get signInForOrders => 'Войдите, чтобы увидеть свои заказы.';

  @override
  String get noOrders => 'Заказов пока нет.';

  @override
  String orderQuantityPrice(int quantity, String price) {
    return '$quantity шт. · $price';
  }

  @override
  String get noPublishedBatches => 'Вы ещё не публиковали блюда.';

  @override
  String batchInventory(int remaining, int total) {
    return 'Осталось $remaining из $total';
  }

  @override
  String batchRemainingPrice(int remaining, String price) {
    return 'Осталось $remaining · $price';
  }

  @override
  String batchInventoryPrice(int remaining, int total, String price) {
    return 'Осталось $remaining из $total · $price';
  }

  @override
  String get profileUpdated => 'Профиль обновлён.';

  @override
  String get kitchenPhotos => 'Фотографии кухни';

  @override
  String get kitchenPhotosHint =>
      'Добавьте хотя бы одну фотографию — она помогает покупателям доверять вам.';

  @override
  String get name => 'Имя';

  @override
  String get email => 'Эл. почта';

  @override
  String get address => 'Адрес';

  @override
  String get bio => 'О себе';

  @override
  String get bioHint => 'Расскажите соседям немного о себе и своей кухне';

  @override
  String get saveChanges => 'Сохранить изменения';

  @override
  String get checkout => 'Оформление заказа';

  @override
  String priceEach(String price) {
    return '$price за штуку';
  }

  @override
  String total(String price) {
    return 'Итого: $price';
  }

  @override
  String get reserveFor15Minutes => 'Зарезервировать на 15 минут';

  @override
  String get holdExpired =>
      'Срок резерва истёк — откройте блюдо снова, чтобы повторить.';

  @override
  String holdActive(int minutes, String seconds) {
    return 'Зарезервировано на $minutes мин $seconds сек';
  }

  @override
  String get confirmCashPickup => 'Подтвердить заказ (оплата при получении)';

  @override
  String get nearby => 'Рядом';

  @override
  String sellerBy(String name) {
    return 'от $name';
  }

  @override
  String get preOrder => 'Предзаказ';

  @override
  String get orderNow => 'Заказать';

  @override
  String get comments => 'Комментарии';

  @override
  String get addComment => 'Добавить комментарий…';

  @override
  String get neighbour => 'Сосед';

  @override
  String get filmNewVideo => 'Снять новое видео';

  @override
  String get chooseFromLibrary => 'Выбрать из галереи';

  @override
  String get enableLocation => 'Включите геолокацию, чтобы опубликовать блюдо.';

  @override
  String get newBatch => 'Новое блюдо';

  @override
  String get title => 'Название';

  @override
  String get description => 'Описание';

  @override
  String get price => 'Цена';

  @override
  String get totalQuantity => 'Количество';

  @override
  String get availableFrom => 'Доступно с';

  @override
  String get publishBatch => 'Опубликовать блюдо';

  @override
  String get sameBuilding => 'В вашем доме';

  @override
  String get walkingDistance => 'Можно дойти пешком';

  @override
  String get aBitFurther => 'Немного дальше';

  @override
  String get orderStatusPending => 'Ждёт ответа';

  @override
  String get orderStatusAccepted => 'Принят';

  @override
  String get orderStatusDeclined => 'Отклонён';

  @override
  String get orderStatusOnTheWay => 'Иду';

  @override
  String get orderStatusCompleted => 'Завершён';

  @override
  String get orderStatusCancelled => 'Отменён';

  @override
  String get orderStatusExpired => 'Время истекло';

  @override
  String get orderStatusNoShow => 'Не пришёл';

  @override
  String get sendRequestToSeller => 'Отправить запрос продавцу';

  @override
  String get requestHint =>
      'Продавец ответит в течение 10 минут. Оплата при получении.';

  @override
  String get orderTitle => 'Заказ';

  @override
  String get waitingForSeller => 'Ждём ответа продавца';

  @override
  String answerWithin(String time) {
    return 'Ответ в течение $time';
  }

  @override
  String acceptedPressGo(String time) {
    return 'Продавец принял заказ. Нажмите «Иду» в течение $time';
  }

  @override
  String get actionGo => 'Иду';

  @override
  String get actionReceived => 'Я получил заказ';

  @override
  String get actionCancelOrder => 'Отменить заказ';

  @override
  String get actionAccept => 'Принять';

  @override
  String get actionDecline => 'Отклонить';

  @override
  String get actionExtend => 'Ещё 10 минут';

  @override
  String get actionNoShow => 'Покупатель не пришёл';

  @override
  String get declineReasonHint => 'Причина (необязательно)';

  @override
  String get pickupPlaceLabel => 'Место выдачи';

  @override
  String get pickupPlaceHidden => 'Точное место откроется после «Иду».';

  @override
  String pickupWindow(String from, String to) {
    return 'Забрать $from–$to';
  }

  @override
  String get orderDeclinedText => 'Продавец отклонил заказ.';

  @override
  String orderDeclinedReason(String reason) {
    return 'Причина: $reason';
  }

  @override
  String get orderExpiredSeller => 'Продавец не ответил вовремя.';

  @override
  String get orderExpiredBuyer =>
      'Заказ не подтверждён: «Иду» не нажали за 15 минут.';

  @override
  String get orderNoShowText => 'Продавец отметил, что покупатель не пришёл.';

  @override
  String get orderCompletedText => 'Заказ завершён. Приятного аппетита!';

  @override
  String get orderCancelledText => 'Заказ отменён.';

  @override
  String get cancelOrderWarning =>
      'Продавец мог уже начать готовить. Отменить заказ?';

  @override
  String get keepOrder => 'Оставить';

  @override
  String get paymentOnPickup => 'Оплата при получении';

  @override
  String get salesTitle => 'Продажи';

  @override
  String get noSales => 'Заказов от покупателей пока нет.';

  @override
  String buyerLabel(String name) {
    return 'Покупатель: $name';
  }

  @override
  String sellerLabel(String name) {
    return 'Продавец: $name';
  }

  @override
  String get pickAddressTitle => 'Где забирать';

  @override
  String get addressFieldLabel => 'Адрес';

  @override
  String get addressFieldHint => 'Улица, дом, подъезд, этаж';

  @override
  String get addressRequired => 'Укажите адрес (минимум 3 символа)';

  @override
  String get myLocation => 'Моё местоположение';

  @override
  String get addressPrivacyNote =>
      'Точный адрес увидит только покупатель, который нажмёт «Иду».';

  @override
  String get saveAddressConsent => 'Сохранить адрес в моём профиле';

  @override
  String get confirmAddress => 'Готово';

  @override
  String get pickupAddressSection => 'Место выдачи';

  @override
  String get chooseOnMap => 'Выбрать на карте';

  @override
  String get sessionExpired =>
      'Сессия закончилась. Войдите снова — ваши заказы и блюда сохранены.';

  @override
  String get openSettings => 'Настройки';

  @override
  String get locationDeniedHelp =>
      'Доступ к геолокации выключен. Укажите адрес вручную или включите доступ в настройках.';

  @override
  String get noBatchesForFilters => 'По выбранным фильтрам ничего не найдено.';

  @override
  String get resetFilters => 'Сбросить фильтры';

  @override
  String get blockedUsers => 'Заблокированные';

  @override
  String get noBlockedUsers =>
      'Вы никого не блокировали. Заблокированные продавцы не показываются в ленте и на карте.';

  @override
  String blockedSince(String date) {
    return 'с $date';
  }

  @override
  String get unblock => 'Разблокировать';

  @override
  String get blockUser => 'Заблокировать';

  @override
  String blockUserQuestion(String name) {
    return 'Заблокировать $name?';
  }

  @override
  String get blockUserDescription =>
      'Его блюда пропадут из вашей ленты и с карты. Разблокировать можно в профиле.';

  @override
  String get reportTitle => 'Пожаловаться';

  @override
  String get reportSpam => 'Спам';

  @override
  String get reportUnsafeFood => 'Небезопасная еда';

  @override
  String get reportRude => 'Грубое поведение';

  @override
  String get reportFake => 'Ненастоящее объявление';

  @override
  String get reportOther => 'Другое';

  @override
  String get reportPickReason => 'Выберите причину.';

  @override
  String get reportCommentHint => 'Что случилось? (необязательно)';

  @override
  String get reportSend => 'Отправить жалобу';

  @override
  String get reportSent => 'Жалоба отправлена. Спасибо!';

  @override
  String get reportFailed => 'Не удалось отправить. Попробуйте ещё раз.';

  @override
  String get notificationsTitle => 'Уведомления';

  @override
  String get markAllRead => 'Прочитать все';

  @override
  String get noNotifications => 'Пока ничего нет.';

  @override
  String notifOrderNew(String title) {
    return 'Новая заявка: $title';
  }

  @override
  String notifOrderAccepted(String title) {
    return 'Продавец принял заявку: $title. Нажмите «Иду» в течение 15 минут.';
  }

  @override
  String notifOrderDeclined(String title) {
    return 'Продавец отклонил заявку: $title';
  }

  @override
  String notifOrderExtended(String title) {
    return 'Продавец продлил ответ ещё на 10 минут: $title';
  }

  @override
  String notifOrderOnTheWay(String title) {
    return 'Покупатель идёт за заказом: $title';
  }

  @override
  String notifOrderCancelled(String title) {
    return 'Покупатель отменил заказ: $title';
  }

  @override
  String notifOrderCompleted(String title) {
    return 'Заказ выдан: $title';
  }

  @override
  String notifOrderNoShow(String title) {
    return 'Продавец отметил, что вы не пришли: $title';
  }

  @override
  String notifOrderExpired(String title) {
    return 'Время вышло, заказ закрыт: $title';
  }

  @override
  String get reviewTitle => 'Оцените заказ';

  @override
  String get reviewPickRating => 'Поставьте оценку от 1 до 5.';

  @override
  String get reviewCommentHint => 'Комментарий (необязательно)';

  @override
  String get reviewSend => 'Отправить отзыв';

  @override
  String get reviewLeave => 'Оставить отзыв';

  @override
  String get reviewThanks => 'Спасибо за отзыв!';

  @override
  String get reviewsTitle => 'Отзывы';

  @override
  String get noReviewsYet => 'Отзывов пока нет.';

  @override
  String get settingsTitle => 'Настройки';

  @override
  String get appLanguage => 'Язык приложения';

  @override
  String get favoriteSellers => 'Избранные продавцы';

  @override
  String get noFavorites =>
      'Здесь появятся продавцы, которых вы отметили сердечком.';

  @override
  String get deleteAccount => 'Удалить аккаунт';

  @override
  String get deleteAccountWarning => 'Это действие нельзя отменить.';

  @override
  String get deleteAccountWhat =>
      'Исчезнут профиль, избранное и ваши блюда. Ваши отзывы останутся без имени.';

  @override
  String get deleteAccountConfirm =>
      'Я понимаю, что данные нельзя будет восстановить';

  @override
  String get keepAccount => 'Оставить аккаунт';

  @override
  String get deleteBlockedByOrders =>
      'Сначала завершите или отмените активные заказы.';

  @override
  String get chatsTitle => 'Чаты';

  @override
  String get noChats =>
      'Чат появляется, когда вы заказываете или принимаете заказ.';

  @override
  String get openChat => 'Открыть чат';

  @override
  String get chatEmpty => 'Напишите первое сообщение.';

  @override
  String get chatClosed => 'Заказ закрыт — писать больше нельзя.';

  @override
  String get chatMessageHint => 'Сообщение';

  @override
  String get chatSend => 'Отправить';

  @override
  String get chatNotSent => 'Не отправлено.';

  @override
  String get chatRetry => 'Повторить';

  @override
  String chatTooLong(int count, int max) {
    return 'Сообщение длиннее $max символов ($count/$max)';
  }

  @override
  String get quickComeIn10 => 'Я подойду через 10 минут';

  @override
  String get quickWhereFind => 'Где вас найти?';

  @override
  String get quickIsReady => 'Заказ уже готов?';

  @override
  String get quickReadyWaiting => 'Заказ готов, жду у подъезда';

  @override
  String notifChatMessage(String text) {
    return 'Сообщение: $text';
  }

  @override
  String get open => 'Открыть';

  @override
  String get notifAskTitle => 'Включить уведомления?';

  @override
  String get notifAskBody =>
      'Мы сообщим, когда продавец ответит на заявку и когда пора идти за заказом. Больше ничего.';

  @override
  String get notifAskLater => 'Позже';

  @override
  String get notifAskEnable => 'Включить';

  @override
  String get notifStatusOn => 'Включены';

  @override
  String get notifStatusOff => 'Выключены — вы не узнаете об ответе продавца';

  @override
  String get titleLengthError => 'Название: от 3 до 60 символов';

  @override
  String get priceInvalidError => 'Цена: целое число от 1 сом';

  @override
  String get portionsInvalidError => 'Порции: целое число от 1';

  @override
  String get tooLongError => 'Слишком длинный текст';

  @override
  String get rulesAndPrivacy => 'Правила и конфиденциальность';

  @override
  String get rulesTab => 'Правила';

  @override
  String get privacyTab => 'Данные';

  @override
  String get helpTitle => 'Помощь';

  @override
  String get helpIntro =>
      'Что-то пошло не так или есть вопрос? Напишите нам — отвечаем в течение дня.';

  @override
  String get consentTitle => 'Добро пожаловать';

  @override
  String get consentIntro =>
      'Прежде чем начать, прочитайте правила сервиса и как мы обращаемся с данными.';

  @override
  String get consentAgree => 'Я принимаю правила и политику конфиденциальности';

  @override
  String get consentContinue => 'Продолжить';

  @override
  String get batchPaused => 'Приостановлено';

  @override
  String get manageBatch => 'Управление блюдом';

  @override
  String get editBatch => 'Редактировать';

  @override
  String get pauseBatch => 'Поставить на паузу';

  @override
  String get pauseBatchHint =>
      'Блюдо скроется из ленты, новые заявки не придут.';

  @override
  String get resumeBatch => 'Возобновить';

  @override
  String get resumeBatchHint => 'Блюдо снова появится в ленте.';

  @override
  String get editBatchTitle => 'Редактирование блюда';

  @override
  String get editBatchNote =>
      'Количество порций изменить нельзя. Уже созданные заказы сохранят прежнюю цену.';

  @override
  String get batchSaved => 'Сохранено';

  @override
  String get noCommentsYet => 'Пока нет комментариев';

  @override
  String get activeOrderPending => 'Ждём ответа продавца';

  @override
  String get activeOrderAccepted => 'Продавец принял — нажмите «Иду»';

  @override
  String get activeOrderOnTheWay => 'Вы идёте за заказом';

  @override
  String activeOrdersMore(int count) {
    return '+$count';
  }

  @override
  String get incomingOrderOne => 'Новая заявка — ответьте в течение 10 минут';

  @override
  String incomingOrdersMany(int count) {
    return 'Новых заявок: $count';
  }

  @override
  String incomingOrderLine(String buyer, String title, int qty) {
    return '$buyer · $title × $qty';
  }

  @override
  String get batchUnavailable => 'Недоступно';

  @override
  String get radiusAny => 'Любое';

  @override
  String get radiusLabel => 'Радиус';

  @override
  String get showMore => 'Показать ещё';

  @override
  String get errNetwork =>
      'Нет соединения с интернетом. Проверьте сеть и повторите.';

  @override
  String get errTimeout => 'Сервер долго не отвечает. Попробуйте ещё раз.';

  @override
  String get errPermission =>
      'Нет доступа к этим данным. Войдите заново или обратитесь в поддержку.';

  @override
  String get errIndexBuilding =>
      'Обновляем данные — это займёт пару минут. Попробуйте чуть позже.';

  @override
  String get errNotFound => 'Ничего не найдено — возможно, это уже удалено.';

  @override
  String get errTooMany =>
      'Слишком много попыток. Подождите немного и повторите.';

  @override
  String get errLocationDisabled =>
      'Геолокация выключена. Включите её в настройках телефона.';

  @override
  String get errLocationDenied =>
      'Нет доступа к геолокации. Разрешите его в настройках приложения.';

  @override
  String get errOutOfStock => 'Столько порций уже не осталось.';

  @override
  String get errInvalidCode => 'Неверный код. Проверьте и введите ещё раз.';

  @override
  String get errCodeExpired => 'Код устарел. Запросите новый.';

  @override
  String get errInvalidPhone => 'Неверный номер телефона.';

  @override
  String get errAuth => 'Не удалось войти. Попробуйте ещё раз.';

  @override
  String get errServer => 'Что-то пошло не так на сервере. Попробуйте позже.';

  @override
  String get errUnknown => 'Что-то пошло не так. Попробуйте ещё раз.';

  @override
  String get errFillRequired => 'Заполните все обязательные поля.';

  @override
  String get startConversation => 'Начните обсуждение.';

  @override
  String get selectAction => 'Выбрать';

  @override
  String get mapsKeyMissing =>
      'Не задан ключ Google Maps (GOOGLE_MAPS_API_KEY).';

  @override
  String get searchAddressHint => 'Поиск адреса или места';

  @override
  String get changeOnMap => 'Изменить на карте';

  @override
  String get errOwnDish => 'Нельзя заказать своё блюдо.';

  @override
  String get ownDishLabel => 'Это ваше блюдо';

  @override
  String get addDish => 'Добавить блюдо';

  @override
  String get addCover => 'Добавить обложку';

  @override
  String get changeCover => 'Сменить обложку';

  @override
  String get coverHint => 'Фото кухни или мастерской';

  @override
  String get bioPlaceholder => 'Расскажите о себе и своей кухне';

  @override
  String get editShort => 'Редактировать';

  @override
  String get appearance => 'Оформление';

  @override
  String get themeSystem => 'Как в системе';

  @override
  String get themeLight => 'Светлая';

  @override
  String get themeDark => 'Тёмная';

  @override
  String get shareDish => 'Поделиться';

  @override
  String shareDishMessage(String title, String price, String seller) {
    return '🍲 $title — $price\nОт $seller на Koshuna: домашняя еда по соседству';
  }

  @override
  String get chatPhoto => 'Фото';

  @override
  String get chatCamera => 'Камера';

  @override
  String get chatGallery => 'Галерея';

  @override
  String get chatAttach => 'Прикрепить фото (например, чек)';

  @override
  String get chatPhotoFailed => 'Не удалось загрузить фото';

  @override
  String get photoCamera => 'Сделать фото';

  @override
  String get photoGallery => 'Выбрать из галереи';

  @override
  String get paymentQrTitle => 'QR для оплаты';

  @override
  String get paymentQrSellerHint =>
      'Загрузите QR-код вашего банка или кошелька (Mbank, Optima, О!Деньги и др.). Покупатель увидит его в заказе и в чате, оплатит и отправит чек фото в чат.';

  @override
  String get paymentQrUpload => 'Загрузить QR';

  @override
  String get paymentQrReplace => 'Заменить QR';

  @override
  String get paymentQrPay => 'Оплатить по QR';

  @override
  String get paymentQrBuyerHint =>
      'Отсканируйте QR в банковском приложении, затем отправьте чек продавцу в чат.';

  @override
  String get paymentQrMissing =>
      'Продавец ещё не добавил QR. Спросите о способе оплаты в чате.';

  @override
  String get close => 'Закрыть';

  @override
  String get appLockTitle => 'Вход по Face ID / отпечатку';

  @override
  String get appLockSubtitle => 'Запрашивать при открытии приложения';

  @override
  String get appLockReason => 'Подтвердите, что это вы, чтобы открыть Koshuna';

  @override
  String get appLockUnlock => 'Разблокировать';

  @override
  String get appLockLocked => 'Приложение заблокировано';
}
