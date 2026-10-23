// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Kirghiz Kyrgyz (`ky`).
class AppLocalizationsKy extends AppLocalizations {
  AppLocalizationsKy([String locale = 'ky']) : super(locale);

  @override
  String get appName => 'Koshuna';

  @override
  String get feed => 'Тасма';

  @override
  String get map => 'Карта';

  @override
  String get profile => 'Профиль';

  @override
  String get tryAgain => 'Кайра аракет кылуу';

  @override
  String get soldOut => 'Түгөндү';

  @override
  String stockRemaining(int count) {
    return 'Калды: $count';
  }

  @override
  String get justCooked => 'Жаңы бышты';

  @override
  String get hot => 'Ысык';

  @override
  String get freshToday => 'Бүгүн жаңы';

  @override
  String get aging => 'Мөөнөтү жакындады';

  @override
  String get planned => 'Пландалган';

  @override
  String get cooking => 'Даярдалып жатат';

  @override
  String get available => 'Жеткиликтүү';

  @override
  String get confirmed => 'Ырасталды';

  @override
  String get pickedUp => 'Алып кетилди';

  @override
  String get cancelled => 'Жокко чыгарылды';

  @override
  String get categoryAll => 'Баары';

  @override
  String get categoryMain => 'Негизги тамактар';

  @override
  String get categoryDessert => 'Таттуулар';

  @override
  String get categorySnack => 'Жеңил тамактар';

  @override
  String get categoryDrink => 'Суусундуктар';

  @override
  String get categoryOther => 'Башка';

  @override
  String get loginTagline => 'Кошуналарыңыздан үй тамагы.';

  @override
  String get phoneNumber => 'Телефон номери';

  @override
  String get phoneHint => '+996 555 555 555';

  @override
  String get phoneFormatError =>
      'Номерди +996 555 123 456 форматында киргизиңиз';

  @override
  String get phoneFormatHelp => 'Башында нөлсүз 9 сан';

  @override
  String get codeLengthError => 'SMS ичиндеги 6 санды киргизиңиз';

  @override
  String get changeNumber => 'Номерди өзгөртүү';

  @override
  String get sendCode => 'Код жөнөтүү';

  @override
  String get enterCode => 'Кодду киргизиңиз';

  @override
  String get otpSentMessage => 'Биз сизге алты орундуу код жөнөттүк.';

  @override
  String get verify => 'Ырастоо';

  @override
  String get noBatchesNearby =>
      'Жакын жерде азырынча сунуш жок — кийинчерээк кириңиз!';

  @override
  String get availableOnly => 'Жеткиликтүүлөр гана';

  @override
  String radiusKm(String value) {
    return '$value м';
  }

  @override
  String get you => 'Сиз';

  @override
  String get signInForProfile => 'Профилди көрүү үчүн кириңиз.';

  @override
  String get sellerMode => 'Сатуучу режими';

  @override
  String get sellerModeSubtitle => 'Кошуналар үчүн тамактарды жарыялаңыз';

  @override
  String get publishNewBatch => 'Жаңы тамак жарыялоо';

  @override
  String get myBatches => 'Менин тамактарым';

  @override
  String get editProfile => 'Профилди түзөтүү';

  @override
  String get orderHistory => 'Буйрутмалар тарыхы';

  @override
  String get viewPublicProfile => 'Ачык профилди көрүү';

  @override
  String get signOut => 'Чыгуу';

  @override
  String get signOutQuestion => 'Аккаунттан чыгасызбы?';

  @override
  String get signOutDescription => 'Каалаган убакта кайра кире аласыз.';

  @override
  String get cancel => 'Жокко чыгаруу';

  @override
  String get sellerProfile => 'Сатуучунун профили';

  @override
  String get sellerNotFound => 'Бул сатуучунун профили табылган жок.';

  @override
  String get neighbourhoodCook => 'Кошуна ашпозчу';

  @override
  String get kitchen => 'Ашкана';

  @override
  String get availableNow => 'Азыр жеткиликтүү';

  @override
  String get nothingPublished =>
      'Азыр эч нерсе жарыяланган жок — кийинчерээк кириңиз.';

  @override
  String get signInForOrders => 'Буйрутмаларыңызды көрүү үчүн кириңиз.';

  @override
  String get noOrders => 'Азырынча буйрутма жок.';

  @override
  String orderQuantityPrice(int quantity, String price) {
    return '$quantity даана · $price';
  }

  @override
  String get noPublishedBatches => 'Сиз азырынча тамак жарыялаган жоксуз.';

  @override
  String batchInventory(int remaining, int total) {
    return '$total ичинен $remaining калды';
  }

  @override
  String batchRemainingPrice(int remaining, String price) {
    return '$remaining калды · $price';
  }

