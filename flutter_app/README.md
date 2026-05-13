# Master.tj

`Master.tj` — это Flutter-приложение для поиска домашних мастеров, заказа услуг, общения с исполнителями и управления встроенным магазином инструментов. Проект поддерживает несколько ролей пользователей, многоязычный интерфейс, светлую и тёмную тему, а также локальное хранение данных.

## Назначение проекта

Приложение создано как сервис-маркетплейс для:

- клиентов, которые хотят найти мастера и оформить заказ
- мастеров, которые хотят получать заявки и управлять своими услугами
- администраторов, которые управляют заказами, мастерами, товарами, промокодами, отзывами и настройками платформы

Основные направления продукта:

- поиск услуг по категориям
- бронирование мастеров
- общение с мастерами в чате
- управление профилем и историей заказов
- встроенный магазин и корзина
- административные и служебные сценарии

## Технологический стек

- Flutter
- Dart
- Material 3
- Provider
- Shared Preferences
- HTTP
- Intl
- Flutter Localizations
- Google Fonts
- Flutter Animate

## Поддерживаемые языки

На данный момент приложение поддерживает:

- Русский: `ru`
- Английский: `en`
- Таджикский: `tg`

Файлы локализации:

- [app_ru.arb](/c:/Users/HP/Desktop/flutter_windows_3.41.9-stable/flutter_app/lib/l10n/app_ru.arb)
- [app_en.arb](/c:/Users/HP/Desktop/flutter_windows_3.41.9-stable/flutter_app/lib/l10n/app_en.arb)
- [app_tg.arb](/c:/Users/HP/Desktop/flutter_windows_3.41.9-stable/flutter_app/lib/l10n/app_tg.arb)

Сгенерированный слой локализации:

- [app_localizations.dart](/c:/Users/HP/Desktop/flutter_windows_3.41.9-stable/flutter_app/lib/l10n/app_localizations.dart)
- [app_localizations_ru.dart](/c:/Users/HP/Desktop/flutter_windows_3.41.9-stable/flutter_app/lib/l10n/app_localizations_ru.dart)
- [app_localizations_en.dart](/c:/Users/HP/Desktop/flutter_windows_3.41.9-stable/flutter_app/lib/l10n/app_localizations_en.dart)
- [app_localizations_tg.dart](/c:/Users/HP/Desktop/flutter_windows_3.41.9-stable/flutter_app/lib/l10n/app_localizations_tg.dart)

## Темы и внешний вид

Приложение поддерживает:

- светлую тему
- тёмную тему
- сохранение выбранной темы между запусками

Логика тем находится здесь:

- [app_themes.dart](/c:/Users/HP/Desktop/flutter_windows_3.41.9-stable/flutter_app/lib/core/app_themes.dart)
- [app_settings.dart](/c:/Users/HP/Desktop/flutter_windows_3.41.9-stable/flutter_app/lib/core/app_settings.dart)

Выбранные язык, тема и валюта сохраняются локально и вызывают полную перестройку `MaterialApp` через `ChangeNotifier`.

## Валюта

Приложение поддерживает отображение цен в:

- TJS
- USD
- RUB

Форматирование денег вынесено в:

- [money_format.dart](/c:/Users/HP/Desktop/flutter_windows_3.41.9-stable/flutter_app/lib/core/money_format.dart)

Сейчас основное направление проекта ориентировано на таджикский сомони.

## Обзор архитектуры

В проекте используется практичная Flutter-архитектура с гибридной организацией:

- `MaterialApp` настраивается в [main.dart](/c:/Users/HP/Desktop/flutter_windows_3.41.9-stable/flutter_app/lib/main.dart)
- глобальные настройки приложения управляются через `Provider` и `ChangeNotifier`
- многие рабочие коллекции обновляются через `ValueNotifier`
- каталоги, сидовые данные и хранилища вынесены в `lib/data`
- переводы реализованы через Flutter `l10n`

Важное замечание:

- большая часть экранов и логики интерфейса сейчас реализована в одном файле: [main.dart](/c:/Users/HP/Desktop/flutter_windows_3.41.9-stable/flutter_app/lib/main.dart)

То есть проект уже функционален, но пока ещё не полностью разделён по feature-модулям. По сути это богатый по возможностям прототип, близкий к MVP/production-base.

## Структура проекта

```text
flutter_app/
  lib/
    main.dart
    core/
      app_settings.dart
      app_themes.dart
      money_format.dart
    data/
      admins_db.dart
      app_data.dart
      remote_user_registry.dart
      storage_helper.dart
      users_db.dart
    l10n/
      app_*.arb
      app_localizations*.dart
      catalog_access.dart
      context_ext.dart
      tg_material_delegate.dart
  assets/
  android/
  ios/
  web/
  windows/
```

