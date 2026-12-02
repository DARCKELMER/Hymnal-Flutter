// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appName => 'Гимны';

  @override
  String get home => 'Главная';

  @override
  String get lists => 'Списки';

  @override
  String get favorites => 'Избранное';

  @override
  String get settings => 'Настройки';

  @override
  String get history => 'История';

  @override
  String get search => 'Поиск';

  @override
  String get searchHint => 'Поиск гимнов...';

  @override
  String get noHymnsFound => 'Гимны не найдены';

  @override
  String get numeric => 'По номеру';

  @override
  String get alpha => 'По алфавиту';

  @override
  String get thematic => 'По темам';

  @override
  String get selectedHymnal => 'Выбранный сборник';

  @override
  String get selectHymnal => 'Выбрать сборник';

  @override
  String get welcomeTitle => 'Добро пожаловать в приложение «Гимны»';

  @override
  String get welcomeSubtitle => 'Выберите сборник, чтобы начать просмотр';

  @override
  String get hymnNumber => 'Номер гимна';

  @override
  String get enterHymnNumber => 'Введите номер гимна';

  @override
  String get openHymn => 'Открыть гимн';

  @override
  String get go => 'Перейти';

  @override
  String get invalidHymnNumber => 'Пожалуйста, введите правильный номер гимна';

  @override
  String get hymnNotFound => 'Гимн не найден';

  @override
  String get hymnalNotSelected => 'Сборник не выбран';

  @override
  String get clearHistory => 'Очистить историю';

  @override
  String get clearHistoryConfirm =>
      'Вы уверены, что хотите очистить историю? Это действие нельзя отменить.';

  @override
  String get historyCleared => 'История очищена';

  @override
  String get clearFavorites => 'Очистить избранное';

  @override
  String get clearFavoritesConfirm =>
      'Вы уверены, что хотите очистить все избранное? Это действие нельзя отменить.';

  @override
  String get favoritesCleared => 'Избранное очищено';

  @override
  String get noFavoritesYet => 'В избранном пока ничего нет';

  @override
  String get addHymnsToFavorites =>
      'Добавляйте гимны в избранное со страницы гимна';

  @override
  String get noHistoryYet => 'История пуста';

  @override
  String removeFavorite(String title) {
    return 'Удалить «$title» из избранного?';
  }

  @override
  String get removeFavoriteTitle => 'Удалить из избранного';

  @override
  String get cancel => 'Отмена';

  @override
  String get remove => 'Удалить';

  @override
  String get undo => 'Отменить действие';

  @override
  String get actionReversed => 'Действие отменено';

  @override
  String hymnRange(int start, int end) {
    return 'Гимны $start–$end';
  }

  @override
  String get appearance => 'Внешний вид';

  @override
  String get theme => 'Тема';

  @override
  String get themeSystem => 'Системная';

  @override
  String get themeLight => 'Светлая';

  @override
  String get themeDark => 'Темная';

  @override
  String get fontSize => 'Размер шрифта';

  @override
  String get backgroundImage => 'Фоновое изображение';

  @override
  String get showBackgroundImage => 'Показывать фоновое изображение';

  @override
  String get playback => 'Воспроизведение';

  @override
  String get keepScreenOn => 'Не выключать экран';

  @override
  String get keepScreenOnDesc => 'Экран не будет гаснуть или выключаться';

  @override
  String get continuousPlay => 'Автовоспроизведение';

  @override
  String get data => 'Данные';

  @override
  String get clearHistoryDesc => 'Удалить все недавно просмотренные гимны';

  @override
  String get clearFavoritesDesc => 'Удалить все избранные гимны';

  @override
  String get about => 'О приложении';

  @override
  String get website => 'Веб-сайт';

  @override
  String get contribute => 'Помочь проекту';

  @override
  String get contactUs => 'Связаться с нами';

  @override
  String get repository => 'Репозиторий GitHub';

  @override
  String get rateApp => 'Оценить приложение';

  @override
  String get version => 'Версия';

  @override
  String get licenses => 'Лицензии';

  @override
  String sheetMusicTitle(int number) {
    return 'Ноты — Гимн $number';
  }

  @override
  String failedToLoadImage(String error) {
    return 'Не удалось загрузить изображение: $error';
  }

  @override
  String get noSheetMusicAvailable => 'Для этого сборника нет нот';

  @override
  String noSheetMusicFound(int number) {
    return 'Ноты для гимна $number не найдены';
  }

  @override
  String get share => 'Поделиться';

  @override
  String get copy => 'Копировать';

  @override
  String get viewLyrics => 'Посмотреть текст';

  @override
  String get instrumental => 'Инструментал';

  @override
  String get sung => 'Вокал';

  @override
  String get hymnalLanguage => 'Язык';

  @override
  String get clearAll => 'Очистить все';

  @override
  String get clear => 'Очистить';

  @override
  String hymnTitle(int number) {
    return 'Гимн $number';
  }

  @override
  String sharedFromApp(String iOSLink, String androidLink) {
    return '\n---\n✨ Откройте для себя больше гимнов в приложении «Сборник гимнов»\nСкачать здесь:\niOS: $iOSLink\nAndroid: $androidLink';
  }

  @override
  String get nowPlaying => 'Сейчас играет';

  @override
  String get noAudioPlaying => 'Аудио не воспроизводится';

  @override
  String get sectionHymnal => 'Гимны';

  @override
  String get sectionAppearance => 'Внешний вид';

  @override
  String get sectionBehavior => 'Поведение';

  @override
  String get sectionDataManagement => 'Управление данными';

  @override
  String get sectionAbout => 'О приложении';

  @override
  String get backgroundImageSubtitle => 'Показывать фон на экранах';

  @override
  String get clearHistorySubtitle => 'Удалить все недавно просмотренные гимны';

  @override
  String get clearFavoritesSubtitle => 'Удалить все избранные гимны';

  @override
  String get githubRepo => 'Репозиторий GitHub';

  @override
  String get selectTheme => 'Выбрать тему';

  @override
  String get appStore => 'App Store';

  @override
  String get playStore => 'Play Маркет';

  @override
  String couldNotLaunch(String url) {
    return 'Не удалось открыть $url';
  }

  @override
  String errorOpeningLink(String error) {
    return 'Ошибка при открытии ссылки: $error';
  }

  @override
  String get none => 'Нет';

  @override
  String applicationLegalese(String year) {
    return '© $year GoGoShift';
  }

  @override
  String get aboutDevelopers =>
      'Создано с преданностью Кэтрин Кастильо и Исааком Ребольедо.';

  @override
  String get glassLabTitle => 'Лаборатория стекла';

  @override
  String get glassLabSubtitle =>
      'Только отладка: проверка эффекта Liquid Glass';

  @override
  String get glassLabTint => 'Оттенок';

  @override
  String get glassLabClear => 'Прозрачное';

  @override
  String get glassLabTinted => 'Тонированное';

  @override
  String get glassLabForceFake => 'Принудительно FakeGlass';

  @override
  String get glassLabAnimatedBackground => 'Анимированный фон';

  @override
  String get glassLabPerformanceOverlay => 'Оверлей производительности';

  @override
  String get playerPlay => 'Воспроизвести';

  @override
  String get playerPause => 'Пауза';

  @override
  String get glassLabWater => 'Блестящая вода';

  @override
  String get playerClose => 'Закрыть плеер';

  @override
  String get playerNextHymn => 'Следующий гимн';

  @override
  String get playerPreviousHymn => 'Предыдущий гимн';

  @override
  String get glassLabPlayOwnLens => 'Своя линза у капли ▶';

  @override
  String get playerShowControls => 'Показать настройки';

  @override
  String get playerHideControls => 'Скрыть настройки';

  @override
  String get playerSeekBack => 'Назад на 10 секунд';

  @override
  String get playerSeekForward => 'Вперёд на 10 секунд';

  @override
  String get playerJumpStart => 'Начало';

  @override
  String get playerJumpMiddle => 'Середина';

  @override
  String get playerJumpEnd => 'Конец';

  @override
  String get playerPosition => 'Позиция гимна';

  @override
  String playerSpeed(int value) {
    return 'Скорость $value×';
  }

  @override
  String get playerGoToStart => 'Перейти к началу';

  @override
  String get playerGoToMiddle => 'Перейти к середине';

  @override
  String get playerGoToEnd => 'Перейти к концу';

  @override
  String get glassTint => 'Стекло';

  @override
  String get glassTransparent => 'Прозрачное';

  @override
  String get glassTinted => 'Тонированное';

  @override
  String get glassTintForced => 'Тонировано: включён высокий контраст';

  @override
  String get glassCatalogTitle => 'Каталог стекла';

  @override
  String get glassCatalogSubtitle => 'Только отладка: компоненты редизайна';

  @override
  String get glassCatalogButtons => 'Кнопки';

  @override
  String get glassCatalogControls => 'Элементы управления';

  @override
  String get glassCatalogNavigation => 'Навигация';

  @override
  String get glassCatalogLyrics => 'Текст';

  @override
  String get sheetMusic => 'Ноты';

  @override
  String get playerOpen => 'Открыть плеер';

  @override
  String get searchEmptyHint => 'Ищите по номеру, названию или тексту';

  @override
  String get recentSearches => 'Недавние поиски';

  @override
  String get removeRecentSearch => 'Удалить из недавних';

  @override
  String searchResultsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count гимна',
      many: '$count гимнов',
      few: '$count гимна',
      one: '1 гимн',
    );
    return '$_temp0';
  }

  @override
  String get selectHymnPrompt => 'Выберите гимн из списка';

  @override
  String get appFullName => 'Адвентистский гимнарий';

  @override
  String get hymnDoesNotExist => 'Не существует';

  @override
  String get deleteDigit => 'Удалить последнюю цифру';

  @override
  String get clearNumber => 'Очистить номер';

  @override
  String sectionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count раздела',
      many: '$count разделов',
      few: '$count раздела',
      one: '1 раздел',
    );
    return '$_temp0';
  }

  @override
  String hymnOfTotal(int number, int total) {
    return 'Гимн $number из $total';
  }

  @override
  String get nextHymnCard => 'Следующий гимн';

  @override
  String get favoriteAdd => 'Добавить в избранное';

  @override
  String get favoriteRemove => 'Удалить из избранного';

  @override
  String get upNext => 'Далее';

  @override
  String get continuousShort => 'Подряд';

  @override
  String get closePlayer => 'Закрыть';

  @override
  String get sectionBackground => 'Фон';

  @override
  String get credits => 'Благодарности';

  @override
  String get creditsBasedOn =>
      'Основано на Hymnal-Flutter от Isaac R. (GoGoShift).';

  @override
  String get creditsRedesign => 'Дизайн Liquid Glass: Elmer Calla Huayhua.';

  @override
  String pageOfTotal(int page, int total) {
    return 'Страница $page из $total';
  }

  @override
  String get lyricsShort => 'Текст';

  @override
  String get zoomIn => 'Увеличить';

  @override
  String get zoomOut => 'Уменьшить';

  @override
  String get backgroundAutoChange => 'Менять фон автоматически';

  @override
  String get backgroundAutoChangeSubtitle => 'Плавный переход между пейзажами';

  @override
  String get backgroundOnOpen => 'При запуске';

  @override
  String get backgroundPerHymn => 'Каждый гимн';

  @override
  String get backgroundEvery5Min => '5 мин';

  @override
  String get changeBackground => 'Сменить пейзаж';

  @override
  String get photoCredits => 'Фоновые фото';

  @override
  String get developer => 'Разработчик';

  @override
  String get developerSubtitle => 'Кто переработал приложение';

  @override
  String get developerRole => 'Системный инженер · Cloud DevOps';

  @override
  String get developerRedesign => 'Автор дизайна Liquid Glass этого приложения';

  @override
  String get developerSpecialty => 'Специализация';

  @override
  String get developerStack => 'Разработка';

  @override
  String get developerContact => 'Контакты';

  @override
  String get developerEmail => 'Почта';

  @override
  String get developerCloudDevOps => 'Cloud DevOps';

  @override
  String get developerLinux => 'Серверы Linux';

  @override
  String get licensesHymnsTitle => 'Гимны и музыка';

  @override
  String get licensesHymnsBody =>
      'Слова и музыка каждого гимна принадлежат их авторам и издателям. Если гимн защищён авторским правом, уведомление указано под его названием, рядом с авторами.';

  @override
  String get licensesFonts => 'Шрифты';

  @override
  String get licensesPackages => 'Пакеты кода';

  @override
  String get licensesPackagesBody =>
      'Компоненты с открытым кодом, которые использует приложение. Нажмите, чтобы увидеть лицензию.';

  @override
  String licensesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count лицензии',
      many: '$count лицензий',
      few: '$count лицензии',
      one: '$count лицензия',
    );
    return '$_temp0';
  }
}