  @override
  String batchInventoryPrice(int remaining, int total, String price) {
    return '$total ичинен $remaining калды · $price';
  }

  @override
  String get profileUpdated => 'Профиль жаңыртылды.';

  @override
  String get kitchenPhotos => 'Ашкананын сүрөттөрү';

  @override
  String get kitchenPhotosHint =>
      'Жок дегенде бир сүрөт кошуңуз — бул кардарлардын ишенимин арттырат.';

  @override
  String get name => 'Аты-жөнү';

  @override
  String get email => 'Эл. почта';

  @override
  String get address => 'Дарек';

  @override
  String get bio => 'Өзүңүз жөнүндө';

  @override
  String get bioHint =>
      'Кошуналарга өзүңүз жана тамактарыңыз жөнүндө айтып бериңиз';

  @override
  String get saveChanges => 'Өзгөртүүлөрдү сактоо';

  @override
  String get checkout => 'Буйрутманы тариздөө';

  @override
  String priceEach(String price) {
    return 'Ар бири $price';
  }

  @override
  String total(String price) {
    return 'Жалпы: $price';
  }

  @override
  String get reserveFor15Minutes => '15 мүнөткө ээлеп коюу';

  @override
  String get holdExpired =>
      'Ээлөө мөөнөтү бүттү — кайра аракет кылуу үчүн тамакты ачыңыз.';

  @override
  String holdActive(int minutes, String seconds) {
    return '$minutes мүн $seconds сек ээлелди';
  }

  @override
  String get confirmCashPickup => 'Буйрутманы ырастоо (алганда төлөө)';

  @override
  String get nearby => 'Жакын жерде';

  @override
  String sellerBy(String name) {
    return '$name даярдады';
  }

  @override
  String get preOrder => 'Алдын ала буйрутма';

  @override
  String get orderNow => 'Буйрутма берүү';

  @override
  String get comments => 'Пикирлер';

  @override
  String get addComment => 'Пикир кошуу…';

  @override
  String get neighbour => 'Кошуна';

  @override
  String get filmNewVideo => 'Жаңы видео тартуу';

  @override
  String get chooseFromLibrary => 'Галереядан тандоо';

  @override
  String get enableLocation => 'Тамак жарыялоо үчүн жайгашкан жерди иштетиңиз.';

  @override
  String get newBatch => 'Жаңы тамак';

  @override
  String get title => 'Аталышы';

  @override
  String get description => 'Сүрөттөмө';

  @override
  String get price => 'Баасы';

  @override
  String get totalQuantity => 'Саны';

  @override
  String get availableFrom => 'Жеткиликтүү убакыт';

  @override
  String get publishBatch => 'Тамакты жарыялоо';

  @override
  String get sameBuilding => 'Сиздин үйдө';

  @override
  String get walkingDistance => 'Жөө жетүүгө болот';

  @override
  String get aBitFurther => 'Бир аз алысыраак';

  @override
  String get orderStatusPending => 'Жооп күтүүдө';

  @override
  String get orderStatusAccepted => 'Кабыл алынды';

  @override
  String get orderStatusDeclined => 'Четке кагылды';

  @override
  String get orderStatusOnTheWay => 'Баратам';

  @override
  String get orderStatusCompleted => 'Аяктады';

  @override
  String get orderStatusCancelled => 'Жокко чыгарылды';

  @override
  String get orderStatusExpired => 'Убакыт бүттү';

  @override
  String get orderStatusNoShow => 'Келген жок';

  @override
  String get sendRequestToSeller => 'Сатуучуга суроо жөнөтүү';

  @override
  String get requestHint =>
      'Сатуучу 10 мүнөттүн ичинде жооп берет. Төлөм алган учурда.';

  @override
  String get orderTitle => 'Буйрутма';

  @override
  String get waitingForSeller => 'Сатуучунун жообун күтөбүз';

  @override
  String answerWithin(String time) {
    return 'Жооп берүү убактысы: $time';
  }

  @override
  String acceptedPressGo(String time) {
    return 'Сатуучу буйрутманы кабыл алды. $time ичинде «Баратам» баскычын басыңыз';
  }

  @override
  String get actionGo => 'Баратам';

  @override
  String get actionReceived => 'Буйрутманы алдым';

  @override
  String get actionCancelOrder => 'Буйрутманы жокко чыгаруу';

  @override
  String get actionAccept => 'Кабыл алуу';

  @override
  String get actionDecline => 'Четке кагуу';

  @override
  String get actionExtend => 'Дагы 10 мүнөт';

  @override
  String get actionNoShow => 'Сатып алуучу келген жок';

  @override
  String get declineReasonHint => 'Себеби (милдеттүү эмес)';

  @override
  String get pickupPlaceLabel => 'Берүү жери';

  @override
  String get pickupPlaceHidden =>
      'Так жери «Баратам» басылгандан кийин ачылат.';