## Основные слои проекта

### UI-слой

Большинство экранов, маршрутов, виджетов и page-логики находятся в:

- [main.dart](/c:/Users/HP/Desktop/flutter_windows_3.41.9-stable/flutter_app/lib/main.dart)

### Core-слой

- [app_settings.dart](/c:/Users/HP/Desktop/flutter_windows_3.41.9-stable/flutter_app/lib/core/app_settings.dart): язык, тема, валюта
- [app_themes.dart](/c:/Users/HP/Desktop/flutter_windows_3.41.9-stable/flutter_app/lib/core/app_themes.dart): конфигурация светлой и тёмной темы
- [money_format.dart](/c:/Users/HP/Desktop/flutter_windows_3.41.9-stable/flutter_app/lib/core/money_format.dart): форматирование цен

### Data-слой

- [app_data.dart](/c:/Users/HP/Desktop/flutter_windows_3.41.9-stable/flutter_app/lib/data/app_data.dart): категории, услуги, статические данные мастеров, локализованные имена
- [admins_db.dart](/c:/Users/HP/Desktop/flutter_windows_3.41.9-stable/flutter_app/lib/data/admins_db.dart): данные и логика администраторов
- [users_db.dart](/c:/Users/HP/Desktop/flutter_windows_3.41.9-stable/flutter_app/lib/data/users_db.dart): данные и логика пользователей
- [storage_helper.dart](/c:/Users/HP/Desktop/flutter_windows_3.41.9-stable/flutter_app/lib/data/storage_helper.dart): обёртка над локальным хранилищем
- [remote_user_registry.dart](/c:/Users/HP/Desktop/flutter_windows_3.41.9-stable/flutter_app/lib/data/remote_user_registry.dart): опциональная синхронизация регистраций через Supabase/PostgREST

## Управление состоянием

В проекте используются:

- `Provider` для глобальных настроек приложения
- `ChangeNotifier` для реактивных настроек интерфейса
- `ValueNotifier` для лёгкого обновления списков и флагов
- локальный `StatefulWidget`-state для логики отдельных экранов

Примеры данных, которые управляются через state:

- текущий язык
- текущая тема
- текущая валюта
- авторизация и сессия
- избранное
- заказы
- мастера
- товары
- заявки
- промокоды

## Хранение данных

Локальное хранение основано на `shared_preferences`.

Сохраняются:

- выбранный язык
- выбранная тема
- выбранная валюта
- телефон и PIN текущей сессии
- локальные сущности: пользователи, мастера, товары, заявки и другое рабочее состояние

Обёртка:

- [storage_helper.dart](/c:/Users/HP/Desktop/flutter_windows_3.41.9-stable/flutter_app/lib/data/storage_helper.dart)

## Опциональная удалённая синхронизация

В проекте есть опциональная синхронизация регистраций через Supabase/PostgREST.

Реализация:

- [remote_user_registry.dart](/c:/Users/HP/Desktop/flutter_windows_3.41.9-stable/flutter_app/lib/data/remote_user_registry.dart)

Возможности:

- отправка зарегистрированных пользователей в удалённое хранилище
- подтягивание зарегистрированных пользователей с других устройств при старте приложения

Переменные окружения:

- `SUPABASE_URL`
- `SUPABASE_ANON_KEY`

## Основные пользовательские сценарии

### Сценарий клиента

- онбординг
- вход по номеру телефона
- создание PIN и вход по PIN
- открытие главного экрана
- просмотр категорий и услуг
- открытие деталей категории
- поиск мастеров рядом
- просмотр профиля мастера
- запись к мастеру
- чат с мастером
- управление заказами, избранным, адресами, способами оплаты, уведомлениями и настройками
- переход в магазин и корзину

### Сценарий мастера

- открытие экрана `Стать мастером`
- отправка заявки мастера
- доступ в кабинет мастера
- управление собственными услугами

### Сценарий администратора

- открытие кабинета администратора
- управление заказами
- управление мастерами
- управление выручкой
- управление магазином
- управление складом
- управление промокодами
- управление отзывами
- управление рассылками
- управление настройками, аудитом, финансами и новыми пользователями

## Экраны приложения

Ниже приведена основная карта экранов, реализованных в `main.dart`.

### Вход и авторизация

- `OnboardingScreen`
- `LoginScreen`
- `PinCodeScreen`

### Основная навигация

