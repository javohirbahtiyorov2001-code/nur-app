// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appName => 'НУР';

  @override
  String get home => 'Главная';

  @override
  String get quran => 'Коран';

  @override
  String get adhkar => 'Азкар';

  @override
  String get habits => 'Привычки';

  @override
  String get settings => 'Настройки';

  @override
  String get prayerTimes => 'Время намаза';

  @override
  String get nextPrayer => 'Следующий намаз';

  @override
  String get fajr => 'Фаджр';

  @override
  String get sunrise => 'Восход';

  @override
  String get dhuhr => 'Зухр';

  @override
  String get asr => 'Аср';

  @override
  String get maghrib => 'Магриб';

  @override
  String get isha => 'Иша';

  @override
  String get morningAdhkar => 'Утренние азкары';

  @override
  String get eveningAdhkar => 'Вечерние азкары';

  @override
  String get afterPrayer => 'После намаза';

  @override
  String get sleep => 'Перед сном';

  @override
  String get completed => 'Выполнено';

  @override
  String get streak => 'дней подряд';

  @override
  String get habitTracker => 'Трекер привычек';

  @override
  String get dailySunnah => 'Ежедневная Сунна';

  @override
  String get signIn => 'Войти';

  @override
  String get signUp => 'Регистрация';

  @override
  String get signOut => 'Выйти';

  @override
  String get email => 'Email';

  @override
  String get password => 'Пароль';

  @override
  String get name => 'Ваше имя';

  @override
  String get continueWithGoogle => 'Войти через Google';

  @override
  String get continueWithEmail => 'Войти через Email';

  @override
  String get welcomeBack => 'С возвращением';

  @override
  String get bismillah => 'Бисмиллях';

  @override
  String get assalamualaikum => 'Ассаляму Алейкум';

  @override
  String prayerReminder(String prayer) {
    return 'Время намаза $prayer';
  }

  @override
  String get locationPermission => 'Нужен доступ к геолокации для точного времени намаза';

  @override
  String get allow => 'Разрешить';

  @override
  String get skip => 'Пропустить';

  @override
  String get save => 'Сохранить';

  @override
  String get done => 'Готово';

  @override
  String get cancel => 'Отмена';

  @override
  String get search => 'Поиск';

  @override
  String get surah => 'Сура';

  @override
  String get verse => 'Аят';

  @override
  String get juz => 'Джуз';

  @override
  String get page => 'Страница';

  @override
  String get translation => 'Перевод';

  @override
  String get transliteration => 'Транслитерация';

  @override
  String get arabic => 'Арабский';

  @override
  String get count => 'Счётчик';

  @override
  String get reset => 'Сбросить';

  @override
  String get share => 'Поделиться';

  @override
  String get copy => 'Копировать';

  @override
  String get bookmark => 'Закладка';

  @override
  String get today => 'Сегодня';

  @override
  String get yesterday => 'Вчера';

  @override
  String get thisWeek => 'На этой неделе';

  @override
  String get goodMorning => 'Доброе утро';

  @override
  String get goodEvening => 'Добрый вечер';

  @override
  String get goodNight => 'Спокойной ночи';

  @override
  String get timeForFajr => 'Время Фаджра';

  @override
  String get dailyGoal => 'Дневная цель';

  @override
  String get language => 'Язык';

  @override
  String get calcMethod => 'Метод расчёта';

  @override
  String get notifications => 'Уведомления';

  @override
  String get about => 'О приложении';

  @override
  String get version => 'Версия';

  @override
  String get onboarding1Title => 'Укрепи связь с Аллахом';

  @override
  String get onboarding1Desc => 'Ежедневные напоминания, азкары и наставления по Корану';

  @override
  String get onboarding2Title => 'Не пропускай намаз';

  @override
  String get onboarding2Desc => 'Точное время намаза по вашему местоположению с красивыми напоминаниями';

  @override
  String get onboarding3Title => 'Формируй духовные привычки';

  @override
  String get onboarding3Desc => 'Отслеживай Сунну, серию азкаров и прогресс чтения Корана';

  @override
  String get getStarted => 'Начать';

  @override
  String get next => 'Далее';

  @override
  String get noAccountYet => 'Нет аккаунта? ';

  @override
  String get alreadyHaveAccount => 'Уже есть аккаунт? ';
}