  @override
  String pickupWindow(String from, String to) {
    return 'Алуу убактысы: $from–$to';
  }

  @override
  String get orderDeclinedText => 'Сатуучу буйрутманы четке какты.';

  @override
  String orderDeclinedReason(String reason) {
    return 'Себеби: $reason';
  }

  @override
  String get orderExpiredSeller => 'Сатуучу өз убагында жооп берген жок.';

  @override
  String get orderExpiredBuyer =>
      'Буйрутма ырасталган жок: «Баратам» 15 мүнөттүн ичинде басылган жок.';

  @override
  String get orderNoShowText => 'Сатуучу сатып алуучу келбегенин белгиледи.';

  @override
  String get orderCompletedText => 'Буйрутма аяктады. Жагымдуу табиттен!';

  @override
  String get orderCancelledText => 'Буйрутма жокко чыгарылды.';

  @override
  String get cancelOrderWarning =>
      'Сатуучу тамак жасай баштаган болушу мүмкүн. Буйрутманы жокко чыгарасызбы?';

  @override
  String get keepOrder => 'Калтыруу';

  @override
  String get paymentOnPickup => 'Төлөм алган учурда';

  @override
  String get salesTitle => 'Сатуулар';

  @override
  String get noSales => 'Сатып алуучулардан буйрутма азырынча жок.';

  @override
  String buyerLabel(String name) {
    return 'Сатып алуучу: $name';
  }

  @override
  String sellerLabel(String name) {
    return 'Сатуучу: $name';
  }

  @override
  String get pickAddressTitle => 'Кайдан алып кетүү';

  @override
  String get addressFieldLabel => 'Дарек';

  @override
  String get addressFieldHint => 'Көчө, үй, подъезд, кабат';

  @override
  String get addressRequired => 'Даректи жазыңыз (кеминде 3 белги)';

  @override
  String get myLocation => 'Менин жайгашкан жерим';

  @override
  String get addressPrivacyNote =>
      'Так даректи «Барам» баскан сатып алуучу гана көрөт.';

  @override
  String get saveAddressConsent => 'Даректи профилимде сактоо';

  @override
  String get confirmAddress => 'Даяр';

  @override
  String get pickupAddressSection => 'Алып кетүү жери';

  @override
  String get chooseOnMap => 'Картадан тандоо';

  @override
  String get sessionExpired =>
      'Сессия аяктады. Кайра кириңиз — буйрутмаларыңыз жана тамактарыңыз сакталды.';

  @override
  String get openSettings => 'Жөндөөлөр';

  @override
  String get locationDeniedHelp =>
      'Геолокацияга уруксат өчүк. Даректи кол менен жазыңыз же жөндөөлөрдөн күйгүзүңүз.';

  @override
  String get noBatchesForFilters =>
      'Тандалган чыпкалар боюнча эч нерсе табылган жок.';

  @override
  String get resetFilters => 'Чыпкаларды тазалоо';

  @override
  String get blockedUsers => 'Бөгөттөлгөндөр';

  @override
  String get noBlockedUsers =>
      'Эч кимди бөгөттөгөн жоксуз. Бөгөттөлгөн сатуучулар лентада жана картада көрүнбөйт.';

  @override
  String blockedSince(String date) {
    return '$date баштап';
  }

  @override
  String get unblock => 'Бөгөттөн чыгаруу';

  @override
  String get blockUser => 'Бөгөттөө';

  @override
  String blockUserQuestion(String name) {
    return '$name бөгөттөлсүнбү?';
  }

  @override
  String get blockUserDescription =>
      'Анын тамактары лентаңыздан жана картадан жоголот. Профилден бөгөттөн чыгарсаңыз болот.';

  @override
  String get reportTitle => 'Даттануу';

  @override
  String get reportSpam => 'Спам';

  @override
  String get reportUnsafeFood => 'Коркунучтуу тамак';

  @override
  String get reportRude => 'Орой мамиле';

  @override
  String get reportFake => 'Жалган жарыя';

  @override
  String get reportOther => 'Башка';

  @override
  String get reportPickReason => 'Себебин тандаңыз.';

  @override
  String get reportCommentHint => 'Эмне болду? (милдеттүү эмес)';

  @override
  String get reportSend => 'Даттанууну жөнөтүү';

  @override
  String get reportSent => 'Даттануу жөнөтүлдү. Рахмат!';

  @override
  String get reportFailed => 'Жөнөтүү мүмкүн болбоду. Кайра аракет кылыңыз.';

  @override
  String get notificationsTitle => 'Билдирүүлөр';

  @override
  String get markAllRead => 'Баарын окулду деп белгилөө';

  @override
  String get noNotifications => 'Азырынча эч нерсе жок.';