- `DashboardScreen`
- `HomeScreen`
- `ServicesScreen`
- `ChatsScreen`
- `ProfileScreen`

### Поиск услуг и бронирование

- `CategoryDetailScreen`
- `MastersNearbyScreen`
- `MasterDetailScreen`
- `BookingScreen`

### Личный кабинет пользователя

- `OrderHistoryScreen`
- `CartScreen`
- `ShopScreen`
- `PaymentMethodsScreen`
- `MyAddressesScreen`
- `NotificationsScreen`
- `SecurityScreen`
- `SettingsScreen`
- `HelpSupportScreen`
- `OrdersScreen`
- `FavoritesScreen`
- `PaymentsScreen`

### Сторона мастера

- `BecomeMasterScreen`
- `MasterCabinetScreen`
- `AddServiceScreen`

### Административная часть

- `AdminOrdersScreen`
- `AdminMastersScreen`
- `AdminRevenueScreen`
- `AdminCabinetScreen`
- `SuperAdminCabinetScreen`
- `AdminStoreManagementScreen`
- `AdminWarehouseScreen`
- `AdminPromoScreen`
- `AdminReviewsScreen`
- `AdminBroadcastScreen`
- `AdminManagementScreen`
- `AdminSettingsScreen`
- `AdminAuditScreen`
- `AdminFinanceScreen`
- `AdminNewUsersScreen`
- `AdminRatingScreen`

## Основные возможности

### Авторизация

- вход по номеру телефона
- вход и подтверждение через PIN
- восстановление локальной сессии при старте

### Локализация

- русский, английский и таджикский языки
- локализованные названия услуг и категорий
- переведённые элементы интерфейса
- кастомный delegate для таджикской Material-localization

### Маркетплейс услуг

- каталог категорий
- поиск услуг
- страницы категорий
- карточки мастеров
- детальные страницы мастеров
- локализация специализаций и услуг

### Бронирование

- выбор даты
- выбор времени
- ввод адреса и комментария
- создание записи/чата по заказу

### Чаты

- список чатов
- экран переписки
- сценарии поддержки

### Профиль

- личные данные
- настройки внешнего вида
- выбор региона, языка и валюты
- уведомления
- безопасность
- помощь и поддержка

### Магазин

- каталог товаров
- фильтрация по категориям
- поиск
- скидки
- корзина

### Админ-панель

- управление товарами
- управление складом
- управление промокодами
- служебные и операционные экраны
- отзывы, модерация и админские сценарии

## Используемые пакеты

Основные зависимости из [pubspec.yaml](/c:/Users/HP/Desktop/flutter_windows_3.41.9-stable/flutter_app/pubspec.yaml):

- `flutter`
- `flutter_localizations`
- `cupertino_icons`
- `flutter_animate`
- `google_fonts`
- `shared_preferences`
- `http`
- `intl`
- `provider`

Dev-зависимости:

- `flutter_test`
- `flutter_lints`
- `flutter_launcher_icons`

## Ресурсы

Настроенные assets:

- `assets/image.png`
- `assets/icon.png` для генерации иконки приложения

## Запуск проекта

### Требования

- Flutter SDK
- Dart SDK, входящий в Flutter
- любая целевая платформа Flutter: Windows, Android, iOS или Web

### Установка зависимостей

```bash
flutter pub get
```

### Запуск приложения

```bash
flutter run
```

### Примеры сборки

```bash
flutter build windows
flutter build apk
flutter build web
```

### Сборка с удалённой синхронизацией

```bash
flutter build apk --release --dart-define=SUPABASE_URL=https://your-project.supabase.co --dart-define=SUPABASE_ANON_KEY=your_key
```

## Текущее состояние архитектуры

- проект уже богат по функциям, но пока сильно завязан на `main.dart`
- при этом в проекте уже есть нормальная основа: `core`, `data`, `l10n`
- логичный следующий шаг развития — разнести код по feature-модулям: `auth`, `home`, `profile`, `admin`, `store`, `chat` и так далее

## Статус проекта

Сейчас это:

- активное Flutter-приложение
- многоязычный интерфейс
- локальное хранение данных
- поддержка светлой и тёмной темы
- клиентские, мастерские и админские сценарии
- опциональная удалённая синхронизация регистраций

Проект подходит как:

- прототип маркетплейса услуг
- MVP для платформы поиска мастеров
- база для дальнейшей production-реорганизации

## Примечания

- В проекте ещё могут встречаться старые строки, смешанные языки или текст, который требует дальнейшей чистки.
- Так как значительная часть интерфейса находится внутри `main.dart`, изменения лучше вносить аккуратно и проверять экран за экраном.
