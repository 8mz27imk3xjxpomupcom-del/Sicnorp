// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'Телефон';

  @override
  String get tabKeypad => 'Набор';

  @override
  String get tabRecents => 'Последние';

  @override
  String get tabContacts => 'Контакты';

  @override
  String get pasteFromClipboard => 'Вставить номер из буфера обмена';

  @override
  String get clipboardEmpty => 'Буфер обмена пуст';

  @override
  String get enterPhoneOrEmail => 'Номер телефона или email';

  @override
  String get switchToEmail => 'Email';

  @override
  String get switchToKeypad => 'Цифры';

  @override
  String get btnAccept => 'Принять';

  @override
  String get btnDecline => 'Отклонить';

  @override
  String get btnSicnorp => 'Сыклонить';

  @override
  String get btnPapip => 'Паклонк';

  @override
  String get incomingCall => 'Входящий VoIP-вызов';

  @override
  String get invertedIncomingCall => 'Сыклонено! Звонок развёрнут на вас';

  @override
  String get outgoingCall => 'Вызов...';

  @override
  String get invertedOutgoingCall => 'Сыклонено • Исходящий';

  @override
  String get connecting => 'Соединение...';

  @override
  String get missed => 'Пропущенный';

  @override
  String get incoming => 'Входящий';

  @override
  String get outgoing => 'Исходящий';

  @override
  String get paklonkTag => 'Паклонк';

  @override
  String get sicnorpTag => 'Сыклонить';

  @override
  String get today => 'Сегодня';

  @override
  String get yesterday => 'Вчера';

  @override
  String get noRecents => 'История вызовов пока пуста';

  @override
  String get filterAll => 'Все вызовы';

  @override
  String get filterMissed => 'Только пропущенные';

  @override
  String get bannerSpamTitle =>
      'Подтвердите email или привяжите номер, чтобы друзья могли безопасно находить вас по SHA-256 хэшу.';

  @override
  String get notNow => 'Не сейчас';

  @override
  String get verifyNow => 'Включить';

  @override
  String get bannerProfileTitle =>
      'Добавьте имя и привязку номера, чтобы другие могли вам позвонить.';

  @override
  String get add => 'Добавить';

  @override
  String get addFavoriteContacts => 'Добавьте избранные контакты';

  @override
  String get profile => 'Профиль';

  @override
  String get groups => 'Группы';

  @override
  String get noContacts =>
      'Контактов нет. Нажмите +, чтобы добавить по email или номеру.';

  @override
  String get addContactTitle => 'Новый контакт';

  @override
  String get contactNameLabel => 'Имя контакта';

  @override
  String get contactIdentifierLabel => 'Email или номер телефона';

  @override
  String get cancel => 'Отмена';

  @override
  String get save => 'Сохранить';

  @override
  String get userNotFound => 'Пользователь с таким email или номером не найден';

  @override
  String get cannotCallSelf => 'Нельзя позвонить самому себе';

  @override
  String get menuSelect => 'Выбрать';

  @override
  String get menuStorage => 'Синхронизировать';

  @override
  String get menuQr => 'Мой идентификатор';

  @override
  String get menuFavoritesList => 'Показать избранное';

  @override
  String get menuClearRecents => 'Очистить журнал';

  @override
  String get menuSpeedDial => 'Быстрый набор';

  @override
  String get menuOpenKeypad => 'Открывать клавиатуру';

  @override
  String get menuSettings => 'Настройки';

  @override
  String get callSettings => 'Настройки вызовов';

  @override
  String get sectionCallAssist => 'Ассистент по вызовам';

  @override
  String get autoConnectOnSicnorp => 'Автосоединение при «Сыклонить»';

  @override
  String get autoConnectOnSicnorpSub =>
      'Сразу включать звук, если собеседник нажал «Сыклонить»';

  @override
  String get sectionAppearance => 'Оформление и язык';

  @override
  String get languageLabel => 'Язык';

  @override
  String get langSystem => 'Системный';

  @override
  String get langRu => 'Русский';

  @override
  String get langEn => 'English';

  @override
  String get themeLabel => 'Тема';

  @override
  String get themeDark => 'Тёмная (One UI Black)';

  @override
  String get themeLight => 'Светлая';

  @override
  String get themeSystem => 'Системная';

  @override
  String get openToKeypadSub => 'Сразу открывать вкладку «Набор» при запуске';

  @override
  String get sectionBlocking => 'Конфиденциальность';

  @override
  String get spamProtection => 'Поиск по SHA-256 и защита от парсинга';

  @override
  String get bindPhone => 'Привязать номер телефона (хэш)';

  @override
  String get phoneNumberLabel => 'Номер (+79991234567)';

  @override
  String get phoneBound => 'Хэш номера обновлён';

  @override
  String get sectionAccount => 'Аккаунт';

  @override
  String get signOut => 'Выйти';

  @override
  String get signIn => 'Войти';

  @override
  String get register => 'Регистрация';

  @override
  String get emailLabel => 'Email';

  @override
  String get passwordLabel => 'Пароль (от 6 символов)';

  @override
  String get displayNameLabel => 'Ваше имя';

  @override
  String get mute => 'Микрофон';

  @override
  String get speaker => 'Динамик';

  @override
  String get keypad => 'Клавиши';

  @override
  String get endCall => 'Сброс';

  @override
  String get aboutPhone => 'Сведения о «Телефоне»';

  @override
  String get aboutPhoneSub =>
      'WebRTC DTLS-SRTP • Бесплатный стек Spark + Worker';

  @override
  String get permissionsTitle => 'Разрешения';

  @override
  String get permissionsSub => 'Микрофон и уведомления';

  @override
  String get verificationSent => 'Письмо подтверждения отправлено';

  @override
  String get searchHint => 'Поиск...';
}