  @override
  String notifOrderNew(String title) {
    return 'Жаңы арыз: $title';
  }

  @override
  String notifOrderAccepted(String title) {
    return 'Сатуучу арызды кабыл алды: $title. 15 мүнөттүн ичинде «Барам» басыңыз.';
  }

  @override
  String notifOrderDeclined(String title) {
    return 'Сатуучу арызды четке какты: $title';
  }

  @override
  String notifOrderExtended(String title) {
    return 'Сатуучу жоопту дагы 10 мүнөткө узартты: $title';
  }

  @override
  String notifOrderOnTheWay(String title) {
    return 'Сатып алуучу заказга бара жатат: $title';
  }

  @override
  String notifOrderCancelled(String title) {
    return 'Сатып алуучу заказды жокко чыгарды: $title';
  }

  @override
  String notifOrderCompleted(String title) {
    return 'Заказ берилди: $title';
  }

  @override
  String notifOrderNoShow(String title) {
    return 'Сатуучу сиз келбегениңизди белгиледи: $title';
  }

  @override
  String notifOrderExpired(String title) {
    return 'Убакыт бүттү, заказ жабылды: $title';
  }

  @override
  String get reviewTitle => 'Заказды баалаңыз';

  @override
  String get reviewPickRating => '1ден 5ке чейин баа коюңуз.';

  @override
  String get reviewCommentHint => 'Комментарий (милдеттүү эмес)';

  @override
  String get reviewSend => 'Пикир жөнөтүү';

  @override
  String get reviewLeave => 'Пикир калтыруу';

  @override
  String get reviewThanks => 'Пикириңиз үчүн рахмат!';

  @override
  String get reviewsTitle => 'Пикирлер';

  @override
  String get noReviewsYet => 'Азырынча пикир жок.';

  @override
  String get settingsTitle => 'Жөндөөлөр';

  @override
  String get appLanguage => 'Колдонмонун тили';

  @override
  String get favoriteSellers => 'Тандалган сатуучулар';

  @override
  String get noFavorites =>
      'Бул жерге жүрөкчө менен белгилеген сатуучуларыңыз чыгат.';

  @override
  String get deleteAccount => 'Аккаунтту өчүрүү';

  @override
  String get deleteAccountWarning => 'Бул аракетти кайтаруу мүмкүн эмес.';

  @override
  String get deleteAccountWhat =>
      'Профиль, тандалгандар жана тамактарыңыз жок болот. Пикирлериңиз атыңызсыз калат.';

  @override
  String get deleteAccountConfirm =>
      'Маалыматты калыбына келтирүү мүмкүн эместигин түшүнөм';

  @override
  String get keepAccount => 'Аккаунтту калтыруу';

  @override
  String get deleteBlockedByOrders =>
      'Адегенде активдүү заказдарды бүтүрүңүз же жокко чыгарыңыз.';

  @override
  String get chatsTitle => 'Чаттар';

  @override
  String get noChats => 'Чат заказ бергенде же кабыл алганда пайда болот.';

  @override
  String get openChat => 'Чатты ачуу';

  @override
  String get chatEmpty => 'Биринчи билдирүүнү жазыңыз.';

  @override
  String get chatClosed => 'Заказ жабылды — жазууга болбойт.';

  @override
  String get chatMessageHint => 'Билдирүү';

  @override
  String get chatSend => 'Жөнөтүү';

  @override
  String get chatNotSent => 'Жөнөтүлгөн жок.';

  @override
  String get chatRetry => 'Кайталоо';

  @override
  String chatTooLong(int count, int max) {
    return 'Билдирүү $max белгиден узун ($count/$max)';
  }

  @override
  String get quickComeIn10 => '10 мүнөттөн кийин келем';

  @override
  String get quickWhereFind => 'Сизди кайдан табам?';

  @override
  String get quickIsReady => 'Заказ даярбы?';

  @override
  String get quickReadyWaiting => 'Заказ даяр, подъезддин жанында күтөм';

  @override
  String notifChatMessage(String text) {
    return 'Билдирүү: $text';
  }

  @override
  String get open => 'Ачуу';

  @override
  String get notifAskTitle => 'Билдирүүлөр күйгүзүлсүнбү?';

  @override
  String get notifAskBody =>
      'Сатуучу арызга жооп бергенде жана заказга барчу убак келгенде кабарлайбыз. Башка эч нерсе жок.';

  @override
  String get notifAskLater => 'Кийинчерээк';

  @override
  String get notifAskEnable => 'Күйгүзүү';

  @override
  String get notifStatusOn => 'Күйгүзүлгөн';

  @override
  String get notifStatusOff => 'Өчүк — сатуучунун жообун билбей каласыз';

  @override
  String get titleLengthError => 'Аталышы: 3төн 60 белгиге чейин';

  @override
  String get priceInvalidError => 'Баасы: 1 сомдон баштап бүтүн сан';

  @override
  String get portionsInvalidError => 'Порциялар: 1ден баштап бүтүн сан';

  @override
  String get tooLongError => 'Текст өтө узун';

  @override
  String get rulesAndPrivacy => 'Эрежелер жана купуялуулук';

  @override
  String get rulesTab => 'Эрежелер';

  @override
  String get privacyTab => 'Маалымат';

  @override
  String get helpTitle => 'Жардам';

  @override
  String get helpIntro =>
      'Бир нерсе туура эмес болдубу же суроо барбы? Бизге жазыңыз — бир күндүн ичинде жооп беребиз.';

  @override
  String get consentTitle => 'Кош келиңиз';

  @override
  String get consentIntro =>
      'Баштаардан мурун кызматтын эрежелери жана маалыматты колдонуу тартиби менен таанышыңыз.';

  @override
  String get consentAgree => 'Эрежелерди жана купуялуулук саясатын кабыл алам';

  @override
  String get consentContinue => 'Улантуу';

  @override
  String get batchPaused => 'Токтотулган';

  @override
  String get manageBatch => 'Тамакты башкаруу';

  @override
  String get editBatch => 'Оңдоо';

  @override
  String get pauseBatch => 'Тыныгууга коюу';

  @override
  String get pauseBatchHint =>
      'Тамак лентадан жашырылат, жаңы арыздар келбейт.';

  @override
  String get resumeBatch => 'Улантуу';

  @override
  String get resumeBatchHint => 'Тамак лентада кайра пайда болот.';

  @override
  String get editBatchTitle => 'Тамакты оңдоо';

  @override
  String get editBatchNote =>
      'Порциялардын санын өзгөртүүгө болбойт. Түзүлгөн заказдар мурунку баасын сактайт.';

  @override
  String get batchSaved => 'Сакталды';

  @override
  String get noCommentsYet => 'Азырынча пикир жок';

  @override
  String get activeOrderPending => 'Сатуучунун жообун күтүп жатабыз';

  @override
  String get activeOrderAccepted =>
      'Сатуучу кабыл алды — «Баратам» баскычын басыңыз';

  @override
  String get activeOrderOnTheWay => 'Заказды алганы бара жатасыз';

  @override
  String activeOrdersMore(int count) {
    return '+$count';
  }

  @override
  String get incomingOrderOne =>
      'Жаңы өтүнмө — 10 мүнөттүн ичинде жооп бериңиз';

  @override
  String incomingOrdersMany(int count) {
    return 'Жаңы өтүнмөлөр: $count';
  }

  @override
  String incomingOrderLine(String buyer, String title, int qty) {
    return '$buyer · $title × $qty';
  }

  @override
  String get batchUnavailable => 'Жеткиликсиз';

  @override
  String get radiusAny => 'Баары';

  @override
  String get radiusLabel => 'Радиус';

  @override
  String get showMore => 'Дагы көрсөтүү';

  @override
  String get errNetwork =>
      'Интернет байланышы жок. Тармакты текшерип, кайра аракет кылыңыз.';

  @override
  String get errTimeout =>
      'Сервер көпкө жооп бербей жатат. Кайра аракет кылыңыз.';

  @override
  String get errPermission =>
      'Бул маалыматка кирүүгө укук жок. Кайра кириңиз же колдоого кайрылыңыз.';

  @override
  String get errIndexBuilding =>
      'Маалымат жаңыртылууда — бир нече мүнөт кетет. Бир аздан кийин аракет кылыңыз.';

  @override
  String get errNotFound =>
      'Эч нерсе табылган жок — жок кылынган болушу мүмкүн.';

  @override
  String get errTooMany =>
      'Аракет өтө көп. Бир аз күтүп, кайра аракет кылыңыз.';

  @override
  String get errLocationDisabled =>
      'Геолокация өчүк. Телефондун жөндөөлөрүнөн күйгүзүңүз.';

  @override
  String get errLocationDenied =>
      'Геолокацияга уруксат жок. Колдонмонун жөндөөлөрүнөн уруксат бериңиз.';

  @override
  String get errOutOfStock => 'Мынча порция калган жок.';

  @override
  String get errInvalidCode => 'Код туура эмес. Текшерип, кайра киргизиңиз.';

  @override
  String get errCodeExpired => 'Кодтун мөөнөтү бүттү. Жаңысын сураңыз.';

  @override
  String get errInvalidPhone => 'Телефон номери туура эмес.';

  @override
  String get errAuth => 'Кирүү мүмкүн болгон жок. Кайра аракет кылыңыз.';

  @override
  String get errServer =>
      'Серверде бир нерсе туура эмес болду. Кийинчерээк аракет кылыңыз.';

  @override
  String get errUnknown => 'Бир нерсе туура эмес болду. Кайра аракет кылыңыз.';

  @override
  String get errFillRequired => 'Бардык милдеттүү талааларды толтуруңуз.';

  @override
  String get startConversation => 'Талкууну баштаңыз.';

  @override
  String get selectAction => 'Тандоо';

  @override
  String get mapsKeyMissing =>
      'Google Maps ачкычы (GOOGLE_MAPS_API_KEY) берилген эмес.';

  @override
  String get searchAddressHint => 'Дарек же жер издөө';

  @override
  String get changeOnMap => 'Картадан өзгөртүү';

  @override
  String get errOwnDish => 'Өз тамагыңызды заказ кылууга болбойт.';

  @override
  String get ownDishLabel => 'Бул сиздин тамагыңыз';

  @override
  String get addDish => 'Тамак кошуу';

  @override
  String get addCover => 'Мукаба кошуу';

  @override
  String get changeCover => 'Мукабаны алмаштыруу';

  @override
  String get coverHint => 'Ашкананын же устакананын сүрөтү';

  @override
  String get bioPlaceholder => 'Өзүңүз жана ашканаңыз жөнүндө айтып бериңиз';

  @override
  String get editShort => 'Өзгөртүү';

  @override
  String get appearance => 'Көрүнүш';

  @override
  String get themeSystem => 'Система боюнча';

  @override
  String get themeLight => 'Жарык';

  @override
  String get themeDark => 'Караңгы';

  @override
  String get shareDish => 'Бөлүшүү';

  @override
  String shareDishMessage(String title, String price, String seller) {
    return '🍲 $title — $price\n$seller даярдады, Koshuna: коңшулардын үй тамагы';
  }

  @override
  String get chatPhoto => 'Сүрөт';

  @override
  String get chatCamera => 'Камера';

  @override
  String get chatGallery => 'Галерея';

  @override
  String get chatAttach => 'Сүрөт тиркөө (мис., чек)';

  @override
  String get chatPhotoFailed => 'Сүрөт жүктөлгөн жок';

  @override
  String get photoCamera => 'Сүрөткө тартуу';

  @override
  String get photoGallery => 'Галереядан тандоо';

  @override
  String get paymentQrTitle => 'Төлөм үчүн QR';

  @override
  String get paymentQrSellerHint =>
      'Банкыңыздын же капчыгыңыздын QR-кодун жүктөңүз (Mbank, Optima, О!Деньги ж.б.). Сатып алуучу аны буйрутмада жана чатта көрүп, төлөп, чекти чатка сүрөт кылып жөнөтөт.';

  @override
  String get paymentQrUpload => 'QR жүктөө';

  @override
  String get paymentQrReplace => 'QR алмаштыруу';

  @override
  String get paymentQrPay => 'QR менен төлөө';

  @override
  String get paymentQrBuyerHint =>
      'QR-ду банк колдонмосунда скандаңыз, андан соң чекти сатуучуга чатка жөнөтүңүз.';

  @override
  String get paymentQrMissing =>
      'Сатуучу QR кошо элек. Төлөм жолун чатта сураңыз.';

  @override
  String get close => 'Жабуу';

  @override
  String get appLockTitle => 'Face ID / манжа изи менен кирүү';

  @override
  String get appLockSubtitle => 'Колдонмо ачылганда суралат';

  @override
  String get appLockReason => 'Koshuna ачуу үчүн өзүңүздү ырастаңыз';

  @override
  String get appLockUnlock => 'Бекитүүнү ачуу';

  @override
  String get appLockLocked => 'Колдонмо бекитилген';

  @override
  String get deliverySwitch => 'Жеткирүү менен';

  @override
  String get deliverySwitchHint => 'Өчүк болсо — өзү алып кетүү гана';

  @override
  String get deliveryRadiusLabel => 'Жеткирүү радиусу';

  @override
  String get deliveryRadiusSuffix => 'м';

  @override
  String get deliveryRadiusError =>
      'Радиусту 100дөн 30000 мге чейин көрсөтүңүз';

  @override
  String get deliveryPickupOnly => 'Өзү алып кетүү';

  @override
  String deliveryUpTo(String km) {
    return '$km чейин жеткирүү';
  }

  @override
  String get ingredientsLabel => 'Курамы / ингредиенттер';

  @override
  String get ingredientsError => 'Курамын көрсөтүңүз (3 белгиден)';

  @override
  String get portionGramsLabel => 'Порция, г';

  @override
  String get portionGramsError => 'Порциянын салмагы: 10–5000 г';

  @override
  String get caloriesLabel => '100 г үчүн ккал';

  @override
  String get caloriesError => '1ден 900 ккалга чейин';

  @override
  String get dietaryTitle => 'Диеталык белгилер';

  @override
  String get allergensTitle => 'Аллергендер (камтыйт)';

  @override
  String get tagHalal => 'Халал';

  @override
  String get tagVegetarian => 'Вегетариандык';

  @override
  String get tagVegan => 'Веган';

  @override
  String get tagGlutenFree => 'Глютенсиз';

  @override
  String get tagLactoseFree => 'Лактозасыз';

  @override
  String get tagSugarFree => 'Кантсыз';

  @override
  String get allergenGluten => 'Глютен';

  @override
  String get allergenMilk => 'Сүт';

  @override
  String get allergenEggs => 'Жумуртка';

  @override
  String get allergenNuts => 'Жаңгак';

  @override
  String get allergenPeanuts => 'Арахис';

  @override
  String get allergenFish => 'Балык';

  @override
  String get allergenShellfish => 'Деңиз азыктары';

  @override
  String get allergenSoy => 'Соя';

  @override
  String get allergenSesame => 'Кунжут';

  @override
  String get addonsTitle => 'Кошумчалар';

  @override
  String get addonsHint => 'Мисалы: каймак, сухарик';

  @override
  String get addonName => 'Аталышы';

  @override
  String get addonPrice => 'Баасы';

  @override
  String get addonAdd => 'Кошумча кошуу';

  @override
  String get addonError => 'Кошумчанын атын жана баасын көрсөтүңүз';

  @override
  String get readyAt => 'Даяр болот';

  @override
  String get portionView => 'Порция';

  @override
  String get gramsUnit => 'г';

  @override
  String get ingredientsView => 'Курамы';

  @override
  String caloriesView(String kcal) {
    return '100 г — $kcal ккал';
  }

  @override
  String caloriesPerPortion(String kcal) {
    return '≈ $kcal ккал порцияга';
  }

  @override
  String get packagingNotice =>
      'Баа таранын (идиш, пакет, куту) баасын камтышы керек. Сатып алуучу көрсөтүлгөн баасын гана төлөйт.';

  @override
  String get packagingConfirm => 'Баага таранын баасын коштум';

  @override
  String get packagingRequired => 'Баа таранын баасын камтыйт деп ырастаңыз';

  @override
  String get fulfillmentPickup => 'Өзү алып кетүү';

  @override
  String get fulfillmentDelivery => 'Жеткирүү';

  @override
  String get deliveryAddressLabel => 'Жеткирүү дареги';

  @override
  String get deliveryAddressChoose => 'Картадан даректи тандоо';

  @override
  String get deliveryAddressRequired => 'Жеткирүү даректин көрсөтүңүз';

  @override
  String deliveryDistance(String km) {
    return 'сатуучудан $km';
  }

  @override
  String deliveryOutOfRange(String km) {
    return 'Дарек жеткирүү радиусунан тышкары ($km чейин)';
  }

  @override
  String get orderDeliveryTo => 'Жеткирүү дареги';

  @override
  String get orderPickupLabel => 'Өзү алып кетүү';

  @override
  String get orderAddonsTotal => 'Кошумчалар';

  @override
  String get deliveryFeeLabel => 'Жеткирүү баасы';

  @override
  String get deliveryFree => 'акысыз';

  @override
  String get editPhotoRequired => 'Жок дегенде бир сүрөт керек';

  @override
  String get editQuantityLabel => 'Бардыгы порция';

  @override
  String editQuantityHint(String n) {
    return 'Буйрутма берилген же сатылган: $n';
  }

  @override
  String editQuantityError(String n) {
    return '$nден 500гө чейин';
  }

  @override
  String get editPickupUnchanged => 'Өзгөртпөө (жаңысын тандоо үчүн басыңыз)';

  @override
  String get dishStatusTitle => 'Тамактын абалы';

  @override
  String get stageScheduled => 'Пландалган';

  @override
  String get stageCooking => 'Даярдалууда';

  @override
  String get stageReady => 'Даяр';

  @override
  String get stageSoldOut => 'Сатылып бүттү';

  @override
  String get stagePaused => 'Сатуучу сатууну убактылуу токтотту';

  @override
  String get stageActionCooking => 'Даярдай баштадым';

  @override
  String get stageActionReady => 'Даяр — алып кетсеңиз болот';

  @override
  String get stageActionSoldOut => 'Баары таратылды';

  @override
  String stageBack(String name) {
    return '«$name» этабына кайтаруу';
  }

  @override
  String notifBatchCooking(String title) {
    return 'Сатуучу даярдай баштады: $title';
  }

  @override
  String notifBatchReady(String title) {
    return 'Даяр, алып кетсеңиз болот: $title';
  }

  @override
  String get repeatDish => 'Мурунку тамакты кайталоо';

  @override
  String get repeatDishTitle => 'Тамакты тандаңыз';

  @override
  String get repeatDishEmpty => 'Азырынча жарыялаган тамагыңыз жок';

  @override
  String get photoRequiredHint =>
      'Жок дегенде бир сүрөт керек. Тамак али даяр эмеспи? Ашканаңызды же ингредиенттерди сүрөткө тартыңыз: кайда жана эмнеден бышырганыңызды көрсөтүңүз. Даяр тамактын сүрөтүн кийин кошосуз.';

  @override
  String get photoRequiredError =>
      'Жок дегенде бир сүрөт кошуңуз: ашкананын, ингредиенттердин же тамактын';

  @override
  String get photoPlaceholderText => 'Тамак бышканда сүрөтү пайда болот';

  @override
  String get readyPhotoTitle => 'Даяр тамактын сүрөтүн кошуңуз';

  @override
  String get readyPhotoBody =>
      'Азыр карточкада ашкананын же ингредиенттердин сүрөтү бар. Даяр тамактын сүрөтүн кошуңуз: сатып алуучулар натыйжасын көргөндө көбүрөөк буйрутма беришет.';

  @override
  String get readyPhotoAdd => 'Сүрөт кошуу';

  @override
  String get readyPhotoLater => 'Кийинчерээк';

  @override
  String stageEta(String time) {
    return 'Болжолдуу даяр болот: $time';
  }

  @override
  String stageEtaLate(String time) {
    return '$time күтүлгөн, сатуучу дагы бышырууда';
  }

  @override
  String get etaChange => 'Даярдык убактысын өзгөртүү';

  @override
  String get etaSheetTitle => 'Болжолдуу качан даяр болот?';

  @override
  String get etaIn15 => '15 мүнөттөн кийин';

  @override
  String get etaIn30 => '30 мүнөттөн кийин';

  @override
  String get etaIn1h => '1 сааттан кийин';

  @override
  String get etaIn2h => '2 сааттан кийин';

  @override
  String get etaPick => 'Убакытты тандоо';

  @override
  String get etaSkip => 'Өткөрүп жиберүү';

  @override
  String notifBatchEta(String time, String title) {
    return 'Даярдык убактысы өзгөрдү $time: $title';
  }

  @override
  String notifBatchEtaDue(String title) {
    return 'Даярдык убактысы өттү. Абалын белгилеңиз: $title';
  }

  @override
  String get categoryFirst => 'Биринчи тамак';

  @override
  String get categorySecond => 'Экинчи тамак';

  @override
  String get categorySoup => 'Шорпо';

  @override
  String get categorySalad => 'Салат';

  @override
  String get categoryPastry => 'Бышырылган нан-токоч';

  @override
  String get categoryCake => 'Торт';

  @override
  String get dishType => 'Тамактын түрү';

  @override
  String get dishTypeRequired => 'Тамактын түрүн тандаңыз';

  @override
  String get filterStatusAll => 'Бардык статустар';

  @override
  String get filterStatusPaused => 'Токтотулган';

  @override
  String distanceM(String value) {
    return '$value м';
  }

  @override
  String distanceKm(String value) {
    return '$value км';
  }

  @override
  String get follow => 'Жазылуу';

  @override
  String get followingBtn => 'Жазылгансыз';

  @override
  String get unfollow => 'Жазылууну токтотуу';

  @override
  String followersCount(int count) {
    return 'Жазылгандар: $count';
  }

  @override
  String get followingTitle => 'Жазылуулар';

  @override
  String get noFollowing =>
      'Сиз азырынча эч кимге жазыла элексиз. Сатуучунун профилин ачып «Жазылуу» баскычын басыңыз.';

  @override
  String get manageFollowing => 'Жазылууларды башкаруу';

  @override
  String get followingFeedEmpty =>
      'Сиз жазылган сатуучуларда азырынча жаңы тамак жок.';

  @override
  String get followingFeedHint =>
      'Сиз азырынча эч кимге жазыла элексиз. Азырынча жакын жердеги популярдуу тамактар көрсөтүлүүдө: сатуучуларга жазылыңыз, алардын тамактары ушул жерде пайда болот.';

  @override
  String notifNewFollower(String name) {
    return '$name сизге жазылды';
  }

  @override
  String notifFollowedNewDish(String seller, String title) {
    return '$seller жаңы тамак кошту: $title';
  }

  @override
  String notifBatchDelayed(String title) {
    return 'Тамак кечигип жатат, сатуучу дагы даярдап жатат: $title';
  }

  @override
  String get orderFoodResponsibilityNote =>
      'Курамы жана аллергендерин чатта сатуучудан тактаңыз. Тамактын сапаты жана коопсуздугу үчүн сатуучу жооп берет.';

  @override
  String get feedEmptyHint =>
      'Коңшулар тамак жарыялаганда, алар ушул жерде пайда болот.';

  @override
  String get feedEmptyRefresh => 'Жаңыртуу';
}
