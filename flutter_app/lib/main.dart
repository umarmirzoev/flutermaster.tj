import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:master_chas/core/app_settings.dart';
import 'package:master_chas/core/app_themes.dart';
import 'package:master_chas/core/money_format.dart';
import 'package:master_chas/l10n/app_localizations.dart';
import 'package:master_chas/l10n/context_ext.dart';
import 'package:master_chas/l10n/catalog_access.dart';
import 'package:master_chas/l10n/tg_material_delegate.dart';
import 'data/storage_helper.dart';
import 'package:master_chas/data/app_data.dart';
import 'data/admins_db.dart';
import 'data/remote_user_registry.dart';

// Main application file for Master Chas
final ValueNotifier<bool> masterApplicationSent = ValueNotifier(false);

extension ThemeColors on BuildContext {
  Color get bgColor => Theme.of(this).scaffoldBackgroundColor;
  Color get scaffoldBackgroundColor => Theme.of(this).scaffoldBackgroundColor;
  Color get primaryColor => Theme.of(this).colorScheme.primary;
  Color get cardColor => Theme.of(this).colorScheme.surfaceContainerLow;
  Color get textColor => Theme.of(this).colorScheme.onSurface;
  Color get textSecondary => Theme.of(this).colorScheme.onSurfaceVariant;
  Color get hintColor => Theme.of(this).colorScheme.onSurfaceVariant;
  Color get dividerColor => Theme.of(this).colorScheme.outlineVariant;
  Color get surfaceColor => Theme.of(this).colorScheme.surfaceContainerHighest;
  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;
  Color get elevatedCardColor => isDarkMode
      ? Theme.of(this).colorScheme.surfaceContainer
      : Colors.white;
  List<BoxShadow> get softShadow => isDarkMode
      ? [
          BoxShadow(
            color: Colors.black.withOpacity(0.28),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ]
      : [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ];
}

String tr(
  BuildContext context, {
  required String ru,
  required String en,
  required String tg,
}) {
  return switch (Localizations.localeOf(context).languageCode) {
    'en' => en,
    'tg' => tg,
    _ => ru,
  };
}

String unitLabel(BuildContext context, String unit) {
  return switch (unit) {
    'шт' => tr(context, ru: 'шт', en: 'item', tg: 'дона'),
    'м' => tr(context, ru: 'м', en: 'm', tg: 'м'),
    'м2' || 'м²' => tr(context, ru: 'м²', en: 'sq m', tg: 'м²'),
    _ => unit,
  };
}

bool _isGenericUserName(String name) {
  final normalized = name.trim().toLowerCase();
  return normalized == 'user' ||
      normalized == 'пользователь' ||
      normalized == 'корбар';
}

String localizedMasterSpecialty(BuildContext context, String specialty) {
  return switch (specialty) {
    'All' => tr(context, ru: 'Все', en: 'All', tg: 'Ҳама'),
    'Electrical' ||
    'Electrician' => tr(context, ru: 'Электрика', en: 'Electrical', tg: 'Барқ'),
    'Plumbing' || 'Plumber' => tr(
      context,
      ru: 'Сантехника',
      en: 'Plumbing',
      tg: 'Сантехника',
    ),
    'Finishing' => tr(context, ru: 'Отделка', en: 'Finishing', tg: 'Пардоз'),
    'Furniture & doors' || 'Carpenter' => tr(
      context,
      ru: 'Мебель и двери',
      en: 'Furniture & doors',
      tg: 'Мебел ва дарҳо',
    ),
    'CCTV' => tr(context, ru: 'Видеонаблюдение', en: 'CCTV', tg: 'Камераҳо'),
    'Air conditioning' => tr(
      context,
      ru: 'Кондиционеры',
      en: 'Air conditioning',
      tg: 'Кондитсионер',
    ),
    'Cleaning' ||
    'Cleaner' => tr(context, ru: 'Уборка', en: 'Cleaning', tg: 'Тозакунӣ'),
    'Floors & laminate' => tr(
      context,
      ru: 'Полы и ламинат',
      en: 'Floors & laminate',
      tg: 'Фарш ва ламинат',
    ),
    'Painter' => tr(context, ru: 'Маляр', en: 'Painter', tg: 'Рангмол'),
    'Appliance repair' => tr(
      context,
      ru: 'Ремонт техники',
      en: 'Appliance repair',
      tg: 'Таъмири техника',
    ),
    'Welder' => tr(context, ru: 'Сварщик', en: 'Welder', tg: 'Кафшергар'),
    'Tiler' => tr(context, ru: 'Плиточник', en: 'Tiler', tg: 'Плиткачин'),
    'Moving help' => tr(
      context,
      ru: 'Грузоперевозки',
      en: 'Moving help',
      tg: 'Боркашонӣ',
    ),
    _ => specialty,
  };
}

String localizedMasterServiceName(BuildContext context, String name) {
  return switch (name) {
    'Outlet replacement' => tr(
      context,
      ru: 'Замена розетки',
      en: 'Outlet replacement',
      tg: 'Ивази розетка',
    ),
    'Chandelier installation' => tr(
      context,
      ru: 'Установка люстры',
      en: 'Chandelier installation',
      tg: 'Насби люстра',
    ),
    'Wiring installation' => tr(
      context,
      ru: 'Монтаж проводки',
      en: 'Wiring installation',
      tg: 'Кашидани ноқил',
    ),
    'Electrical panel setup' => tr(
      context,
      ru: 'Сборка щита',
      en: 'Electrical panel setup',
      tg: 'Насби щиток',
    ),
    'Diagnostics' => tr(
      context,
      ru: 'Диагностика',
      en: 'Diagnostics',
      tg: 'Ташхис',
    ),
    'Faucet replacement' => tr(
      context,
      ru: 'Замена смесителя',
      en: 'Faucet replacement',
      tg: 'Ивази кран',
    ),
    'Toilet installation' => tr(
      context,
      ru: 'Установка унитаза',
      en: 'Toilet installation',
      tg: 'Насби унитаз',
    ),
    'Boiler repair' => tr(
      context,
      ru: 'Ремонт бойлера',
      en: 'Boiler repair',
      tg: 'Таъмири бойлер',
    ),
    'Pipe replacement' => tr(
      context,
      ru: 'Замена труб',
      en: 'Pipe replacement',
      tg: 'Ивази қубур',
    ),
    'Drain unclogging' => tr(
      context,
      ru: 'Прочистка слива',
      en: 'Drain unclogging',
      tg: 'Тозакунии обрав',
    ),
    'Wall plastering' => tr(
      context,
      ru: 'Штукатурка стен',
      en: 'Wall plastering',
      tg: 'Штукатуркаи девор',
    ),
    'Tile installation' => tr(
      context,
      ru: 'Укладка плитки',
      en: 'Tile installation',
      tg: 'Гузоштани плитка',
    ),
    'Wall putty' => tr(
      context,
      ru: 'Шпаклевка стен',
      en: 'Wall putty',
      tg: 'Шпаклёвкаи девор',
    ),
    'Wall painting' => tr(
      context,
      ru: 'Покраска стен',
      en: 'Wall painting',
      tg: 'Рангкунии девор',
    ),
    'Reveals' => tr(context, ru: 'Откосы', en: 'Reveals & openings', tg: 'Откосҳо'),
    'Wardrobe assembly' => tr(
      context,
      ru: 'Сборка шкафа',
      en: 'Wardrobe assembly',
      tg: 'Ҷамъкунии шкаф',
    ),
    'Door installation' => tr(
      context,
      ru: 'Установка двери',
      en: 'Door installation',
      tg: 'Насби дар',
    ),
    'Lock installation' => tr(
      context,
      ru: 'Установка замка',
      en: 'Lock installation',
      tg: 'Насби қулф',
    ),
    'Bed assembly' => tr(
      context,
      ru: 'Сборка кровати',
      en: 'Bed assembly',
      tg: 'Ҷамъкунии кат',
    ),
    'Kitchen assembly' => tr(
      context,
      ru: 'Сборка кухни',
      en: 'Kitchen assembly',
      tg: 'Ҷамъкунии ошхона',
    ),
    'Camera installation' => tr(
      context,
      ru: 'Установка камеры',
      en: 'Camera installation',
      tg: 'Насби камера',
    ),
    'DVR setup' => tr(
      context,
      ru: 'Настройка регистратора',
      en: 'DVR setup',
      tg: 'Танзими сабткунанда',
    ),
    'Cable routing' => tr(
      context,
      ru: 'Прокладка кабеля',
      en: 'Cable routing',
      tg: 'Кашидани кабел',
    ),
    'Intercom installation' => tr(
      context,
      ru: 'Установка домофона',
      en: 'Intercom installation',
      tg: 'Насби домофон',
    ),
    'Remote access setup' => tr(
      context,
      ru: 'Настройка удаленного доступа',
      en: 'Remote access setup',
      tg: 'Танзими дастрасии фосилавӣ',
    ),
    'AC installation' => tr(
      context,
      ru: 'Установка кондиционера',
      en: 'AC installation',
      tg: 'Насби кондитсионер',
    ),
    'Filter cleaning' => tr(
      context,
      ru: 'Чистка фильтра',
      en: 'Filter cleaning',
      tg: 'Тозакунии филтр',
    ),
    'Refrigerant refill' => tr(
      context,
      ru: 'Заправка фреоном',
      en: 'Refrigerant refill',
      tg: 'Пур кардани фреон',
    ),
    'Removal' => tr(context, ru: 'Демонтаж', en: 'Removal', tg: 'Демонтаж'),
    'Repair' => tr(context, ru: 'Ремонт', en: 'Repair', tg: 'Таъмир'),
    'Deep cleaning' => tr(
      context,
      ru: 'Глубокая уборка',
      en: 'Deep cleaning',
      tg: 'Тозакунии амиқ',
    ),
    'Post-renovation cleaning' => tr(
      context,
      ru: 'Уборка после ремонта',
      en: 'Post-renovation cleaning',
      tg: 'Тозакунӣ баъди таъмир',
    ),
    'Window washing' => tr(
      context,
      ru: 'Мытье окон',
      en: 'Window washing',
      tg: 'Шустани тиреза',
    ),
    'Upholstery cleaning' => tr(
      context,
      ru: 'Чистка мебели',
      en: 'Upholstery cleaning',
      tg: 'Тозакунии мебел',
    ),
    'Daily cleaning' => tr(
      context,
      ru: 'Ежедневная уборка',
      en: 'Daily cleaning',
      tg: 'Тозакунии ҳаррӯза',
    ),
    'Laminate installation' => tr(
      context,
      ru: 'Укладка ламината',
      en: 'Laminate installation',
      tg: 'Гузоштани ламинат',
    ),
    'Floor screed' => tr(
      context,
      ru: 'Стяжка пола',
      en: 'Floor screed',
      tg: 'Стяжкаи фарш',
    ),
    'Self-leveling floor' => tr(
      context,
      ru: 'Наливной пол',
      en: 'Self-leveling floor',
      tg: 'Фарши худҳамвор',
    ),
    'Linoleum installation' => tr(
      context,
      ru: 'Укладка линолеума',
      en: 'Linoleum installation',
      tg: 'Гузоштани линолеум',
    ),
    'Parquet installation' => tr(
      context,
      ru: 'Укладка паркета',
      en: 'Parquet installation',
      tg: 'Гузоштани паркет',
    ),
    'Consultation' => tr(
      context,
      ru: 'Консультация',
      en: 'Consultation',
      tg: 'Маслиҳат',
    ),
    'On-site visit' => tr(
      context,
      ru: 'Выезд на объект',
      en: 'On-site visit',
      tg: 'Омадани усто',
    ),
    'Estimate preparation' => tr(
      context,
      ru: 'Составление сметы',
      en: 'Estimate preparation',
      tg: 'Тартиб додани смета',
    ),
    _ => name,
  };
}

String localizedCurrentDisplayName(BuildContext context) {
  if (GlobalState.userPhone.isEmpty) return context.l10n.userLabel;

  final master = UserStorage.findMasterByPhone(GlobalState.userPhone);
  if (master != null) return master.localizedName(context);

  final user = UserStorage.getUser(GlobalState.userPhone);
  if (user != null) {
    return _isGenericUserName(user.name) ? context.l10n.userLabel : user.name;
  }

  final admin = AdminStorage.findByLogin(GlobalState.userPhone);
  if (admin != null) return admin.name;

  return context.l10n.userLabel;
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await StorageHelper.init();

  final appSettings = AppSettings();
  await appSettings.load();

  await RemoteUserRegistry.syncIntoLocal(UserStorage.importRemoteUser);

  print('MASTER_CHAS: Starting application...');
  try {
    // Р’РѕСЃСЃС‚Р°РЅРѕвРёС‚СЊ СЃРµСЃСЃРёСЋ РёР· localStorage РїСЂРё СЃС‚Р°СЂС‚Рµ
    print('MASTER_CHAS: Accessing localStorage...');
    final savedPhone = StorageHelper.getString('session_phone') ?? '';
    final savedPin = StorageHelper.getString('session_pin') ?? '';
    print('MASTER_CHAS: Saved data: phone=$savedPhone, pin=$savedPin');

    if (savedPhone.isNotEmpty && savedPin.isNotEmpty) {
      GlobalState.userPhone = savedPhone;
      GlobalState.userPin = savedPin;
      GlobalState.isLoggedIn = true;
    }
  } catch (e) {
    print('MASTER_CHAS: Error during startup: $e');
  }

  print('MASTER_CHAS: Initializing Data...');
  try {
    GlobalState.initPersistedData();
  } catch (e) {
    print('MASTER_CHAS: Error initializing persisted data: $e');
  }

  print('MASTER_CHAS: Running app...');
  runApp(
    ChangeNotifierProvider<AppSettings>.value(
      value: appSettings,
      child: const MasterChasApp(),
    ),
  );
}

class MasterChasApp extends StatelessWidget {
  const MasterChasApp({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppSettings>();
    return MaterialApp(
      key: ValueKey(
        'app-${app.locale.languageCode}-${app.currency.code}-${app.themeMode.name}',
      ),
      onGenerateTitle: (c) => AppLocalizations.of(c).appTitle,
      debugShowCheckedModeBanner: false,
      locale: app.locale,
      localizationsDelegates: const [
        TajikMaterialLocalizationsDelegate(),
        TajikCupertinoLocalizationsDelegate(),
        ...AppLocalizations.localizationsDelegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      themeMode: app.themeMode,
      theme: AppThemes.light(null),
      darkTheme: AppThemes.dark(null),
      home: GlobalState.isLoggedIn
          ? const DashboardScreen()
          : const OnboardingScreen(),
    );
  }
}

class GlobalState {
  static String userPhone = "";
  static String userPin = "";
  static bool isLoggedIn = false;
  static final ValueNotifier<Set<String>> favoritesNotifier = ValueNotifier({});
  static final ValueNotifier<List<Order>> ordersNotifier = ValueNotifier([]);

  /// РџРѕР»СѓС‡РёС‚СЊ РёРјСЏ РґР»СЏ РѕС‚РѕР±СЂР°Р¶РµРЅРёСЏ (РґРёРЅР°РјРёС‡РµСЃРєРё)
  static String get displayName {
    if (userPhone.isEmpty) return "User";
    // РЎРЅР°С‡Р°Р»Р° РёС‰РµРј СЃСЂРµРґРё РјР°СЃС‚РµСЂРѕв
    final master = UserStorage.findMasterByPhone(userPhone);
    if (master != null)
      return master.name.split(
        ' ',
      )[0]; // РўРѕР»СЊРєРѕ РёРјСЏ (Р±РµР· С„Р°РјРёР»РёРё)
    // РџРѕС‚РѕРј СЃСЂРµРґРё РѕР±С‹С‡РЅС‹С… РїРѕР»СЊР·РѕвР°С‚РµР»РµР№
    final user = UserStorage.getUser(userPhone);
    if (user != null) return user.name;
    // РџРѕС‚РѕРј СЃСЂРµРґРё Р°РґРјРёРЅРѕв
    final admin = AdminStorage.findByLogin(userPhone);
    if (admin != null) return admin.name;
    return "User";
  }

  /// РџРѕР»СѓС‡РёС‚СЊ РёРЅРёС†РёР°Р»С‹
  static String get initials {
    if (userPhone.isEmpty) return "П";
    final master = UserStorage.findMasterByPhone(userPhone);
    if (master != null) {
      final names = master.name.split(' ');
      return names.length > 1 ? "${names[0][0]}${names[1][0]}" : names[0][0];
    }
    final user = UserStorage.getUser(userPhone);
    if (user != null) return user.name[0];
    // РџРѕС‚РѕРј СЃСЂРµРґРё Р°РґРјРёРЅРѕв
    final admin = AdminStorage.findByLogin(userPhone);
    if (admin != null) return admin.name[0];
    return "П";
  }

  /// РЎРѕС…СЂР°РЅРёС‚СЊ СЃРµСЃСЃРёСЋ в localStorage
  static void saveSession() {
    StorageHelper.setString('session_phone', userPhone);
    StorageHelper.setString('session_pin', userPin);
    isLoggedIn = true;
  }

  /// РћС‡РёСЃС‚РёС‚СЊ СЃРµСЃСЃРёСЋ (вС‹С…РѕРґ)
  static void clearSession() {
    StorageHelper.remove('session_phone');
    StorageHelper.remove('session_pin');
    userPhone = '';
    userPin = '';
    isLoggedIn = false;
  }

  static final ValueNotifier<List<MasterData>> mastersNotifier = ValueNotifier(
    List.from(mastersDatabase),
  );
  static final ValueNotifier<List<Map<String, dynamic>>> productsNotifier =
      ValueNotifier([]);
  static final ValueNotifier<List<MasterApplication>> applicationsNotifier =
      ValueNotifier([]);
  static final ValueNotifier<List<PromoCode>> promocodesNotifier =
      ValueNotifier([]);

  /// РРЅРёС†РёР°Р»РёР·Р°С†РёСЏ РґР°РЅРЅС‹С… РёР· localStorage
  static void initPersistedData() {
    // РњР°СЃС‚РµСЂР°
    final savedMasters = StorageHelper.getString('persisted_masters');
    if (savedMasters != null) {
      final List decoded = json.decode(savedMasters);
      // Р—РґРµСЃСЊ РјРѕР¶РЅРѕ вРѕСЃСЃС‚Р°РЅРѕвРёС‚СЊ СЃРїРёСЃРѕРє, РµСЃР»Рё РЅСѓР¶РЅРѕ РїРѕР»РЅРѕРµ СЃРѕС…СЂР°РЅРµРЅРёРµ
    }

    // Р—Р°СЏвРєРё
    final savedApps = StorageHelper.getString('active_applications');
    if (savedApps != null) {
      final List decoded = json.decode(savedApps);
      applicationsNotifier.value = decoded
          .map((e) => MasterApplication.fromJson(e))
          .toList();
    } else {
      // Р”РµС„РѕР»С‚РЅС‹Рµ Р·Р°СЏвРєРё, РµСЃР»Рё РЅРµС‚ СЃРѕС…СЂР°РЅРµРЅРЅС‹С…
      applicationsNotifier.value = [
        MasterApplication(
          id: 'app_1',
          name: 'Виктор Смирнов',
          specialty: 'Электрик',
          experience: '8 лет',
          phone: '+7 999 555 11 22',
          date: 'Сегодня',
        ),
        MasterApplication(
          id: 'app_2',
          name: 'Андрей Морозов',
          specialty: 'Сантехник',
          experience: '5 лет',
          phone: '+7 999 555 33 44',
          date: 'Вчера',
        ),
        MasterApplication(
          id: 'app_3',
          name: 'Игорь Волков',
          specialty: 'Плотник',
          experience: '12 лет',
          phone: '+7 999 555 55 66',
          date: '2 дня назад',
        ),
      ];
      saveApplications();
    }

    // РџСЂРѕРјРѕРєРѕРґС‹
    final savedPromos = StorageHelper.getString('active_promocodes');
    if (savedPromos != null) {
      final List decoded = json.decode(savedPromos);
      promocodesNotifier.value = decoded
          .map((e) => PromoCode.fromJson(e))
          .toList();
    } else {
      promocodesNotifier.value = [
        PromoCode(
          id: 'pr_1',
          code: 'WELCOME10',
          discount: 10,
          used: 142,
          total: 500,
          expiryDate: '06.06.2026',
        ),
        PromoCode(
          id: 'pr_2',
          code: 'SUMMER25',
          discount: 25,
          used: 84,
          total: 200,
          expiryDate: '21.05.2026',
        ),
        PromoCode(
          id: 'pr_3',
          code: 'VIP50',
          discount: 50,
          used: 12,
          total: 50,
          expiryDate: '06.05.2026',
          isActive: false,
        ),
      ];
      savePromocodes();
    }
  }

  static void saveApplications() {
    StorageHelper.setString(
      'active_applications',
      json.encode(applicationsNotifier.value.map((e) => e.toJson()).toList()),
    );
  }

  static void savePromocodes() {
    StorageHelper.setString(
      'active_promocodes',
      json.encode(promocodesNotifier.value.map((e) => e.toJson()).toList()),
    );
  }
}

class UserProfile {
  final String name;
  final String initials;
  final int orderCount;
  final int favoriteCount;

  UserProfile({
    required this.name,
    required this.initials,
    required this.orderCount,
    required this.favoriteCount,
  });
}

class Order {
  final String id;
  final String serviceName;
  final String date;
  final int price;
  final String status;

  Order({
    required this.id,
    required this.serviceName,
    required this.date,
    required this.price,
    required this.status,
  });
}

class MasterApplication {
  final String id;
  final String name;
  final String specialty;
  final String experience;
  final String phone;
  final String date;

  MasterApplication({
    required this.id,
    required this.name,
    required this.specialty,
    required this.experience,
    required this.phone,
    required this.date,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'specialty': specialty,
    'experience': experience,
    'phone': phone,
    'date': date,
  };

  factory MasterApplication.fromJson(Map<String, dynamic> json) =>
      MasterApplication(
        id: json['id'],
        name: json['name'],
        specialty: json['specialty'],
        experience: json['experience'],
        phone: json['phone'],
        date: json['date'],
      );
}

class PromoCode {
  final String id;
  final String code;
  final int discount;
  final int used;
  final int total;
  final String expiryDate;
  bool isActive;

  PromoCode({
    required this.id,
    required this.code,
    required this.discount,
    required this.used,
    required this.total,
    required this.expiryDate,
    this.isActive = true,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'code': code,
    'discount': discount,
    'used': used,
    'total': total,
    'expiryDate': expiryDate,
    'isActive': isActive,
  };

  factory PromoCode.fromJson(Map<String, dynamic> json) => PromoCode(
    id: json['id'],
    code: json['code'],
    discount: json['discount'],
    used: json['used'],
    total: json['total'],
    expiryDate: json['expiryDate'],
    isActive: json['isActive'] ?? true,
  );
}

class PaymentRecord {
  final String id;
  final String title;
  final int amount;
  final String date;
  final IconData icon;

  PaymentRecord({
    required this.id,
    required this.title,
    required this.amount,
    required this.date,
    required this.icon,
  });
}

class Product {
  final String id;
  final String name;
  final int price;
  final String imageUrl;

  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.imageUrl,
  });
}

class CartItem {
  final Product product;
  int quantity;

  CartItem({required this.product, this.quantity = 1});
}

// --- Services Data Models ---
class ServiceCategory {
  final String categoryKey;
  final String iconName;
  final IconData icon;
  final Color bgColor;
  final Color iconColor;
  final List<PriceServiceItem> services;

  ServiceCategory({
    required this.categoryKey,
    required this.iconName,
    required this.icon,
    required this.bgColor,
    required this.iconColor,
    required this.services,
  });
}

class PriceServiceItem {
  final String serviceKey;
  final String unit;
  final int priceMin;
  final int priceAvg;
  final int priceMax;

  PriceServiceItem({
    required this.serviceKey,
    required this.unit,
    required this.priceMin,
    required this.priceAvg,
    required this.priceMax,
  });
}

class AppData {
  static List<ServiceCategory> categories = [
    ServiceCategory(
      categoryKey: 'catElectricity',
      iconName: 'Zap',
      icon: Icons.bolt_rounded,
      bgColor: const Color(0xFFFFF4E5),
      iconColor: const Color(0xFFFF9800),
      services: [
        PriceServiceItem(
          serviceKey: 'svc000',
          unit: 'шт',
          priceMin: 30,
          priceAvg: 55,
          priceMax: 80,
        ),
        PriceServiceItem(
          serviceKey: 'svc001',
          unit: 'шт',
          priceMin: 25,
          priceAvg: 43,
          priceMax: 60,
        ),
        PriceServiceItem(
          serviceKey: 'svc002',
          unit: 'шт',
          priceMin: 50,
          priceAvg: 125,
          priceMax: 200,
        ),
        PriceServiceItem(
          serviceKey: 'svc003',
          unit: 'м',
          priceMin: 20,
          priceAvg: 40,
          priceMax: 60,
        ),
        PriceServiceItem(
          serviceKey: 'svc004',
          unit: 'шт',
          priceMin: 200,
          priceAvg: 500,
          priceMax: 800,
        ),
        PriceServiceItem(
          serviceKey: 'svc005',
          unit: 'шт',
          priceMin: 40,
          priceAvg: 80,
          priceMax: 120,
        ),
        PriceServiceItem(
          serviceKey: 'svc006',
          unit: 'шт',
          priceMin: 50,
          priceAvg: 100,
          priceMax: 150,
        ),
        PriceServiceItem(
          serviceKey: 'svc007',
          unit: 'шт',
          priceMin: 100,
          priceAvg: 200,
          priceMax: 300,
        ),
      ],
    ),
    ServiceCategory(
      categoryKey: 'catPlumbing',
      iconName: 'Droplets',
      icon: Icons.water_drop_rounded,
      bgColor: const Color(0xFFE5F1FF),
      iconColor: const Color(0xFF2196F3),
      services: [
        PriceServiceItem(
          serviceKey: 'svc008',
          unit: 'шт',
          priceMin: 80,
          priceAvg: 140,
          priceMax: 200,
        ),
        PriceServiceItem(
          serviceKey: 'svc009',
          unit: 'шт',
          priceMin: 150,
          priceAvg: 275,
          priceMax: 400,
        ),
        PriceServiceItem(
          serviceKey: 'svc010',
          unit: 'шт',
          priceMin: 100,
          priceAvg: 200,
          priceMax: 300,
        ),
        PriceServiceItem(
          serviceKey: 'svc011',
          unit: 'шт',
          priceMin: 100,
          priceAvg: 175,
          priceMax: 250,
        ),
        PriceServiceItem(
          serviceKey: 'svc012',
          unit: 'м',
          priceMin: 50,
          priceAvg: 100,
          priceMax: 150,
        ),
        PriceServiceItem(
          serviceKey: 'svc013',
          unit: 'шт',
          priceMin: 200,
          priceAvg: 350,
          priceMax: 500,
        ),
        PriceServiceItem(
          serviceKey: 'svc014',
          unit: 'шт',
          priceMin: 100,
          priceAvg: 225,
          priceMax: 350,
        ),
        PriceServiceItem(
          serviceKey: 'svc015',
          unit: 'шт',
          priceMin: 80,
          priceAvg: 140,
          priceMax: 200,
        ),
      ],
    ),
    ServiceCategory(
      categoryKey: 'catFinishing',
      iconName: 'Paintbrush',
      icon: Icons.brush_rounded,
      bgColor: const Color(0xFFE8F5E9),
      iconColor: const Color(0xFF4CAF50),
      services: [
        PriceServiceItem(
          serviceKey: 'svc016',
          unit: 'м2',
          priceMin: 20,
          priceAvg: 40,
          priceMax: 60,
        ),
        PriceServiceItem(
          serviceKey: 'svc017',
          unit: 'м2',
          priceMin: 25,
          priceAvg: 48,
          priceMax: 70,
        ),
        PriceServiceItem(
          serviceKey: 'svc018',
          unit: 'м2',
          priceMin: 20,
          priceAvg: 40,
          priceMax: 60,
        ),
        PriceServiceItem(
          serviceKey: 'svc019',
          unit: 'м2',
          priceMin: 50,
          priceAvg: 90,
          priceMax: 130,
        ),
        PriceServiceItem(
          serviceKey: 'svc020',
          unit: 'м2',
          priceMin: 40,
          priceAvg: 75,
          priceMax: 110,
        ),
        PriceServiceItem(
          serviceKey: 'svc021',
          unit: 'м',
          priceMin: 30,
          priceAvg: 55,
          priceMax: 80,
        ),
      ],
    ),
    ServiceCategory(
      categoryKey: 'catFurniture',
      iconName: 'Sofa',
      icon: Icons.chair_rounded,
      bgColor: const Color(0xFFFFF3E0),
      iconColor: const Color(0xFFFF9800),
      services: [
        PriceServiceItem(
          serviceKey: 'svc022',
          unit: 'шт',
          priceMin: 120,
          priceAvg: 210,
          priceMax: 300,
        ),
        PriceServiceItem(
          serviceKey: 'svc023',
          unit: 'шт',
          priceMin: 300,
          priceAvg: 650,
          priceMax: 1000,
        ),
        PriceServiceItem(
          serviceKey: 'svc024',
          unit: 'шт',
          priceMin: 150,
          priceAvg: 275,
          priceMax: 400,
        ),
        PriceServiceItem(
          serviceKey: 'svc025',
          unit: 'шт',
          priceMin: 80,
          priceAvg: 140,
          priceMax: 200,
        ),
        PriceServiceItem(
          serviceKey: 'svc026',
          unit: 'шт',
          priceMin: 50,
          priceAvg: 90,
          priceMax: 130,
        ),
        PriceServiceItem(
          serviceKey: 'svc027',
          unit: 'шт',
          priceMin: 30,
          priceAvg: 65,
          priceMax: 100,
        ),
      ],
    ),
    ServiceCategory(
      categoryKey: 'catSmartHome',
      iconName: 'Cpu',
      icon: Icons.memory_rounded,
      bgColor: const Color(0xFFF3E5F5),
      iconColor: const Color(0xFF9C27B0),
      services: [
        PriceServiceItem(
          serviceKey: 'svc028',
          unit: 'шт',
          priceMin: 200,
          priceAvg: 400,
          priceMax: 600,
        ),
        PriceServiceItem(
          serviceKey: 'svc029',
          unit: 'шт',
          priceMin: 150,
          priceAvg: 325,
          priceMax: 500,
        ),
        PriceServiceItem(
          serviceKey: 'svc030',
          unit: 'шт',
          priceMin: 50,
          priceAvg: 90,
          priceMax: 130,
        ),
        PriceServiceItem(
          serviceKey: 'svc031',
          unit: 'шт',
          priceMin: 80,
          priceAvg: 165,
          priceMax: 250,
        ),
        PriceServiceItem(
          serviceKey: 'svc032',
          unit: 'шт',
          priceMin: 200,
          priceAvg: 500,
          priceMax: 800,
        ),
      ],
    ),
    ServiceCategory(
      categoryKey: 'catCctv',
      iconName: 'Camera',
      icon: Icons.videocam_rounded,
      bgColor: const Color(0xFFE8EAF6),
      iconColor: const Color(0xFF3F51B5),
      services: [
        PriceServiceItem(
          serviceKey: 'svc033',
          unit: 'шт',
          priceMin: 120,
          priceAvg: 210,
          priceMax: 300,
        ),
        PriceServiceItem(
          serviceKey: 'svc034',
          unit: 'шт',
          priceMin: 200,
          priceAvg: 350,
          priceMax: 500,
        ),
        PriceServiceItem(
          serviceKey: 'svc035',
          unit: 'м',
          priceMin: 10,
          priceAvg: 20,
          priceMax: 30,
        ),
        PriceServiceItem(
          serviceKey: 'svc036',
          unit: 'шт',
          priceMin: 80,
          priceAvg: 140,
          priceMax: 200,
        ),
        PriceServiceItem(
          serviceKey: 'svc037',
          unit: 'шт',
          priceMin: 100,
          priceAvg: 200,
          priceMax: 300,
        ),
      ],
    ),
    ServiceCategory(
      categoryKey: 'catCleaning',
      iconName: 'Sparkles',
      icon: Icons.cleaning_services_rounded,
      bgColor: const Color(0xFFE0F2F1),
      iconColor: const Color(0xFF009688),
      services: [
        PriceServiceItem(
          serviceKey: 'svc038',
          unit: 'м2',
          priceMin: 15,
          priceAvg: 23,
          priceMax: 30,
        ),
        PriceServiceItem(
          serviceKey: 'svc039',
          unit: 'м2',
          priceMin: 20,
          priceAvg: 30,
          priceMax: 40,
        ),
        PriceServiceItem(
          serviceKey: 'svc040',
          unit: 'шт',
          priceMin: 30,
          priceAvg: 55,
          priceMax: 80,
        ),
        PriceServiceItem(
          serviceKey: 'svc041',
          unit: 'шт',
          priceMin: 80,
          priceAvg: 140,
          priceMax: 200,
        ),
        PriceServiceItem(
          serviceKey: 'svc042',
          unit: 'м2',
          priceMin: 10,
          priceAvg: 18,
          priceMax: 25,
        ),
        PriceServiceItem(
          serviceKey: 'svc043',
          unit: 'шт',
          priceMin: 80,
          priceAvg: 140,
          priceMax: 200,
        ),
      ],
    ),
    ServiceCategory(
      categoryKey: 'catAc',
      iconName: 'Wind',
      icon: Icons.ac_unit_rounded,
      bgColor: const Color(0xFFE1F5FE),
      iconColor: const Color(0xFF03A9F4),
      services: [
        PriceServiceItem(
          serviceKey: 'svc044',
          unit: 'шт',
          priceMin: 300,
          priceAvg: 550,
          priceMax: 800,
        ),
        PriceServiceItem(
          serviceKey: 'svc045',
          unit: 'шт',
          priceMin: 100,
          priceAvg: 175,
          priceMax: 250,
        ),
        PriceServiceItem(
          serviceKey: 'svc046',
          unit: 'шт',
          priceMin: 150,
          priceAvg: 250,
          priceMax: 350,
        ),
        PriceServiceItem(
          serviceKey: 'svc047',
          unit: 'шт',
          priceMin: 150,
          priceAvg: 350,
          priceMax: 550,
        ),
        PriceServiceItem(
          serviceKey: 'svc048',
          unit: 'шт',
          priceMin: 120,
          priceAvg: 210,
          priceMax: 300,
        ),
      ],
    ),
    ServiceCategory(
      categoryKey: 'catHeating',
      iconName: 'Flame',
      icon: Icons.local_fire_department_rounded,
      bgColor: const Color(0xFFFBE9E7),
      iconColor: const Color(0xFFFF5722),
      services: [
        PriceServiceItem(
          serviceKey: 'svc049',
          unit: 'шт',
          priceMin: 150,
          priceAvg: 275,
          priceMax: 400,
        ),
        PriceServiceItem(
          serviceKey: 'svc050',
          unit: 'шт',
          priceMin: 200,
          priceAvg: 350,
          priceMax: 500,
        ),
        PriceServiceItem(
          serviceKey: 'svc051',
          unit: 'шт',
          priceMin: 300,
          priceAvg: 550,
          priceMax: 800,
        ),
        PriceServiceItem(
          serviceKey: 'svc052',
          unit: 'шт',
          priceMin: 500,
          priceAvg: 1250,
          priceMax: 2000,
        ),
        PriceServiceItem(
          serviceKey: 'svc053',
          unit: 'шт',
          priceMin: 200,
          priceAvg: 500,
          priceMax: 800,
        ),
        PriceServiceItem(
          serviceKey: 'svc054',
          unit: 'м2',
          priceMin: 300,
          priceAvg: 650,
          priceMax: 1000,
        ),
      ],
    ),
    ServiceCategory(
      categoryKey: 'catPainting',
      iconName: 'PaintBucket',
      icon: Icons.format_paint_rounded,
      bgColor: const Color(0xFFFCE4EC),
      iconColor: const Color(0xFFE91E63),
      services: [
        PriceServiceItem(
          serviceKey: 'svc055',
          unit: 'м2',
          priceMin: 25,
          priceAvg: 43,
          priceMax: 60,
        ),
        PriceServiceItem(
          serviceKey: 'svc056',
          unit: 'м2',
          priceMin: 30,
          priceAvg: 50,
          priceMax: 70,
        ),
        PriceServiceItem(
          serviceKey: 'svc057',
          unit: 'м2',
          priceMin: 35,
          priceAvg: 58,
          priceMax: 80,
        ),
        PriceServiceItem(
          serviceKey: 'svc058',
          unit: 'м',
          priceMin: 20,
          priceAvg: 35,
          priceMax: 50,
        ),
        PriceServiceItem(
          serviceKey: 'svc059',
          unit: 'м2',
          priceMin: 50,
          priceAvg: 100,
          priceMax: 150,
        ),
      ],
    ),
    ServiceCategory(
      categoryKey: 'catFlooring',
      iconName: 'Layers',
      icon: Icons.layers_rounded,
      bgColor: const Color(0xFFEFEBE9),
      iconColor: const Color(0xFF795548),
      services: [
        PriceServiceItem(
          serviceKey: 'svc060',
          unit: 'м2',
          priceMin: 45,
          priceAvg: 73,
          priceMax: 100,
        ),
        PriceServiceItem(
          serviceKey: 'svc061',
          unit: 'м2',
          priceMin: 25,
          priceAvg: 43,
          priceMax: 60,
        ),
        PriceServiceItem(
          serviceKey: 'svc062',
          unit: 'м2',
          priceMin: 30,
          priceAvg: 55,
          priceMax: 80,
        ),
        PriceServiceItem(
          serviceKey: 'svc063',
          unit: 'м2',
          priceMin: 60,
          priceAvg: 105,
          priceMax: 150,
        ),
        PriceServiceItem(
          serviceKey: 'svc064',
          unit: 'м2',
          priceMin: 30,
          priceAvg: 60,
          priceMax: 90,
        ),
        PriceServiceItem(
          serviceKey: 'svc065',
          unit: 'м2',
          priceMin: 40,
          priceAvg: 70,
          priceMax: 100,
        ),
      ],
    ),
    ServiceCategory(
      categoryKey: 'catOther',
      iconName: 'MoreHorizontal',
      icon: Icons.more_horiz_rounded,
      bgColor: const Color(0xFFECEFF1),
      iconColor: const Color(0xFF607D8B),
      services: [
        PriceServiceItem(
          serviceKey: 'svc066',
          unit: 'шт',
          priceMin: 50,
          priceAvg: 125,
          priceMax: 200,
        ),
        PriceServiceItem(
          serviceKey: 'svc067',
          unit: 'шт',
          priceMin: 40,
          priceAvg: 80,
          priceMax: 120,
        ),
        PriceServiceItem(
          serviceKey: 'svc068',
          unit: 'шт',
          priceMin: 30,
          priceAvg: 65,
          priceMax: 100,
        ),
        PriceServiceItem(
          serviceKey: 'svc069',
          unit: 'шт',
          priceMin: 50,
          priceAvg: 100,
          priceMax: 150,
        ),
        PriceServiceItem(
          serviceKey: 'svc070',
          unit: 'шт',
          priceMin: 40,
          priceAvg: 95,
          priceMax: 150,
        ),
      ],
    ),
  ];
}

class CartManager extends ChangeNotifier {
  static final CartManager _instance = CartManager._internal();
  factory CartManager() => _instance;
  CartManager._internal();

  final List<CartItem> _items = [];

  List<CartItem> get items => _items;

  int get totalAmount {
    int total = 0;
    for (var item in _items) {
      total += item.product.price * item.quantity;
    }
    return total;
  }

  int get itemCount => _items.length;

  void addItem(Product product) {
    for (var item in _items) {
      if (item.product.id == product.id) {
        item.quantity++;
        notifyListeners();
        return;
      }
    }
    _items.add(CartItem(product: product));
    notifyListeners();
  }

  void removeItem(String productId) {
    _items.removeWhere((item) => item.product.id == productId);
    notifyListeners();
  }

  void clearAll() {
    _items.clear();
    notifyListeners();
  }

  void updateQuantity(String productId, int delta) {
    for (var item in _items) {
      if (item.product.id == productId) {
        item.quantity += delta;
        if (item.quantity <= 0) {
          _items.remove(item);
        }
        break;
      }
    }
    notifyListeners();
  }
}

final cartManager = CartManager();

final UserProfile currentUser = UserProfile(
  name: 'Пользователь',
  initials: 'ИП',
  orderCount: 0,
  favoriteCount: 0,
);

// --- Onboarding Screen ---
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    Timer(const Duration(seconds: 3), () {
      if (mounted) {
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                LoginScreen(),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
                  return FadeTransition(opacity: animation, child: child);
                },
            transitionDuration: const Duration(milliseconds: 400),
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    print('MASTER_CHAS: Building OnboardingScreen');
    return Scaffold(
      backgroundColor: context.bgColor,
      body: SafeArea(
        child: Stack(
          children: [
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  MouseRegion(
                    onEnter: (_) => setState(() => _isHovered = true),
                    onExit: (_) => setState(() => _isHovered = false),
                    child:
                        AnimatedScale(
                              scale: _isHovered ? 1.1 : 1.0,
                              duration: const Duration(milliseconds: 200),
                              curve: Curves.easeOutCubic,
                              child: Container(
                                width: 140,
                                height: 140,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(45),
                                  gradient: const LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      Color(0xFF66BB6A),
                                      Color(0xFF43A047),
                                    ],
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(
                                        0xFF4CAF50,
                                      ).withOpacity(0.3),
                                      blurRadius: 30,
                                      offset: const Offset(0, 15),
                                    ),
                                  ],
                                ),
                                child: Center(
                                  child: Icon(
                                    Icons.build_outlined,
                                    size: 70,
                                    color: context.cardColor,
                                  ),
                                ),
                              ),
                            )
                            .animate()
                            .fadeIn(duration: 600.ms)
                            .scale(
                              delay: 100.ms,
                              duration: 400.ms,
                              curve: Curves.easeOutBack,
                            ),
                  ),
                  const SizedBox(height: 48),
                  Text(
                        context.l10n.obTitle,
                        style: GoogleFonts.inter(
                          fontSize: 40,
                          fontWeight: FontWeight.w800,
                          color: context.textColor,
                          letterSpacing: -1,
                        ),
                      )
                      .animate()
                      .fadeIn(delay: 200.ms, duration: 400.ms)
                      .slideY(begin: 0.2, end: 0),
                  const SizedBox(height: 12),
                  Text(
                    context.l10n.obSubtitle,
                    style: GoogleFonts.inter(
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                      color: context.textSecondary,
                    ),
                  ).animate().fadeIn(delay: 400.ms, duration: 400.ms),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- Login Screen ---
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _phoneController = TextEditingController();
  bool _isButtonHovered = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  void _handleContinue() async {
    if (_phoneController.text.length != 9) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.loginErrLen),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    String phone = _phoneController.text;
    GlobalState.userPhone = phone;

    // РџСЂРѕвРµСЂСЏРµРј, РµСЃС‚СЊ Р»Рё С‚Р°РєРѕР№ РјР°СЃС‚РµСЂ РёР»Рё Р·Р°СЂРµРіРёСЃС‚СЂРёСЂРѕвР°РЅРЅС‹Р№ РїРѕР»СЊР·РѕвР°С‚РµР»СЊ
    bool exists =
        UserStorage.isRegistered(phone) ||
        UserStorage.findMasterByPhone(phone) != null;

    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 500));
    if (mounted) {
      Navigator.of(context).push(
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) =>
              PinCodeScreen(isLogin: exists),
          transitionsBuilder: (context, animation, secondaryAnimation, child) =>
              SlideTransition(
                position: animation.drive(
                  Tween(
                    begin: const Offset(1, 0),
                    end: Offset.zero,
                  ).chain(CurveTween(curve: Curves.easeOutCubic)),
                ),
                child: child,
              ),
          transitionDuration: const Duration(milliseconds: 400),
        ),
      );
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bgColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Color(0xFF4CAF50),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.build_outlined,
                      size: 20,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(width: 12),
                  Text(
                    context.l10n.loginBrand,
                    style: GoogleFonts.inter(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: context.textColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 60),
              Text(
                context.l10n.loginWelcome,
                style: GoogleFonts.inter(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  color: context.textColor,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                context.l10n.loginHint,
                style: GoogleFonts.inter(
                  fontSize: 16,
                  color: context.textSecondary,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 48),
              Text(
                context.l10n.loginPhoneLabel,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: context.textSecondary,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                height: 84,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x08000000),
                      blurRadius: 18,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                padding: const EdgeInsets.symmetric(horizontal: 22),
                child: Row(
                  children: [
                    Container(
                      width: 58,
                      height: 40,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x12000000),
                            blurRadius: 8,
                            offset: Offset(0, 2),
                          ),
                        ],
                        gradient: const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Color(0xFFDC2626),
                            Color(0xFFDC2626),
                            Colors.white,
                            Colors.white,
                            Color(0xFF16A34A),
                            Color(0xFF16A34A),
                          ],
                          stops: [0, 0.32, 0.32, 0.68, 0.68, 1],
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Text(
                      '+992',
                      style: GoogleFonts.inter(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF1F2937),
                      ),
                    ),
                    const SizedBox(width: 22),
                    Container(
                      width: 1.5,
                      height: 48,
                      color: const Color(0xFFD9DEE6),
                    ),
                    const SizedBox(width: 22),
                    Expanded(
                      child: TextField(
                        controller: _phoneController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(9),
                        ],
                        style: GoogleFonts.inter(
                          fontSize: 28,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF1F2937),
                          letterSpacing: 1.5,
                        ),
                        decoration: InputDecoration(
                          hintText: '00 000 0000',
                          hintStyle: GoogleFonts.inter(
                            fontSize: 28,
                            fontWeight: FontWeight.w400,
                            color: const Color(0xFFD3D8E0),
                            letterSpacing: 1.5,
                          ),
                          filled: false,
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              MouseRegion(
                onEnter: (_) => setState(() => _isButtonHovered = true),
                onExit: (_) => setState(() => _isButtonHovered = false),
                child: AnimatedScale(
                  scale: _isButtonHovered ? 1.02 : 1.0,
                  duration: Duration(milliseconds: 200),
                  child: Container(
                    width: double.infinity,
                    height: 64,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      gradient: LinearGradient(
                        colors: [Color(0xFF66BB6A), Color(0xFF43A047)],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Color(0xFF4CAF50).withOpacity(0.3),
                          blurRadius: 20,
                          offset: Offset(0, 10),
                        ),
                      ],
                    ),
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _handleContinue,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      child: _isLoading
                          ? CircularProgressIndicator(color: Colors.white)
                          : Text(
                              context.l10n.continueBtn,
                              style: GoogleFonts.inter(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- Pin Code Screen ---
class PinCodeScreen extends StatefulWidget {
  final bool isLogin;
  const PinCodeScreen({super.key, this.isLogin = false});

  @override
  State<PinCodeScreen> createState() => _PinCodeScreenState();
}

class _PinCodeScreenState extends State<PinCodeScreen> {
  bool _isConfirming = false;
  String _firstPin = "";
  final List<TextEditingController> _controllers = List.generate(
    4,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _focusNodes = List.generate(4, (_) => FocusNode());
  int _focusedIndex = 0;
  bool _isButtonHovered = false;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  void _handlePinComplete() async {
    String pin = _controllers.map((c) => c.text).join();
    if (pin.length == 4) {
      if (widget.isLogin) {
        // Р›РѕРіРёРєР° вС…РѕРґР°
        bool success = false;
        String phone = GlobalState.userPhone;

        // РџСЂРѕвРµСЂСЏРµРј РєР°Рє РїРѕР»СЊР·РѕвР°С‚РµР»СЏ, С‚Р°Рє Рё РјР°СЃС‚РµСЂР°
        if (UserStorage.isRegistered(phone)) {
          success = UserStorage.checkPin(phone, pin);
        } else {
          final master = UserStorage.findMasterByPhone(phone);
          if (master != null && master.pin == pin) {
            success = true;
          }
        }

        if (success) {
          GlobalState.userPin = pin;
          print(
            'AI_SYNC_USER: phone=${GlobalState.userPhone}, pin=$pin, status=login',
          );
          GlobalState.saveSession();
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (context) => DashboardScreen()),
            (route) => false,
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(context.l10n.wrongPin),
              backgroundColor: Colors.red,
            ),
          );
          for (var c in _controllers) {
            c.clear();
          }
          _focusNodes[0].requestFocus();
          setState(() => _focusedIndex = 0);
        }
      } else {
        // Р›РѕРіРёРєР° СЂРµРіРёСЃС‚СЂР°С†РёРё (СЃРѕР·РґР°РЅРёРµ РїРёРЅ-РєРѕРґР°)
        if (!_isConfirming) {
          setState(() {
            _firstPin = pin;
            _isConfirming = true;
            for (var c in _controllers) {
              c.clear();
            }
            _focusedIndex = 0;
            _focusNodes[0].requestFocus();
          });
        } else {
          if (pin == _firstPin) {
            final ok = await UserStorage.register(GlobalState.userPhone, pin);
            if (!mounted) return;
            if (!ok) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(context.l10n.alreadyRegistered),
                  backgroundColor: Colors.red,
                ),
              );
              return;
            }
            GlobalState.userPin = pin;
            print(
              'AI_SYNC_USER: phone=${GlobalState.userPhone}, pin=$pin, status=register',
            );
            GlobalState.saveSession();
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (context) => DashboardScreen()),
              (route) => false,
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(context.l10n.pinMismatch),
                backgroundColor: Colors.red,
              ),
            );
            setState(() {
              for (var c in _controllers) {
                c.clear();
              }
              _focusedIndex = 0;
              _focusNodes[0].requestFocus();
            });
          }
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.cardColor,
      appBar: AppBar(
        backgroundColor: context.cardColor,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new,
            color: context.textColor,
            size: 20,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          widget.isLogin
              ? context.l10n.pinLoginTitle
              : context.l10n.pinCreateTitle,
          style: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: context.textColor,
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(height: 60),
              Text(
                widget.isLogin
                    ? context.l10n.pinEnter
                    : (_isConfirming
                          ? context.l10n.pinConfirm
                          : context.l10n.pinCreateHint),
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: context.textColor,
                ),
              ).animate(key: ValueKey(_isConfirming)).fadeIn(duration: 200.ms),
              SizedBox(height: 16),
              Text(
                widget.isLogin
                    ? context.l10n.pinLoginSub
                    : (_isConfirming
                          ? context.l10n.pinConfirmSub
                          : context.l10n.pinCreateSub),
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 16,
                  color: context.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ).animate().fadeIn(delay: 100.ms),
              SizedBox(height: 60),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  4,
                  (index) => Padding(
                    padding: EdgeInsets.symmetric(horizontal: 10),
                    child: _buildCodeField(index),
                  ),
                ),
              ),
              Spacer(),
              MouseRegion(
                onEnter: (_) => setState(() => _isButtonHovered = true),
                onExit: (_) => setState(() => _isButtonHovered = false),
                child: AnimatedScale(
                  scale: _isButtonHovered ? 1.02 : 1.0,
                  duration: Duration(milliseconds: 200),
                  child: Container(
                    width: double.infinity,
                    height: 64,
                    margin: EdgeInsets.only(bottom: 40),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      gradient: LinearGradient(
                        colors: [Color(0xFF66BB6A), Color(0xFF43A047)],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Color(0xFF4CAF50).withOpacity(0.3),
                          blurRadius: 20,
                          offset: Offset(0, 10),
                        ),
                      ],
                    ),
                    child: ElevatedButton(
                      onPressed: _handlePinComplete,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      child: Text(
                        widget.isLogin
                            ? context.l10n.loginBtn
                            : (_isConfirming
                                  ? context.l10n.confirmBtn
                                  : context.l10n.continueBtn),
                        style: GoogleFonts.inter(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCodeField(int index) {
    return Container(
      width: 72,
      height: 72,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFE3E7E0),
          width: 1.5,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: ColoredBox(
        color: Colors.white,
        child: TextField(
          controller: _controllers[index],
          focusNode: _focusNodes[index],
          textAlign: TextAlign.center,
          textAlignVertical: TextAlignVertical.center,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          obscureText: true,
          obscuringCharacter: '•',
          maxLength: 1,
          cursorColor: const Color(0xFF2E7D32),
          style: GoogleFonts.inter(
            fontSize: 28,
            height: 1,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF2F3430),
          ),
          decoration: const InputDecoration(
            border: InputBorder.none,
            counterText: "",
            filled: false,
            isCollapsed: true,
            contentPadding: EdgeInsets.only(bottom: 2),
          ),
          onTap: () => setState(() => _focusedIndex = index),
          onChanged: (value) {
            if (value.isNotEmpty && index < 3) {
              _focusNodes[index + 1].requestFocus();
              setState(() => _focusedIndex = index + 1);
            } else if (value.isEmpty && index > 0) {
              _focusNodes[index - 1].requestFocus();
              setState(() => _focusedIndex = index - 1);
            }
          },
        ),
      ),
    );
  }
}

// --- Dashboard Screen ---
final GlobalKey<_DashboardScreenState> dashboardKey =
    GlobalKey<_DashboardScreenState>();

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  void setIndex(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  List<Widget> get _pages => [
    HomeScreen(),
    ServicesScreen(),
    ChatsScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: dashboardKey,
      backgroundColor: context.bgColor,
      body: _pages[_selectedIndex],
      bottomNavigationBar: _buildBottomNav(),
      floatingActionButton: _buildFAB(context),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }

  Widget _buildBottomNav() {
    return BottomAppBar(
      height: 80,
      color: context.cardColor,
      padding: EdgeInsets.zero,
      notchMargin: 12,
      shape: const CircularNotchedRectangle(),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(Icons.home_outlined, context.l10n.navHome, 0),
          _buildNavItem(Icons.grid_view_rounded, context.l10n.navServices, 1),
          const SizedBox(width: 60),
          _buildNavItem(
            Icons.chat_bubble_outline_rounded,
            context.l10n.navChats,
            2,
          ),
          _buildNavItem(
            Icons.person_outline_rounded,
            context.l10n.navProfile,
            3,
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, int index) {
    bool isSelected = _selectedIndex == index;

    // Calculate total unread count for the "Chats" icon
    int totalUnread = 0;
    if (index == 2) {
      final chats = ChatStorage.getChats();
      for (var chat in chats) {
        final bool isMasterView = chat.masterPhone == GlobalState.userPhone;
        totalUnread += isMasterView
            ? chat.unreadCountMaster
            : chat.unreadCountClient;
      }
    }

    return InkWell(
      onTap: () => setState(() => _selectedIndex = index),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(
                  icon,
                  color: isSelected
                      ? const Color(0xFF28a745)
                      : context.textSecondary,
                  size: 26,
                ),
                if (index == 2 && totalUnread > 0)
                  Positioned(
                    right: -4,
                    top: -4,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Color(0xFF28a745),
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 16,
                        minHeight: 16,
                      ),
                      child: Text(
                        '$totalUnread',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 12,
                color: isSelected
                    ? const Color(0xFF28a745)
                    : context.textSecondary,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFAB(BuildContext context) {
    return Container(
      width: 72,
      height: 72,
      margin: const EdgeInsets.only(top: 10),
      child: FloatingActionButton(
        onPressed: () => _showLocalizedActionSheet(context),
        backgroundColor: const Color(0xFF28a745),
        elevation: 4,
        shape: const CircleBorder(),
        child: const Icon(Icons.add, color: Colors.white, size: 36),
      ),
    );
  }

  void _showActionSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.only(
            top: 12,
            left: 24,
            right: 24,
            bottom: 40,
          ),
          decoration: BoxDecoration(
            color: context.cardColor,
            borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: context.dividerColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    tr(
                      context,
                      ru: 'Что вы хотите сделать?',
                      en: 'What would you like to do?',
                      tg: 'Шумо чӣ кор кардан мехоҳед?',
                    ),
                    style: GoogleFonts.inter(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: context.textColor,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: context.surfaceColor,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.close_rounded,
                        size: 18,
                        color: context.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              _buildActionItem(
                context,
                Icons.build_rounded,
                tr(
                  context,
                  ru: 'Вызвать мастера',
                  en: 'Find a master',
                  tg: 'Усто ёбед',
                ),
                tr(
                  context,
                  ru: 'Найти специалиста рядом',
                  en: 'Find a nearby specialist',
                  tg: 'Мутахассисро дар наздикӣ ёбед',
                ),
                const Color(0xFFE8F5E9),
                const Color(0xFF4CAF50),
                () {
                  Navigator.pop(context);
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const MastersNearbyScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 20),
              _buildActionItem(
                context,
                Icons.person_add_rounded,
                tr(
                  context,
                  ru: 'Стать мастером',
                  en: 'Become a master',
                  tg: 'Усто шавед',
                ),
                tr(
                  context,
                  ru: 'Подайте заявку и принимайте заказы',
                  en: 'Apply and start receiving orders',
                  tg: 'Дархост диҳед ва фармоиш қабул кунед',
                ),
                const Color(0xFFFFF4E5),
                const Color(0xFFFF9800),
                () {
                  Navigator.pop(context);
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const BecomeMasterScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 20),
              _buildActionItem(
                context,
                Icons.shopping_bag_rounded,
                tr(
                  context,
                  ru: 'Магазин инструментов',
                  en: 'Tool store',
                  tg: 'Мағозаи асбобҳо',
                ),
                tr(
                  context,
                  ru: 'Всё для ремонта в одном месте',
                  en: 'Everything for repairs in one place',
                  tg: 'Ҳама чиз барои таъмир дар як ҷо',
                ),
                const Color(0xFFE5F1FF),
                const Color(0xFF2196F3),
                () {
                  Navigator.pop(context);
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (context) => const ShopScreen()),
                  );
                },
              ),
              const SizedBox(height: 20),
              _buildActionItem(
                context,
                Icons.add_comment_rounded,
                tr(context, ru: 'Новый чат', en: 'New chat', tg: 'Чати нав'),
                tr(
                  context,
                  ru: 'Написать мастеру или поддержке',
                  en: 'Message a master or support',
                  tg: 'Ба усто ё дастгирӣ нависед',
                ),
                const Color(0xFFFFF0F5),
                const Color(0xFFE91E63),
                null,
              ),
            ],
          ),
        ).animate().slideY(
          begin: 1.0,
          end: 0,
          duration: 300.ms,
          curve: Curves.easeOutCubic,
        );
      },
    );
  }

  void _showLocalizedActionSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Container(
          padding: const EdgeInsets.only(
            top: 12,
            left: 24,
            right: 24,
            bottom: 40,
          ),
          decoration: BoxDecoration(
            color: sheetContext.cardColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: sheetContext.dividerColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    tr(
                      sheetContext,
                      ru: 'Что вы хотите сделать?',
                      en: 'What would you like to do?',
                      tg: 'Шумо чӣ кор кардан мехоҳед?',
                    ),
                    style: GoogleFonts.inter(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: sheetContext.textColor,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(sheetContext),
                    icon: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: sheetContext.surfaceColor,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.close_rounded,
                        size: 18,
                        color: sheetContext.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              _buildActionItem(
                sheetContext,
                Icons.build_rounded,
                tr(
                  sheetContext,
                  ru: 'Вызвать мастера',
                  en: 'Find a master',
                  tg: 'Усто ёбед',
                ),
                tr(
                  sheetContext,
                  ru: 'Найти специалиста рядом',
                  en: 'Find a specialist nearby',
                  tg: 'Мутахассисро дар наздикӣ ёбед',
                ),
                const Color(0xFFE8F5E9),
                const Color(0xFF4CAF50),
                () {
                  Navigator.pop(sheetContext);
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const MastersNearbyScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 20),
              _buildActionItem(
                sheetContext,
                Icons.person_add_rounded,
                tr(
                  sheetContext,
                  ru: 'Стать мастером',
                  en: 'Become a master',
                  tg: 'Усто шавед',
                ),
                tr(
                  sheetContext,
                  ru: 'Подайте заявку и принимайте заказы',
                  en: 'Apply and receive orders',
                  tg: 'Дархост диҳед ва фармоиш гиред',
                ),
                const Color(0xFFFFF4E5),
                const Color(0xFFFF9800),
                () {
                  Navigator.pop(sheetContext);
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const BecomeMasterScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 20),
              _buildActionItem(
                sheetContext,
                Icons.shopping_bag_rounded,
                tr(
                  sheetContext,
                  ru: 'Магазин инструментов',
                  en: 'Tool store',
                  tg: 'Дӯкони асбобҳо',
                ),
                tr(
                  sheetContext,
                  ru: 'Всё для ремонта в одном месте',
                  en: 'Everything for repair in one place',
                  tg: 'Ҳама чиз барои таъмир дар як ҷо',
                ),
                const Color(0xFFE5F1FF),
                const Color(0xFF2196F3),
                () {
                  Navigator.pop(sheetContext);
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (context) => const ShopScreen()),
                  );
                },
              ),
              const SizedBox(height: 20),
              _buildActionItem(
                sheetContext,
                Icons.add_comment_rounded,
                tr(
                  sheetContext,
                  ru: 'Новый чат',
                  en: 'New chat',
                  tg: 'Чати нав',
                ),
                tr(
                  sheetContext,
                  ru: 'Написать мастеру или поддержке',
                  en: 'Message a master or support',
                  tg: 'Ба усто ё дастгирӣ нависед',
                ),
                const Color(0xFFFFF0F5),
                const Color(0xFFE91E63),
                null,
              ),
            ],
          ),
        ).animate().slideY(
          begin: 1.0,
          end: 0,
          duration: 300.ms,
          curve: Curves.easeOutCubic,
        );
      },
    );
  }

  Widget _buildActionItem(
    BuildContext context,
    IconData icon,
    String title,
    String subtitle,
    Color bgColor,
    Color iconColor,
    VoidCallback? onTap,
  ) {
    return InkWell(
      onTap: onTap ?? () => Navigator.pop(context),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(icon, color: iconColor, size: 28),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: context.textColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: context.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.arrow_forward_ios_rounded,
            size: 14,
            color: context.textSecondary,
          ),
        ],
      ),
    );
  }
}

// --- Masters Nearby Screen ---
class _MasterData {
  final String id;
  final String name;
  final String specialty;
  final double rating;
  final String description;
  final String distance;
  final int priceFrom;

  final String? phone;

  const _MasterData({
    required this.id,
    required this.name,
    required this.specialty,
    required this.rating,
    required this.description,
    required this.distance,
    required this.priceFrom,
    this.phone,
  });

  String localizedName(BuildContext context) {
    return switch (Localizations.localeOf(context).languageCode) {
      'en' => switch (id) {
        'm1' => 'Firdavs Karimov',
        'm2' => 'Rustam Saidov',
        'm3' => 'Daler Nazarov',
        'm4' => 'Somon Yusupov',
        'm5' => 'Bakhrom Ashurov',
        'm6' => 'Farrukh Ismoilov',
        'm7' => 'Abdullo Mirzoev',
        'm8' => 'Shamsiddin Olimov',
        'm9' => 'Jamshed Rakhmatulloev',
        'm10' => 'Sirodjiddin Khakimov',
        'm11' => 'Kamol Nabiev',
        'm12' => 'Zafar Boboev',
        _ => name,
      },
      'tg' => switch (id) {
        'm1' => 'Фирдавс Каримов',
        'm2' => 'Рустам Саидов',
        'm3' => 'Далер Назаров',
        'm4' => 'Сомон Юсупов',
        'm5' => 'Бахром Ашуров',
        'm6' => 'Фаррух Исмоилов',
        'm7' => 'Абдулло Мирзоев',
        'm8' => 'Шамсиддин Олимов',
        'm9' => 'Ҷамшед Раҳматуллоев',
        'm10' => 'Сироҷиддин Ҳакимов',
        'm11' => 'Камол Набиев',
        'm12' => 'Зафар Бобоев',
        _ => name,
      },
      _ => switch (id) {
        'm1' => 'Фирдавс Каримов',
        'm2' => 'Рустам Саидов',
        'm3' => 'Далер Назаров',
        'm4' => 'Сомон Юсупов',
        'm5' => 'Бахром Ашуров',
        'm6' => 'Фаррух Исмоилов',
        'm7' => 'Абдулло Мирзоев',
        'm8' => 'Шамсиддин Олимов',
        'm9' => 'Жамшед Рахматуллоев',
        'm10' => 'Сироджиддин Хакимов',
        'm11' => 'Камол Набиев',
        'm12' => 'Зафар Бобоев',
        _ => name,
      },
    };
  }

  String localizedInitials(BuildContext context) {
    final parts = localizedName(context).trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}';
    return parts[0][0];
  }

  String localizedSpecialty(BuildContext context) {
    return localizedMasterSpecialty(context, specialty);
  }

  String localizedDescription(BuildContext context) {
    return switch (id) {
      'm1' => tr(
        context,
        ru: 'Опытный электрик с быстрым выездом по Душанбе, аккуратным монтажом и точной диагностикой.',
        en: 'Experienced electrician with fast on-site visits in Dushanbe, clean installation, and accurate diagnostics.',
        tg: 'Барқчии таҷрибадор бо омадани зуд, насби тоза ва ташхиси дақиқ.',
      ),
      'm2' => tr(
        context,
        ru: 'Сантехник для квартир и домов. Установка бойлера, устранение протечек и замена труб.',
        en: 'Plumber for apartments and houses. Boiler installation, leak repair, and pipe replacement.',
        tg: 'Сантехник барои хона ва манзил. Насби бойлер, бартараф кардани обрав ва ивази қубур.',
      ),
      'm3' => tr(
        context,
        ru: 'Специалист по отделке: шпаклевка, штукатурка, плитка, откосы и чистовая работа.',
        en: 'Finishing specialist for putty, plaster, tile work, reveals, and final detailing.',
        tg: 'Мутахассиси пардозкорӣ барои шпаклёвка, штукатурка, плитка ва корҳои анҷомдиҳӣ.',
      ),
      'm4' => tr(
        context,
        ru: 'Сборка мебели, установка дверей и замков с аккуратной и быстрой работой.',
        en: 'Furniture assembly plus door and lock installation with clean, fast work.',
        tg: 'Ҷамъкунии мебел ва насби дару қулф бо кори тоза ва зуд.',
      ),
      'm5' => tr(
        context,
        ru: 'Специалист по камерам и домофонам: установка и настройка удаленного доступа.',
        en: 'CCTV and intercom specialist for installation and remote access setup.',
        tg: 'Мутахассиси камера ва домофон барои насб ва танзими дастрасии фосилавӣ.',
      ),
      'm6' => tr(
        context,
        ru: 'Установка и обслуживание кондиционеров: чистка, заправка, ремонт и демонтаж.',
        en: 'Air conditioner installation and maintenance: cleaning, refill, repair, and removal.',
        tg: 'Насб ва нигоҳдории кондитсионер: тозакунӣ, пуркунӣ, таъмир ва демонтаж.',
      ),
      'm7' => tr(
        context,
        ru: 'Специалист по уборке: генеральная, окна, после ремонта и чистка мебели.',
        en: 'Cleaning specialist for deep cleaning, windows, post-renovation cleanup, and upholstery care.',
        tg: 'Мутахассиси тозакунӣ барои тозакунии амиқ, тиреза, баъди таъмир ва мебел.',
      ),
      'm8' => tr(
        context,
        ru: 'Маляр для стен, потолков и фасадов с ровным и аккуратным результатом.',
        en: 'Painter for walls, ceilings, and facades with smooth and tidy results.',
        tg: 'Рангмол барои девор, сақф ва фасад бо натиҷаи ҳамвору тоза.',
      ),
      'm9' => tr(
        context,
        ru: 'Специалист по полам: стяжка, наливной пол, линолеум, ламинат и паркет.',
        en: 'Flooring specialist for screed, self-leveling floors, linoleum, laminate, and parquet.',
        tg: 'Мутахассиси фарш барои стяжка, фарши худҳамвор, линолеум, ламинат ва паркет.',
      ),
      'm10' => tr(
        context,
        ru: 'Срочный мастер 24/7 для электрики, сантехники и мелкого ночного ремонта.',
        en: '24/7 urgent technician for emergency plumbing, electrical issues, and minor night repairs.',
        tg: 'Устои таъҷилӣ 24/7 барои барқ, сантехника ва таъмири хурди шабона.',
      ),
      'm11' => tr(
        context,
        ru: 'Специалист по бытовой технике: подключение стиралок, плит, вытяжек и холодильников.',
        en: 'Home appliance specialist for connecting washers, cookers, hoods, and refrigerators.',
        tg: 'Мутахассиси техникаи хонагӣ барои пайваст кардани мошини ҷомашӯӣ, плита, ҳавокаш ва яхдон.',
      ),
      'm12' => tr(
        context,
        ru: 'Универсальный домашний мастер: карнизы, зеркала, кронштейны и мелкая отделка.',
        en: 'All-around home technician for curtain rods, mirrors, TV mounts, and small finishing jobs.',
        tg: 'Устои ҳамаҷониба барои карниз, оина, кронштейн ва корҳои хурди хона.',
      ),
      _ => description,
    };
  }

  Color get avatarColor {
    const colors = [
      Color(0xFF4CAF50),
      Color(0xFF2196F3),
      Color(0xFF9C27B0),
      Color(0xFFFF9800),
      Color(0xFFE91E63),
      Color(0xFF009688),
      Color(0xFF3F51B5),
      Color(0xFFFF5722),
    ];
    return colors[id.hashCode.abs() % colors.length];
  }
}

const List<_MasterData> _allMasters = [
  _MasterData(
    id: 'm1',
    name: 'Firdavs Karimov',
    specialty: 'Electrical',
    rating: 4.9,
    description:
        'Experienced electrician with fast on-site visits in Dushanbe, clean installation, and accurate diagnostics.',
    distance: '1.4',
    priceFrom: 60,
    phone: '900111001',
  ),
  _MasterData(
    id: 'm2',
    name: 'Rustam Saidov',
    specialty: 'Plumbing',
    rating: 4.8,
    description:
        'Plumber for apartments and houses. Boiler installation, leak repair, and pipe replacement.',
    distance: '0.8',
    priceFrom: 80,
    phone: '900222002',
  ),
  _MasterData(
    id: 'm3',
    name: 'Daler Nazarov',
    specialty: 'Finishing',
    rating: 4.7,
    description:
        'Finishing specialist for putty, plaster, tile work, reveals, and final detailing.',
    distance: '1.9',
    priceFrom: 70,
    phone: '900333003',
  ),
  _MasterData(
    id: 'm4',
    name: 'Somon Yusupov',
    specialty: 'Furniture & doors',
    rating: 4.8,
    description:
        'Furniture assembly plus door and lock installation with clean, fast work.',
    distance: '2.2',
    priceFrom: 50,
    phone: '900444004',
  ),
  _MasterData(
    id: 'm5',
    name: 'Bakhrom Ashurov',
    specialty: 'CCTV',
    rating: 4.9,
    description:
        'CCTV and intercom specialist for installation and remote access setup.',
    distance: '3.1',
    priceFrom: 100,
    phone: '900555005',
  ),
  _MasterData(
    id: 'm6',
    name: 'Farrukh Ismoilov',
    specialty: 'Air conditioning',
    rating: 4.8,
    description:
        'Air conditioner installation and maintenance: cleaning, refill, repair, and removal.',
    distance: '1.6',
    priceFrom: 120,
    phone: '900666006',
  ),
  _MasterData(
    id: 'm7',
    name: 'Abdullo Mirzoev',
    specialty: 'Cleaning',
    rating: 4.6,
    description:
        'Cleaning specialist for deep cleaning, windows, post-renovation cleanup, and upholstery care.',
    distance: '0.9',
    priceFrom: 15,
    phone: '900777007',
  ),
  _MasterData(
    id: 'm8',
    name: 'Shamsiddin Olimov',
    specialty: 'Finishing',
    rating: 4.7,
    description:
        'Painter for walls, ceilings, and facades with smooth and tidy results.',
    distance: '2.0',
    priceFrom: 40,
    phone: '900888008',
  ),
  _MasterData(
    id: 'm9',
    name: 'Jamshed Rakhmatulloev',
    specialty: 'Floors & laminate',
    rating: 4.7,
    description:
        'Flooring specialist for screed, self-leveling floors, linoleum, laminate, and parquet.',
    distance: '1.3',
    priceFrom: 45,
    phone: '900999009',
  ),
  _MasterData(
    id: 'm10',
    name: 'Sirodjiddin Khakimov',
    specialty: 'Electrical',
    rating: 4.9,
    description:
        '24/7 urgent technician for emergency plumbing, electrical issues, and minor night repairs.',
    distance: '0.6',
    priceFrom: 100,
    phone: '901010010',
  ),
  _MasterData(
    id: 'm11',
    name: 'Kamol Nabiev',
    specialty: 'Air conditioning',
    rating: 4.6,
    description:
        'Home appliance specialist for connecting washers, cookers, hoods, and refrigerators.',
    distance: '1.7',
    priceFrom: 70,
  ),
  _MasterData(
    id: 'm12',
    name: 'Zafar Boboev',
    specialty: 'Furniture & doors',
    rating: 4.5,
    description:
        'All-around home technician for curtain rods, mirrors, TV mounts, and small finishing jobs.',
    distance: '2.5',
    priceFrom: 40,
  ),
];

class MastersNearbyScreen extends StatefulWidget {
  final String? initialFilter;
  const MastersNearbyScreen({super.key, this.initialFilter});

  @override
  State<MastersNearbyScreen> createState() => _MastersNearbyScreenState();
}

class _MastersNearbyScreenState extends State<MastersNearbyScreen> {
  late String _selectedFilter;

  @override
  void initState() {
    super.initState();
    const filters = {
      'Все': 'All',
      'Ҳама': 'All',
      'Электрика': 'Electrical',
      'Барқ': 'Electrical',
      'Сантехника': 'Plumbing',
      'Отделка': 'Finishing',
      'Пардоз': 'Finishing',
      'Мебель и двери': 'Furniture & doors',
      'Мебел ва дарҳо': 'Furniture & doors',
      'Видеонаблюдение': 'CCTV',
      'Камераҳо': 'CCTV',
      'Кондиционеры': 'Air conditioning',
      'Кондитсионер': 'Air conditioning',
      'Уборка': 'Cleaning',
      'Тозакунӣ': 'Cleaning',
      'Полы и ламинат': 'Floors & laminate',
      'Фарш ва ламинат': 'Floors & laminate',
    };
    _selectedFilter =
        filters[widget.initialFilter] ?? widget.initialFilter ?? 'All';
  }

  static const List<String> _filters = [
    'All',
    'Electrical',
    'Plumbing',
    'Finishing',
    'Furniture & doors',
    'CCTV',
    'Air conditioning',
    'Cleaning',
    'Floors & laminate',
  ];

  List<_MasterData> get _filtered {
    if (_selectedFilter == 'All') return _allMasters;
    return _allMasters.where((m) => m.specialty == _selectedFilter).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;
    return Scaffold(
      backgroundColor: context.bgColor,
      appBar: AppBar(
        backgroundColor: context.cardColor,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new,
            size: 20,
            color: context.textColor,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          tr(
            context,
            ru: 'Мастера рядом',
            en: 'Masters nearby',
            tg: 'Устоҳои наздик',
          ),
          style: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: context.textColor,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(
              Icons.tune_rounded,
              color: context.textColor,
              size: 24,
            ),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          // Category filter chips
          Container(
            color: context.cardColor,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: _filters.map((f) {
                  final isSelected = _selectedFilter == f;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedFilter = f),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? const Color(0xFF4CAF50)
                              : context.elevatedCardColor,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isSelected
                                ? const Color(0xFF4CAF50)
                                : context.dividerColor,
                          ),
                        ),
                        child: Text(
                          localizedMasterSpecialty(context, f),
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: isSelected ? Colors.white : context.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          const Divider(height: 1, color: Color(0xFFEEEEEE)),
          // Master list
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.person_search_rounded,
                          size: 72,
                          color: Colors.grey[300],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          tr(
                            context,
                            ru: 'Мастеров не найдено',
                            en: 'No masters found',
                            tg: 'Усто ёфт нашуд',
                          ),
                          style: GoogleFonts.inter(
                            fontSize: 16,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      return _buildMasterCard(filtered[index]);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildMasterCard(_MasterData master) {
    return _HoverMasterCard(master: master);
  }
}

class _HoverMasterCard extends StatefulWidget {
  final _MasterData master;
  const _HoverMasterCard({required this.master});

  @override
  State<_HoverMasterCard> createState() => _HoverMasterCardState();
}

class _HoverMasterCardState extends State<_HoverMasterCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final master = widget.master;
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => MasterDetailScreen(master: master),
          ),
        ),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: _hovered
                ? (context.isDarkMode
                    ? const Color(0xFF1B2C22)
                    : const Color(0xFFF1FBF3))
                : context.elevatedCardColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: _hovered ? const Color(0xFF4CAF50) : Colors.transparent,
              width: 1.5,
            ),
            boxShadow: context.softShadow,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Avatar with initials
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: master.avatarColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: master.avatarColor.withOpacity(0.3),
                  ),
                ),
                child: Center(
                  child: Text(
                    master.localizedInitials(context),
                    style: GoogleFonts.inter(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: master.avatarColor,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            master.localizedName(context),
                            style: GoogleFonts.inter(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: context.textColor,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Row(
                          children: [
                            const Icon(
                              Icons.star_rounded,
                              color: Colors.orange,
                              size: 16,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              master.rating.toString(),
                              style: GoogleFonts.inter(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: Colors.orange,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      master.localizedSpecialty(context),
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        color: const Color(0xFF4CAF50),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      master.localizedDescription(context),
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: context.textSecondary,
                        height: 1.4,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          size: 14,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(width: 3),
                        Text(
                          '${master.distance} ${tr(context, ru: 'км', en: 'km', tg: 'км')}',
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: context.textSecondary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          '${tr(context, ru: 'от', en: 'from', tg: 'аз')} ${MoneyFormat.format(master.priceFrom, AppCurrency.tjs, 'ru')}',
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: context.textColor,
                          ),
                        ),
                        const Spacer(),
                        ElevatedButton(
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) =>
                                  MasterDetailScreen(master: master),
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF4CAF50),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 0,
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: Text(
                            tr(
                              context,
                              ru: 'Подробнее',
                              en: 'Details',
                              tg: 'Муфассал',
                            ),
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.05, end: 0);
  }
}

// --- Master Detail Screen ---
class MasterDetailScreen extends StatefulWidget {
  final _MasterData master;
  const MasterDetailScreen({super.key, required this.master});

  @override
  State<MasterDetailScreen> createState() => _MasterDetailScreenState();
}

class _MasterDetailServiceLine {
  final String name;
  final int? amountTjs;
  final String? unit;
  final bool isFrom;
  final bool isFree;

  const _MasterDetailServiceLine(
    this.name, {
    this.amountTjs,
    this.unit,
    this.isFrom = false,
    this.isFree = false,
  });
}

class _MasterDetailScreenState extends State<MasterDetailScreen> {
  bool _didLogMasterSms = false;

  static Map<String, List<List<String>>> get _servicesBySpecialty => {
    'Electrical': [
      ['Outlet replacement', '60 tjs'],
      ['Chandelier installation', '80 tjs'],
      ['Wiring installation', 'from 30 tjs/m'],
      ['Electrical panel setup', '120 tjs'],
      ['Diagnostics', '50 tjs'],
    ],
    'Plumbing': [
      ['Faucet replacement', '80 tjs'],
      ['Toilet installation', '100 tjs'],
      ['Boiler repair', '120 tjs'],
      ['Pipe replacement', 'от 40 tjs/м'],
      ['Drain unclogging', '60 tjs'],
    ],
    'Finishing': [
      ['Wall plastering', 'от 70 tjs/м²'],
      ['Tile installation', 'от 80 tjs/м²'],
      ['Wall putty', 'от 50 tjs/м²'],
      ['Wall painting', 'от 40 tjs/м²'],
      ['Reveals', '120 tjs/шт'],
    ],
    'Furniture & doors': [
      ['Wardrobe assembly', '100 tjs'],
      ['Door installation', '150 tjs'],
      ['Lock installation', '50 tjs'],
      ['Bed assembly', '80 tjs'],
      ['Kitchen assembly', '200 tjs'],
    ],
    'CCTV': [
      ['Camera installation', '150 tjs'],
      ['DVR setup', '100 tjs'],
      ['Cable routing', 'от 20 tjs/м'],
      ['Intercom installation', '200 tjs'],
      ['Remote access setup', '80 tjs'],
    ],
    'Air conditioning': [
      ['AC installation', '250 tjs'],
      ['Filter cleaning', '80 tjs'],
      ['Refrigerant refill', '120 tjs'],
      ['Removal', '100 tjs'],
      ['Repair', 'from 150 tjs'],
    ],
    'Cleaning': [
      ['Deep cleaning', '150 tjs'],
      ['Post-renovation cleaning', '200 tjs'],
      ['Window washing', '50 tjs'],
      ['Upholstery cleaning', '120 tjs'],
      ['Daily cleaning', '80 tjs'],
    ],
    'Floors & laminate': [
      ['Laminate installation', 'от 45 tjs/м²'],
      ['Floor screed', 'от 60 tjs/м²'],
      ['Self-leveling floor', 'от 80 tjs/м²'],
      ['Linoleum installation', 'от 35 tjs/м²'],
      ['Parquet installation', 'от 100 tjs/м²'],
    ],
  };

  List<List<String>> get _services =>
      _servicesBySpecialty[widget.master.specialty] ??
      [
        ['Consultation', 'Free'],
        ['On-site visit', '500 tjs'],
        ['Estimate preparation', '1 000 tjs'],
      ];

  @override
  void initState() {
    super.initState();
    // РџСЂРё РїСЂРѕСЃРјРѕС‚СЂРµ РїСЂРѕС„РёР»СЏ РѕС‚РїСЂР°вР»СЏРµРј "SMS" РјР°СЃС‚РµСЂСѓ
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_didLogMasterSms) return;
    _didLogMasterSms = true;
    NotificationStorage.addMasterSms(widget.master.localizedName(context));
  }

  @override
  Widget build(BuildContext context) {
    final master = widget.master;
    final services = _services
        .map((s) => _parseMasterServiceLine(s[0], s[1]))
        .toList();

    // Р”РѕР±Р°вР»СЏРµРј СѓСЃР»СѓРіРё РёР· MasterStorage, РµСЃР»Рё РµСЃС‚СЊ С‚РµР»РµС„РѕРЅ
    if (master.phone != null) {
      final custom = MasterStorage.getServices(master.phone!);
      for (var s in custom) {
        services.add(_MasterDetailServiceLine(s.name, amountTjs: s.price));
      }
    }

    return Scaffold(
      backgroundColor: context.cardColor,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 260,
            pinned: true,
            backgroundColor: context.cardColor,
            leading: IconButton(
              icon: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: context.elevatedCardColor,
                  shape: BoxShape.circle,
                  boxShadow: context.softShadow,
                ),
                child: Icon(
                  Icons.arrow_back_ios_new,
                  size: 16,
                  color: context.textColor,
                ),
              ),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: context.elevatedCardColor,
                    shape: BoxShape.circle,
                    boxShadow: context.softShadow,
                  ),
                  child: Icon(
                    Icons.favorite_border_rounded,
                    size: 18,
                    color: context.textColor,
                  ),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                color: master.avatarColor.withOpacity(0.08),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 60),
                      Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          color: master.avatarColor.withOpacity(0.18),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: master.avatarColor.withOpacity(0.4),
                            width: 3,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            master.localizedInitials(context),
                            style: GoogleFonts.inter(
                              fontSize: 46,
                              fontWeight: FontWeight.w900,
                              color: master.avatarColor,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              master.localizedName(context),
                              style: GoogleFonts.inter(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: context.textColor,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              master.localizedSpecialty(context),
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                color: const Color(0xFF4CAF50),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Row(
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            color: Colors.orange,
                            size: 18,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            master.rating.toString(),
                            style: GoogleFonts.inter(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: Colors.orange,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '(128)',
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: _detailInfoChip(
                          Icons.verified_outlined,
                          tr(
                            context,
                            ru: 'Проверен',
                            en: 'Verified',
                            tg: 'Санҷидашуда',
                          ),
                          const Color(0xFF4CAF50),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _detailInfoChip(
                          Icons.access_time_rounded,
                          tr(
                            context,
                            ru: '10 лет',
                            en: '10 years',
                            tg: '10 сол',
                          ),
                          const Color(0xFF4CAF50),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _detailInfoChip(
                          Icons.location_on_outlined,
                          '${master.distance} ${tr(context, ru: 'км', en: 'km', tg: 'км')}',
                          const Color(0xFF4CAF50),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text(
                    tr(
                      context,
                      ru: 'О мастере',
                      en: 'About the master',
                      tg: 'Дар бораи усто',
                    ),
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: context.textColor,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${master.localizedDescription(context).replaceAll('…', '').trim()}. ${tr(context, ru: 'Работаю аккуратно и в срок.', en: 'I work neatly and on time.', tg: 'Тозаву саривақт кор мекунам.')}',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: const Color(0xFF4CAF50),
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    tr(context, ru: 'Услуги', en: 'Services', tg: 'Хизматҳо'),
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: context.textColor,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    decoration: BoxDecoration(
                      color: context.surfaceColor,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: services.asMap().entries.map((e) {
                        final idx = e.key;
                        final s = e.value;
                        return Column(
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    localizedMasterServiceName(context, s.name),
                                    style: GoogleFonts.inter(
                                      fontSize: 14,
                                      color: context.textColor,
                                    ),
                                  ),
                                  Text(
                                    _formatMasterServicePrice(context, s),
                                    style: GoogleFonts.inter(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFF4CAF50),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (idx < services.length - 1)
                              const Divider(
                                height: 1,
                                indent: 16,
                                endIndent: 16,
                              ),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        decoration: BoxDecoration(
          color: context.cardColor,
          boxShadow: context.softShadow,
        ),
        child: SizedBox(
          height: 52,
          child: ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => BookingScreen(master: master),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4CAF50),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 0,
            ),
            child: Text(
              tr(
                context,
                ru: 'Записаться',
                en: 'Book now',
                tg: 'Фармоиш додан',
              ),
              style: GoogleFonts.inter(
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _detailInfoChip(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.07),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.15)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 6),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  _MasterDetailServiceLine _parseMasterServiceLine(
    String name,
    String rawPrice,
  ) {
    final normalized = rawPrice.replaceAll(' ', ' ').trim();
    final rawLower = normalized.toLowerCase();
    if (rawLower.contains('free') || rawLower.contains('бесплат')) {
      return _MasterDetailServiceLine(name, isFree: true);
    }

    final amountMatch = RegExp(r'\d[\d ]*').firstMatch(normalized);
    final amount = amountMatch == null
        ? null
        : int.tryParse(amountMatch.group(0)!.replaceAll(' ', ''));

    String? unit;
    if (rawLower.contains('/sq m') || rawLower.contains('/м2') || rawLower.contains('/м²')) {
      unit = 'м²';
    } else if (rawLower.contains('/item') || rawLower.contains('/шт')) {
      unit = 'шт';
    } else if (rawLower.contains('/m') || rawLower.contains('/м')) {
      unit = 'м';
    }

    return _MasterDetailServiceLine(
      name,
      amountTjs: amount,
      unit: unit,
      isFrom: rawLower.startsWith('from') || rawLower.startsWith('от'),
    );
  }

  String _formatMasterServicePrice(
    BuildContext context,
    _MasterDetailServiceLine service,
  ) {
    if (service.isFree) return tr(context, ru: 'Бесплатно', en: 'Free', tg: 'Ройгон');
    if (service.amountTjs == null) return '';

    final amount = MoneyFormat.format(
      service.amountTjs!,
      AppCurrency.tjs,
      'ru',
    );
    final prefix = service.isFrom
        ? tr(context, ru: 'от ', en: 'from ', tg: 'аз ')
        : '';
    final unit = service.unit == null ? '' : '/${unitLabel(context, service.unit!)}';
    return '$prefix$amount$unit';
  }
}

// --- Home Screen ---
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool get _isDark => Theme.of(context).brightness == Brightness.dark;

  Color get _darkCard => const Color(0xFF171A24);
  Color get _darkCardSoft => const Color(0xFF222736);
  Color get _darkTextPrimary => const Color(0xFFF6F7FB);
  Color get _darkTextMuted => const Color(0xFFB7BECE);

  @override
  void initState() {
    super.initState();
    cartManager.addListener(_rebuild);
  }

  @override
  void dispose() {
    cartManager.removeListener(_rebuild);
    super.dispose();
  }

  void _rebuild() => setState(() {});

  Widget _buildStatCard(
    String label,
    String value,
    IconData icon,
    Color color, {
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
        decoration: BoxDecoration(
          color: context.cardColor,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: context.textColor,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 12,
                color: context.hintColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Stack(
        children: [
          if (_isDark)
            Positioned.fill(
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF07101C),
                      Color(0xFF0A0D14),
                      Color(0xFF06070B),
                    ],
                    stops: [0, 0.5, 1],
                  ),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      top: -120,
                      left: -80,
                      child: Container(
                        width: 340,
                        height: 340,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [Color(0xCC123A5C), Color(0x00123A5C)],
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: -160,
                      right: -100,
                      child: Container(
                        width: 360,
                        height: 360,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [Color(0x884B136C), Color(0x004B136C)],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                _buildHeader(),
                const SizedBox(height: 24),
                _buildSearchBar(),
                const SizedBox(height: 24),
                _buildQuickInfo(),
                const SizedBox(height: 32),
                _buildCategories(),
                const SizedBox(height: 32),
                _buildPromoBanner(),
                const SizedBox(height: 32),
                _buildHowItWorks(),
                const SizedBox(height: 32),
                _buildPopularMasters(),
                const SizedBox(height: 32),
                _buildReviews(),
                const SizedBox(height: 32),
                _buildToolStore(),
                const SizedBox(height: 32),
                _buildSupportBanner(),
                const SizedBox(height: 100),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.location_on, size: 14, color: context.textSecondary),
                SizedBox(width: 4),
                Text(
                  context.l10n.homeCity,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: context.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            SizedBox(height: 4),
            SizedBox(height: 4),
            Text(
              '${context.l10n.hello}, ${localizedCurrentDisplayName(context)}! 👋',
              style: GoogleFonts.inter(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: context.textColor,
              ),
            ),
          ],
        ),
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: _isDark ? _darkCardSoft.withOpacity(0.9) : context.surfaceColor,
            shape: BoxShape.circle,
            border: _isDark ? Border.all(color: Colors.white.withOpacity(0.08)) : null,
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(
                Icons.notifications_none_rounded,
                color: context.textColor,
                size: 24,
              ),
              Positioned(
                top: 10,
                right: 10,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: const Color(0xFF4CAF50),
                    shape: BoxShape.circle,
                    border: Border.all(color: context.cardColor, width: 1.5),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    ).animate().fadeIn().slideY(begin: -0.2, end: 0);
  }

  Widget _buildSearchBar() {
    return StatefulBuilder(
      builder: (context, setState) {
        bool isHovered = false;
        return MouseRegion(
          onEnter: (_) => setState(() {}),
          onExit: (_) => setState(() {}),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            height: _isDark ? 70 : 64,
            decoration: BoxDecoration(
              color: _isDark ? const Color(0xFF262D3A).withOpacity(0.78) : context.cardColor,
              borderRadius: BorderRadius.circular(_isDark ? 24 : 22),
              boxShadow: [
                BoxShadow(
                  color: _isDark
                      ? const Color(0xFF0D1320).withOpacity(0.55)
                      : Colors.black.withOpacity(0.05),
                  blurRadius: _isDark ? 28 : 15,
                  offset: const Offset(0, 5),
                ),
              ],
              border: Border.all(
                color: _isDark
                    ? const Color(0xFF4668B8).withOpacity(0.7)
                    : context.dividerColor.withOpacity(0.5),
                width: _isDark ? 1.4 : 1,
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                const Icon(
                  Icons.search_rounded,
                  color: Color(0xFF4CAF50),
                  size: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    onSubmitted: (value) {
                      dashboardKey.currentState?.setIndex(1);
                    },
                    decoration: InputDecoration(
                      hintText: context.l10n.homeSearchHint,
                      hintStyle: GoogleFonts.inter(
                        color: _isDark
                            ? _darkTextMuted.withOpacity(0.72)
                            : context.textSecondary.withOpacity(0.5),
                        fontSize: 16,
                        fontWeight: _isDark ? FontWeight.w500 : FontWeight.w400,
                      ),
                      filled: false,
                      fillColor: Colors.transparent,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      disabledBorder: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: _isDark
                        ? const Color(0xFF33563A).withOpacity(0.72)
                        : const Color(0xFF4CAF50).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.tune_rounded,
                    color: Color(0xFF4CAF50),
                    size: 20,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.1, end: 0);
  }

  Widget _buildQuickInfo() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _buildInfoChip(
            Icons.verified_user_outlined,
            context.l10n.chipG1,
            context.l10n.chipG2,
          ),
          const SizedBox(width: 12),
          _buildInfoChip(
            Icons.people_outline_rounded,
            context.l10n.chipV1,
            context.l10n.chipV2,
          ),
          const SizedBox(width: 12),
          _buildInfoChip(
            Icons.access_time_rounded,
            context.l10n.chipT1,
            context.l10n.chipT2,
          ),
        ],
      ),
    ).animate().fadeIn(delay: 200.ms);
  }

  Widget _buildInfoChip(IconData icon, String title, String subtitle) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: _isDark ? _darkCardSoft.withOpacity(0.92) : context.surfaceColor,
        borderRadius: BorderRadius.circular(16),
        border: _isDark ? Border.all(color: Colors.white.withOpacity(0.08)) : null,
        boxShadow: _isDark
            ? [
                BoxShadow(
                  color: Colors.black.withOpacity(0.16),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ]
            : null,
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: const Color(0xFF4CAF50)),
          SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.inter(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: _isDark ? _darkTextPrimary : context.textColor,
                ),
              ),
              Text(
                subtitle,
                style: GoogleFonts.inter(
                  fontSize: 9,
                  color: _isDark ? _darkTextMuted : context.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCategories() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              context.l10n.catTitle,
              style: GoogleFonts.inter(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: context.textColor,
                letterSpacing: -0.5,
              ),
            ),
            GestureDetector(
              onTap: () {
                dashboardKey.currentState?.setIndex(1);
              },
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Row(
                  children: [
                    Text(
                      context.l10n.catAll,
                      style: GoogleFonts.inter(
                        fontSize: 15,
                        color: const Color(0xFF4CAF50),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 12,
                      color: Color(0xFF4CAF50),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: AppData.categories.map((category) {
              return Padding(
                padding: const EdgeInsets.only(right: 16),
                child: _buildCategoryItem(
                  category.icon,
                  context.l10n.categoryTitle(category.categoryKey),
                  category.bgColor,
                  category.iconColor,
                  () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            CategoryDetailScreen(category: category),
                      ),
                    );
                  },
                ),
              );
            }).toList(),
          ),
        ),
      ],
    ).animate().fadeIn(delay: 300.ms);
  }

  Widget _buildCategoryItem(
    IconData icon,
    String label,
    Color bgColor,
    Color iconColor,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(20),
              boxShadow: _isDark
                  ? [
                      BoxShadow(
                        color: iconColor.withOpacity(0.55),
                        blurRadius: 18,
                        spreadRadius: 1,
                      ),
                    ]
                  : null,
            ),
            child: Icon(icon, color: iconColor, size: 28),
          ),
          const SizedBox(height: 10),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: _isDark ? _darkTextPrimary : context.textColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPromoBanner() {
    return InkWell(
          onTap: () => dashboardKey.currentState?.setIndex(1),
          child: Container(
            width: double.infinity,
            height: 200,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(32),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF28a745).withOpacity(_isDark ? 0.4 : 0.15),
                  blurRadius: _isDark ? 42 : 30,
                  offset: const Offset(0, 15),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(32),
              child: Stack(
                children: [
                  Image.network(
                    'https://images.unsplash.com/photo-1581578731548-c64695cc6952?w=800&q=80',
                    width: double.infinity,
                    height: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                        Container(color: const Color(0xFF28a745)),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [
                          const Color(0xFF1E8E3E).withOpacity(_isDark ? 0.94 : 0.95),
                          const Color(0xFF28a745).withOpacity(_isDark ? 0.62 : 0.6),
                          _isDark
                              ? const Color(0xFF07090F).withOpacity(0.55)
                              : Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.3),
                            ),
                          ),
                          child: Text(
                            context.l10n.promoOff,
                            style: GoogleFonts.inter(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          context.l10n.promoTitle,
                          style: GoogleFonts.inter(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                            height: 1.1,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Text(
                              context.l10n.promoLbl,
                              style: GoogleFonts.inter(
                                color: Colors.white.withOpacity(0.9),
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'MASTER20',
                                style: GoogleFonts.inter(
                                  color: const Color(0xFF28a745),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        )
        .animate()
        .fadeIn(duration: 800.ms)
        .slideY(begin: 0.2, end: 0, curve: Curves.easeOutBack);
  }

  Widget _buildHowItWorks() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.howTitle,
          style: GoogleFonts.inter(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: context.textColor,
          ),
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildStepCard('1', context.l10n.s1t, context.l10n.s1s),
            _buildStepCard('2', context.l10n.s2t, context.l10n.s2s),
            _buildStepCard('3', context.l10n.s3t, context.l10n.s3s),
          ],
        ),
      ],
    ).animate().fadeIn(delay: 500.ms);
  }

  Widget _buildStepCard(String number, String title, String subtitle) {
    return Container(
      width: (MediaQuery.of(context).size.width - 72) / 3,
      padding: EdgeInsets.symmetric(vertical: 24),
      decoration: BoxDecoration(
        color: _isDark ? _darkCard.withOpacity(0.92) : context.cardColor,
        borderRadius: BorderRadius.circular(24),
        border: _isDark ? Border.all(color: Colors.white.withOpacity(0.1)) : null,
        boxShadow: [
          BoxShadow(
            color: _isDark ? Colors.black.withOpacity(0.2) : Colors.black.withOpacity(0.02),
            blurRadius: _isDark ? 24 : 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFF28a745),
              shape: BoxShape.circle,
              boxShadow: _isDark
                  ? [
                      BoxShadow(
                        color: const Color(0xFF28a745).withOpacity(0.45),
                        blurRadius: 18,
                        spreadRadius: 1,
                      ),
                    ]
                  : null,
            ),
            child: Center(
              child: Text(
                number,
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 18,
                ),
              ),
            ),
          ),
          SizedBox(height: 14),
          Text(
            title,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: _isDark ? _darkTextPrimary : context.textColor,
            ),
          ),
          Text(
            subtitle,
            style: GoogleFonts.inter(
              fontSize: 12,
              color: _isDark ? _darkTextMuted : context.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPopularMasters() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              context.l10n.popTitle,
              style: GoogleFonts.inter(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: context.textColor,
              ),
            ),
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const MastersNearbyScreen(),
                  ),
                );
              },
              child: Text(
                context.l10n.popAll,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: Color(0xFF4CAF50),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 20),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildMasterCard(_allMasters[0]),
              SizedBox(width: 16),
              _buildMasterCard(_allMasters[1]),
              SizedBox(width: 16),
              _buildMasterCard(_allMasters[2]),
              SizedBox(width: 16),
              _buildMasterCard(_allMasters[3]),
            ],
          ),
        ),
      ],
    ).animate().fadeIn(delay: 600.ms);
  }

  Widget _buildMasterCard(_MasterData master) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => MasterDetailScreen(master: master),
          ),
        );
      },
      child: Container(
        width: 200,
        decoration: BoxDecoration(
          color: _isDark ? _darkCard.withOpacity(0.94) : context.cardColor,
          borderRadius: BorderRadius.circular(24),
          border: _isDark ? Border.all(color: Colors.white.withOpacity(0.12)) : null,
          boxShadow: [
            BoxShadow(
              color: _isDark
                  ? master.avatarColor.withOpacity(0.18)
                  : Colors.black.withOpacity(0.02),
              blurRadius: _isDark ? 22 : 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Container(
                  height: 140,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: _isDark
                        ? master.avatarColor.withOpacity(0.22)
                        : master.avatarColor.withOpacity(0.1),
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(24),
                    ),
                  ),
                  child: Center(
                    child: Text(
                      master.localizedInitials(context),
                      style: GoogleFonts.inter(
                        fontSize: 48,
                        fontWeight: FontWeight.w900,
                        color: _isDark ? Colors.white : master.avatarColor,
                        shadows: _isDark
                            ? [
                                Shadow(
                                  color: master.avatarColor.withOpacity(0.8),
                                  blurRadius: 24,
                                ),
                              ]
                            : null,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: ValueListenableBuilder<Set<String>>(
                    valueListenable: GlobalState.favoritesNotifier,
                    builder: (context, favorites, _) {
                      final isFav = favorites.contains(master.id);
                      return GestureDetector(
                        onTap: () {
                          final current = Set<String>.from(
                            GlobalState.favoritesNotifier.value,
                          );
                          if (isFav) {
                            current.remove(master.id);
                          } else {
                            current.add(master.id);
                          }
                          GlobalState.favoritesNotifier.value = current;
                        },
                        child: Container(
                          padding: EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: _isDark ? Colors.white.withOpacity(0.14) : Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(_isDark ? 0.22 : 0.1),
                                blurRadius: 8,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Icon(
                            isFav ? Icons.favorite : Icons.favorite_border,
                            size: 20,
                            color: isFav ? Colors.red : Colors.grey[400],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
            Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          master.localizedName(context),
                          style: GoogleFonts.inter(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: _isDark ? _darkTextPrimary : null,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.star_rounded,
                            size: 16,
                            color: Colors.orange,
                          ),
                          Text(
                            master.rating.toString(),
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: _isDark ? _darkTextPrimary : null,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Text(
                    master.localizedSpecialty(context),
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: _isDark ? _darkTextMuted : context.textSecondary,
                    ),
                  ),
                  SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        tr(
                          context,
                          ru: 'от ${master.priceFrom} с',
                          en: 'from ${master.priceFrom}',
                          tg: 'аз ${master.priceFrom} с',
                        ),
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF4CAF50),
                        ),
                      ),
                      Text(
                        tr(context, ru: 'Вызвать', en: 'Call', tg: 'Даъват'),
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF4CAF50),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReviews() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          tr(
            context,
            ru: 'Отзывы клиентов',
            en: 'Customer reviews',
            tg: 'Назарҳои муштариён',
          ),
          style: GoogleFonts.inter(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: context.textColor,
          ),
        ),
        const SizedBox(height: 20),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildReviewCard(
                tr(context, ru: 'Анна К.', en: 'Anna K.', tg: 'Анна К.'),
                tr(
                  context,
                  ru: 'Электрик приехал за 25 минут, всё сделал быстро и аккуратно. Рекомендую!',
                  en: 'The electrician arrived in 25 minutes and did everything quickly and neatly. Recommended!',
                  tg: 'Барқчӣ дар 25 дақиқа омад, ҳама чизро зуд ва тоза анҷом дод. Тавсия медиҳам!',
                ),
                5,
              ),
              const SizedBox(width: 16),
              _buildReviewCard(
                tr(
                  context,
                  ru: 'Джамшед Р.',
                  en: 'Jamshed R.',
                  tg: 'Ҷамшед Р.',
                ),
                tr(
                  context,
                  ru: 'Отличный мастер по сантехнике. Устранил протечку и заменил кран за час.',
                  en: 'Excellent plumbing specialist. Fixed the leak and replaced the faucet in an hour.',
                  tg: 'Устои аълои сантехника. Шоришро бартараф кард ва кранро дар як соат иваз намуд.',
                ),
                5,
              ),
              const SizedBox(width: 16),
              _buildReviewCard(
                tr(context, ru: 'Мадина С.', en: 'Madina S.', tg: 'Мадина С.'),
                tr(
                  context,
                  ru: 'Очень довольна уборкой. Всё блестит, мастер пришёл вовремя и был вежлив.',
                  en: 'Very happy with the cleaning. Everything shines, the master arrived on time and was polite.',
                  tg: 'Аз тозакунӣ хеле розӣ ҳастам. Ҳама чиз медурахшад, усто сари вақт омад ва хушмуомила буд.',
                ),
                4,
              ),
              const SizedBox(width: 16),
              _buildReviewCard(
                tr(context, ru: 'Алишер Х.', en: 'Alisher H.', tg: 'Алишер Ҳ.'),
                tr(
                  context,
                  ru: 'Заказывал сборку мебели. Собрали огромный шкаф за пару часов. Качество супер!',
                  en: 'Ordered furniture assembly. They assembled a huge wardrobe in a couple of hours. Great quality!',
                  tg: 'Монтажи мебел фармоиш додам. Ҷевони калонро дар ду соат ҷамъ карданд. Сифат олӣ!',
                ),
                5,
              ),
            ],
          ),
        ),
      ],
    ).animate().fadeIn(delay: 700.ms);
  }

  Widget _buildReviewCard(String name, String text, int rating) {
    return Container(
      width: 280,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _isDark ? _darkCard.withOpacity(0.95) : context.cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: _isDark ? Colors.white.withOpacity(0.1) : context.dividerColor.withOpacity(0.5),
        ),
        boxShadow: _isDark
            ? [
                BoxShadow(
                  color: Colors.black.withOpacity(0.22),
                  blurRadius: 22,
                  offset: const Offset(0, 8),
                ),
              ]
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: _isDark ? const Color(0xFF4CAF50) : const Color(0xFF4CAF50).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: _isDark
                      ? [
                          BoxShadow(
                            color: const Color(0xFF4CAF50).withOpacity(0.45),
                            blurRadius: 16,
                          ),
                        ]
                      : null,
                ),
                child: Center(
                  child: Text(
                    name[0],
                    style: TextStyle(
                      color: _isDark ? Colors.white : const Color(0xFF4CAF50),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.bold,
                      color: _isDark ? _darkTextPrimary : null,
                    ),
                  ),
                  Row(
                    children: List.generate(
                      rating,
                      (_) => const Icon(
                        Icons.star_rounded,
                        size: 14,
                        color: Colors.orange,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            text,
            style: GoogleFonts.inter(
              fontSize: 14,
              color: _isDark
                  ? _darkTextPrimary.withOpacity(0.92)
                  : context.textColor.withOpacity(0.8),
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToolStore() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              tr(
                context,
                ru: 'Магазин инструментов',
                en: 'Tool store',
                tg: 'Мағозаи асбобҳо',
              ),
              style: GoogleFonts.inter(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: context.textColor,
              ),
            ),
            Text(
              tr(context, ru: 'Все >', en: 'All >', tg: 'Ҳама >'),
              style: GoogleFonts.inter(
                fontSize: 14,
                color: Color(0xFF4CAF50),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: 0.85,
          children: [
            _buildToolCard(
              Product(
                id: '1',
                name: 'BERALI drill driver',
                price: 5990,
                imageUrl:
                    'https://ir.ozone.ru/s3/multimedia-1-d/wc1000/10025324581.jpg',
              ),
            ),
            _buildToolCard(
              Product(
                id: '2',
                name: 'Carpenter hammer',
                price: 590,
                imageUrl:
                    'https://ir.ozone.ru/s3/multimedia-1-v/wc1000/7579604191.jpg',
              ),
            ),
            _buildToolCard(
              Product(
                id: '3',
                name: 'Tool box',
                price: 2580,
                imageUrl:
                    'https://ir.ozone.ru/s3/multimedia-1-d/wc1000/9381265213.jpg',
              ),
            ),
            _buildToolCard(
              Product(
                id: '4',
                name: 'Adjustable wrench',
                price: 790,
                imageUrl:
                    'https://ir.ozone.ru/s3/multimedia-1-k/wc1000/8014044728.jpg',
              ),
            ),
          ],
        ),
      ],
    ).animate().fadeIn(delay: 800.ms);
  }

  Widget _buildToolCard(Product product) {
    return Container(
      decoration: BoxDecoration(
        color: _isDark ? _darkCard.withOpacity(0.94) : context.cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: _isDark ? Colors.white.withOpacity(0.1) : context.dividerColor,
        ),
        boxShadow: _isDark
            ? [
                BoxShadow(
                  color: Colors.black.withOpacity(0.18),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ]
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.network(
                    product.imageUrl,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: _isDark ? _darkCardSoft : Colors.grey[100],
                      child: const Icon(
                        Icons.image_not_supported_outlined,
                        color: Colors.black12,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: _isDark ? _darkTextPrimary : context.textColor,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      MoneyFormat.format(
                        product.price,
                        context.watch<AppSettings>().currency,
                        context.watch<AppSettings>().locale.languageCode,
                      ),
                      style: GoogleFonts.inter(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: context.textColor,
                      ),
                    ),
                    InkWell(
                      onTap: () => cartManager.addItem(product),
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: Color(0xFF4CAF50),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.add,
                          size: 20,
                          color: context.cardColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSupportBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _isDark ? const Color(0xFF14291C) : const Color(0xFFE8F5E9),
        borderRadius: BorderRadius.circular(24),
        boxShadow: _isDark
            ? [
                BoxShadow(
                  color: const Color(0xFF28A745).withOpacity(0.2),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ]
            : null,
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: _isDark ? _darkCardSoft : context.cardColor,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(Icons.phone_in_talk_outlined, color: Color(0xFF4CAF50)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tr(
                    context,
                    ru: 'Нужна помощь?',
                    en: 'Need help?',
                    tg: 'Кумак лозим аст?',
                  ),
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: _isDark ? _darkTextPrimary : context.textColor,
                  ),
                ),
                Text(
                  tr(
                    context,
                    ru: 'Поддержка работает 24/7',
                    en: 'Support works 24/7',
                    tg: 'Дастгирӣ 24/7 кор мекунад',
                  ),
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: _isDark ? _darkTextMuted : context.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              backgroundColor: context.cardColor,
              foregroundColor: Color(0xFF4CAF50),
              elevation: 0,
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              tr(context, ru: 'Позвонить', en: 'Call', tg: 'Занг задан'),
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 900.ms);
  }
}

// --- Services Screen ---
class ServicesScreen extends StatefulWidget {
  const ServicesScreen({super.key});

  @override
  State<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends State<ServicesScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          const SizedBox(height: 16),
          Center(
            child: Text(
              context.l10n.navServices,
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: context.textColor,
              ),
            ),
          ),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: _buildSearchBar(),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: _searchQuery.isEmpty
                ? SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildHeroBanner(),
                        const SizedBox(height: 32),
                        Text(
                          context.l10n.svcCats,
                          style: GoogleFonts.inter(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: context.textColor,
                          ),
                        ),
                        const SizedBox(height: 20),
                        _buildCategoryGrid(),
                        const SizedBox(height: 32),
                        Text(
                          context.l10n.svcTrust,
                          style: GoogleFonts.inter(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: context.textColor,
                          ),
                        ),
                        const SizedBox(height: 20),
                        _buildTrustSection(),
                        const SizedBox(height: 100),
                      ],
                    ),
                  )
                : _buildSearchResults(),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      height: 60,
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Icon(Icons.search_rounded, color: context.textSecondary, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _searchQuery = value),
              style: GoogleFonts.inter(color: context.textColor, fontSize: 16),
              decoration: InputDecoration(
                hintText: tr(
                  context,
                  ru: 'Поиск услуги или категории',
                  en: 'Search service or category',
                  tg: 'Ҷустуҷӯи хизмат ё категория',
                ),
                hintStyle: GoogleFonts.inter(
                  color: context.textSecondary.withOpacity(0.6),
                  fontSize: 16,
                ),
                filled: false,
                fillColor: Colors.transparent,
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          if (_searchQuery.isNotEmpty)
            IconButton(
              icon: Icon(
                Icons.close_rounded,
                color: context.textSecondary,
                size: 20,
              ),
              onPressed: () {
                _searchController.clear();
                setState(() => _searchQuery = '');
              },
            ),
        ],
      ),
    ).animate().fadeIn().slideY(begin: 0.1, end: 0);
  }

  Widget _buildSearchResults() {
    final List<dynamic> results = [];
    final query = _searchQuery.toLowerCase();

    for (var category in AppData.categories) {
      // Check category name
      if (context.l10n
          .categoryTitle(category.categoryKey)
          .toLowerCase()
          .contains(query)) {
        results.add(category);
      }
      // Check services in category
      for (var service in category.services) {
        if (context.l10n
            .serviceTitle(service.serviceKey)
            .toLowerCase()
            .contains(query)) {
          results.add({'service': service, 'category': category});
        }
      }
    }

    if (results.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off_rounded,
              size: 80,
              color: context.textSecondary.withOpacity(0.2),
            ),
            const SizedBox(height: 24),
            Text(
              tr(
                context,
                ru: 'Ничего не найдено',
                en: 'Nothing found',
                tg: 'Чизе ёфт нашуд',
              ),
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: context.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              tr(
                context,
                ru: 'Попробуйте другой запрос',
                en: 'Try another query',
                tg: 'Дархости дигарро санҷед',
              ),
              style: GoogleFonts.inter(
                fontSize: 14,
                color: context.textSecondary.withOpacity(0.6),
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      itemCount: results.length,
      itemBuilder: (context, index) {
        final result = results[index];
        if (result is ServiceCategory) {
          return _buildCategorySearchResult(result);
        } else {
          return _buildServiceSearchResult(
            result['service'],
            result['category'],
          );
        }
      },
    );
  }

  Widget _buildCategorySearchResult(ServiceCategory category) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => CategoryDetailScreen(category: category),
          ),
        ),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: context.cardColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: context.dividerColor.withOpacity(0.5)),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: category.bgColor,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(category.icon, color: category.iconColor, size: 22),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.categoryTitle(category.categoryKey),
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: context.textColor,
                      ),
                    ),
                    Text(
                      '${tr(context, ru: 'Категория', en: 'Category', tg: 'Категория')} · ${category.services.length} ${tr(context, ru: 'услуг', en: 'services', tg: 'хизмат')}',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        color: context.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 14,
                color: context.textSecondary.withOpacity(0.3),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildServiceSearchResult(
    PriceServiceItem service,
    ServiceCategory category,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => CategoryDetailScreen(category: category),
          ),
        ),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: context.cardColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: context.dividerColor.withOpacity(0.5)),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: category.bgColor.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  category.icon,
                  color: category.iconColor.withOpacity(0.7),
                  size: 20,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.serviceTitle(service.serviceKey),
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: context.textColor,
                      ),
                    ),
                    Text(
                      context.l10n.serviceInCategory(
                        context.l10n.categoryTitle(category.categoryKey),
                      ),
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        color: context.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '${tr(context, ru: 'от', en: 'from', tg: 'аз')} ${MoneyFormat.format(service.priceMin, context.watch<AppSettings>().currency, context.watch<AppSettings>().locale.languageCode)}/${unitLabel(context, service.unit)}',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF28a745),
                ),
              ),
              const SizedBox(width: 12),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 14,
                color: context.textSecondary.withOpacity(0.3),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeroBanner() {
    return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: const Color(0xFF28a745),
            borderRadius: BorderRadius.circular(32),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tr(
                  context,
                  ru: 'Любая работа по дому',
                  en: 'Any work around the house',
                  tg: 'Ҳар гуна кори хона',
                ),
                style: GoogleFonts.inter(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                tr(
                  context,
                  ru: 'Выберите категорию — мы подберём проверенного мастера с гарантией качества.',
                  en: 'Choose a category and we will find a verified master with quality assurance.',
                  tg: 'Категорияро интихоб кунед — мо барои шумо устои санҷидашударо бо кафолати сифат пайдо мекунем.',
                ),
                style: GoogleFonts.inter(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: 15,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 24),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildBannerTag(
                      tr(context, ru: 'Быстро', en: 'Fast', tg: 'Зуд'),
                    ),
                    const SizedBox(width: 10),
                    _buildBannerTag(
                      tr(
                        context,
                        ru: 'Надёжно',
                        en: 'Reliable',
                        tg: 'Боэътимод',
                      ),
                    ),
                    const SizedBox(width: 10),
                    _buildBannerTag(
                      tr(
                        context,
                        ru: 'Честные цены',
                        en: 'Fair prices',
                        tg: 'Нархҳои одилона',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        )
        .animate()
        .fadeIn(delay: 200.ms)
        .scale(begin: const Offset(0.95, 0.95), end: const Offset(1, 1));
  }

  Widget _buildBannerTag(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        label,
        style: GoogleFonts.inter(
          color: Colors.white,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildCategoryGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: 0.95,
      ),
      itemCount: AppData.categories.length,
      itemBuilder: (context, index) {
        final category = AppData.categories[index];
        return _buildCategoryCard(category);
      },
    ).animate().fadeIn(delay: 400.ms);
  }

  Widget _buildCategoryCard(ServiceCategory category) {
    return InkWell(
      onTap: () {
        Navigator.of(context).push(
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                CategoryDetailScreen(category: category),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
                  return SlideTransition(
                    position: animation.drive(
                      Tween(
                        begin: const Offset(1, 0),
                        end: Offset.zero,
                      ).chain(CurveTween(curve: Curves.easeOutCubic)),
                    ),
                    child: child,
                  );
                },
            transitionDuration: const Duration(milliseconds: 400),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: context.cardColor,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: context.dividerColor.withOpacity(0.5)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: category.bgColor,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(category.icon, color: category.iconColor, size: 28),
            ),
            const Spacer(),
            Text(
              context.l10n.categoryTitle(category.categoryKey),
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: context.textColor,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${category.services.length} ${tr(context, ru: 'услуг', en: 'services', tg: 'хизмат')}',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: context.textSecondary,
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 14,
                  color: context.textSecondary.withOpacity(0.5),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTrustSection() {
    return Container(
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: context.dividerColor.withOpacity(0.5)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildTrustItem(
            'Гарантия на все работы',
            'Бесплатное переделывание при браке',
          ),
          _buildTrustDivider(),
          _buildTrustItem(
            'Проверенные мастера',
            'Документы и опыт подтверждены',
          ),
          _buildTrustDivider(),
          _buildTrustItem('Прозрачные цены', 'Никаких скрытых доплат'),
          _buildTrustDivider(),
          _buildTrustItem('Поддержка 24/7', 'Решим любой вопрос'),
        ],
      ),
    ).animate().fadeIn(delay: 600.ms);
  }

  Widget _buildTrustItem(String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Icon(Icons.check_rounded, color: Color(0xFF28a745), size: 24),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: context.textColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: context.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTrustDivider() => Divider(
    height: 1,
    color: context.dividerColor,
    indent: 64,
    endIndent: 24,
  );
}

// --- Category Detail Screen ---
class _ServiceItemWidget extends StatefulWidget {
  final PriceServiceItem service;
  final String categoryName;
  const _ServiceItemWidget({required this.service, required this.categoryName});

  @override
  State<_ServiceItemWidget> createState() => _ServiceItemWidgetState();
}

class _ServiceItemWidgetState extends State<_ServiceItemWidget> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppSettings>();
    final priceLine = MoneyFormat.formatRange(
      widget.service.priceMin,
      widget.service.priceMax,
      app.currency,
      app.locale.languageCode,
    );
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) =>
                MastersNearbyScreen(initialFilter: widget.categoryName),
          ),
        );
      },
      child: MouseRegion(
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            color: _isHovered
                ? context.dividerColor.withOpacity(0.08)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  transform: Matrix4.identity()..scale(_isHovered ? 1.2 : 1.0),
                  child: const Icon(
                    Icons.check_rounded,
                    color: Color(0xFF28a745),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.l10n.serviceTitle(widget.service.serviceKey),
                        style: GoogleFonts.inter(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: context.textColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        context.l10n.freeTripVisit,
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          color: context.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${tr(context, ru: 'от', en: 'from', tg: 'аз')} $priceLine',
                      style: GoogleFonts.inter(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF28a745),
                      ),
                    ),
                    if (widget.service.unit != 'шт')
                      Text(
                        '${tr(context, ru: 'за', en: 'per', tg: 'барои')} ${unitLabel(context, widget.service.unit)}',
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          color: context.textSecondary,
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 12),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  transform: Matrix4.translationValues(
                    _isHovered ? 5 : 0,
                    0,
                    0,
                  ),
                  child: Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 14,
                    color: _isHovered
                        ? const Color(0xFF28a745)
                        : context.textSecondary.withOpacity(0.3),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class CategoryDetailScreen extends StatelessWidget {
  final ServiceCategory category;

  const CategoryDetailScreen({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bgColor,
      appBar: AppBar(
        backgroundColor: context.cardColor,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: context.textColor,
            size: 20,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          context.l10n.categoryTitle(category.categoryKey),
          style: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: context.textColor,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeaderCard(context),
            const SizedBox(height: 32),
            Text(
              tr(
                context,
                ru: 'Выберите услугу',
                en: 'Choose a service',
                tg: 'Хизматро интихоб кунед',
              ),
              style: GoogleFonts.inter(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: context.textColor,
              ),
            ),
            const SizedBox(height: 20),
            _buildServiceList(context),
            const SizedBox(height: 32),
            _buildEmptyStateBanner(context),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: category.bgColor,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(category.icon, color: category.iconColor, size: 32),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.categoryTitle(category.categoryKey),
                  style: GoogleFonts.inter(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: context.textColor,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  '${category.services.length} ${tr(context, ru: 'популярных услуг', en: 'popular services', tg: 'хизматҳои маъмул')}',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: context.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn().slideY(begin: 0.1, end: 0);
  }

  Widget _buildServiceList(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: category.services.asMap().entries.map((entry) {
          int idx = entry.key;
          var service = entry.value;
          return Column(
            children: [
              _ServiceItemWidget(
                service: service,
                categoryName: context.l10n.categoryTitle(category.categoryKey),
              ),
              if (idx < category.services.length - 1)
                Divider(
                  height: 1,
                  color: context.dividerColor.withOpacity(0.5),
                  indent: 64,
                  endIndent: 20,
                ),
            ],
          );
        }).toList(),
      ),
    ).animate().fadeIn(delay: 200.ms);
  }

  Widget _buildEmptyStateBanner(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F5E9),
        borderRadius: BorderRadius.circular(32),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            tr(
              context,
              ru: 'Не нашли нужную услугу?',
              en: 'Didn’t find the service you need?',
              tg: 'Хизмати лозимаро наёфтед?',
            ),
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: context.textColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            tr(
              context,
              ru: 'Опишите задачу, и мастер предложит цену.',
              en: 'Describe the task and the master will offer a price.',
              tg: 'Вазифаро тавсиф кунед, усто нарх пешниҳод мекунад.',
            ),
            style: GoogleFonts.inter(
              fontSize: 14,
              color: context.textSecondary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF28a745),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 0,
            ),
            child: Text(
              'Describe the task',
              style: GoogleFonts.inter(
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 400.ms);
  }
}

// --- Chats Screen ---
class ChatsScreen extends StatefulWidget {
  const ChatsScreen({super.key});

  @override
  State<ChatsScreen> createState() => _ChatsScreenState();
}

class _ChatsScreenState extends State<ChatsScreen> {
  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: ChatStorage.notifier,
      builder: (context, _, __) {
        final chats = ChatStorage.getChats().where((c) {
          // If logged in user is a master, show only chats where they are the master
          final master = UserStorage.findMasterByPhone(GlobalState.userPhone);
          if (master != null) {
            return c.masterPhone == GlobalState.userPhone;
          }
          // Otherwise show all (client mode)
          return true;
        }).toList();

        return SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 16),
              Center(
                child: Text(
                  context.l10n.navChats,
                  style: GoogleFonts.inter(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: context.textColor,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  height: 56,
                  decoration: BoxDecoration(
                    color: context.surfaceColor,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Icon(Icons.search_rounded, color: context.textSecondary),
                      const SizedBox(width: 12),
                      Text(
                        'Search',
                        style: GoogleFonts.inter(
                          color: context.textSecondary,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: chats.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                color: context.dividerColor.withOpacity(0.05),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.chat_bubble_outline_rounded,
                                size: 64,
                                color: context.hintColor.withOpacity(0.5),
                              ),
                            ),
                            const SizedBox(height: 24),
                            Text(
                              'You have no chats yet',
                              style: GoogleFonts.inter(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: context.textColor,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 40,
                              ),
                              child: Text(
                                'Choose a master and start chatting to discuss the order details.',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.inter(
                                  fontSize: 14,
                                  color: context.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: chats.length,
                        itemBuilder: (context, index) =>
                            _buildChatItem(context, chats[index]),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildChatItem(BuildContext context, ChatData chat) {
    final bool isMasterView = chat.masterPhone == GlobalState.userPhone;
    final String displayName = isMasterView
        ? (chat.clientName ?? context.l10n.userLabel)
        : chat.masterName;
    final String displayImage = isMasterView
        ? 'https://i.pravatar.cc/150?u=${(chat.clientName ?? "Client").hashCode}'
        : chat.masterImage;

    final int unreadCount = isMasterView
        ? chat.unreadCountMaster
        : chat.unreadCountClient;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => ChatDetailScreen(
              chatId: chat.id,
              masterPhone: chat.masterPhone,
              name: displayName,
              imageUrl: displayImage,
              isOnline: chat.isOnline,
              initialMessages: const [],
              orderStatus: chat.orderStatus,
              serviceName: chat.serviceName,
              servicePrice: chat.servicePrice,
              bookingDate: chat.bookingDate,
              bookingTime: chat.bookingTime,
              clientName: chat.clientName,
              isMaster: isMasterView,
            ),
          ),
        ),
        child: Row(
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: Image.network(
                    displayImage,
                    width: 56,
                    height: 56,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      width: 56,
                      height: 56,
                      color: const Color(0xFFE8F5E9),
                      child: const Icon(Icons.person, color: Color(0xFF4CAF50)),
                    ),
                  ),
                ),
                if (chat.isOnline)
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: const Color(0xFF4CAF50),
                        shape: BoxShape.circle,
                        border: Border.all(color: context.cardColor, width: 2),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    displayName,
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: context.textColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    chat.lastMessage,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: context.textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  chat.time,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: context.textSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                if (unreadCount > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 3,
                    ),
                    decoration: const BoxDecoration(
                      color: Color(0xFF27AE60),
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '$unreadCount',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  )
                else if (chat.orderStatus == 'moderation')
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF8E1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      'Under review',
                      style: TextStyle(
                        color: Color(0xFFF2994A),
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  )
                else if (chat.orderStatus == 'waiting')
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE3F2FD),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      'Waiting for master',
                      style: TextStyle(
                        color: Color(0xFF1976D2),
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 400.ms).slideX(begin: 0.1, end: 0);
  }
}

// --- Chat Data Models ---
class ChatMessage {
  final String text;
  final String time;
  final bool isMine;

  ChatMessage({required this.text, required this.time, required this.isMine});
}

// --- Chat Detail Screen ---
class ChatDetailScreen extends StatefulWidget {
  final String? chatId;
  final String? masterPhone;
  final String name;
  final String imageUrl;
  final bool isOnline;
  final List<ChatMessage> initialMessages;
  final String orderStatus;
  final String? serviceName;
  final String? servicePrice;
  final String? bookingDate;
  final String? bookingTime;
  final String? clientName;
  final bool isMaster;

  const ChatDetailScreen({
    super.key,
    this.chatId,
    this.masterPhone,
    required this.name,
    required this.imageUrl,
    required this.isOnline,
    required this.initialMessages,
    this.orderStatus = 'accepted',
    this.serviceName,
    this.servicePrice,
    this.bookingDate,
    this.bookingTime,
    this.clientName,
    this.isMaster = false,
  });

  @override
  State<ChatDetailScreen> createState() => _ChatDetailScreenState();
}

class _ChatDetailScreenState extends State<ChatDetailScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _resetUnreadCount();
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
  }

  void _resetUnreadCount() {
    if (widget.chatId != null) {
      final chats = ChatStorage.getChats();
      final idx = chats.indexWhere((c) => c.id == widget.chatId);
      if (idx != -1) {
        final updated = widget.isMaster
            ? chats[idx].copyWith(unreadCountMaster: 0)
            : chats[idx].copyWith(unreadCountClient: 0);
        ChatStorage.updateChat(updated);
      }
    }
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  void _sendMessage() {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    final now = TimeOfDay.now();
    final timeStr =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    // Persistence and Notifications
    if (widget.chatId != null) {
      final chats = ChatStorage.getChats();
      final chatIdx = chats.indexWhere((c) => c.id == widget.chatId);
      if (chatIdx != -1) {
        final currentChat = chats[chatIdx];
        final newMsg = ChatMessageData(
          text: text,
          time: timeStr,
          isMine: widget.isMaster, // isMine in storage means "sent by master"
        );

        final updatedChat = currentChat.copyWith(
          lastMessage: text,
          time: timeStr,
          messages: [...currentChat.messages, newMsg],
          unreadCountMaster: widget.isMaster
              ? currentChat.unreadCountMaster
              : currentChat.unreadCountMaster + 1,
          unreadCountClient: widget.isMaster
              ? currentChat.unreadCountClient + 1
              : currentChat.unreadCountClient,
        );
        ChatStorage.updateChat(updatedChat);
      }
    }

    // If client sends message, notify master
    if (!widget.isMaster && widget.masterPhone != null) {
      NotificationStorage.addNotification(
        'SMS to master',
        'Message from client ${widget.clientName ?? ""}: $text',
      );
    }

    _messageController.clear();
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: ChatStorage.notifier,
      builder: (context, _, __) {
        final chats = ChatStorage.getChats();
        final currentChat = chats.firstWhere(
          (c) => c.id == widget.chatId,
          orElse: () => ChatData(
            id: 'temp',
            masterPhone: '',
            masterName: '',
            masterImage: '',
            lastMessage: '',
            time: '',
          ),
        );

        final bool isInputDisabled =
            currentChat.orderStatus == 'moderation' ||
            currentChat.orderStatus == 'waiting' ||
            currentChat.orderStatus == 'rejected';

        final displayStatus = currentChat.orderStatus;
        final persistedMessages = currentChat.messages;

        // Map persistent messages to UI model
        final uiMessages = persistedMessages
            .map(
              (m) => ChatMessage(
                text: m.text,
                time: m.time,
                isMine: widget.isMaster
                    ? m.isMine
                    : !m.isMine, // In UI, isMine means "was sent by ME"
              ),
            )
            .toList();

        return Scaffold(
          backgroundColor: isInputDisabled
              ? const Color(0xFFF1F3F4)
              : const Color(0xFFF4F6F8),
          appBar: AppBar(
            backgroundColor: context.cardColor,
            elevation: 0,
            leadingWidth: 40,
            toolbarHeight: 70,
            leading: IconButton(
              icon: const Icon(
                Icons.arrow_back_ios_new,
                color: Colors.black,
                size: 20,
              ),
              onPressed: () => Navigator.of(context).pop(),
            ),
            title: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: Image.network(
                    widget.imageUrl,
                    width: 44,
                    height: 44,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      width: 44,
                      height: 44,
                      color: const Color(0xFFE8F5E9),
                      child: const Icon(Icons.person, color: Color(0xFF4CAF50)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.name,
                        style: GoogleFonts.inter(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      if (widget.serviceName != null)
                        Text(
                          '${widget.serviceName} · ${widget.servicePrice ?? ""}',
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                    ],
                  ),
                ),
                if (displayStatus == 'moderation')
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF8E1),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFFFECB3)),
                    ),
                    child: Text(
                      'Under review',
                      style: GoogleFonts.inter(
                        color: const Color(0xFFF2994A),
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  )
                else if (displayStatus == 'waiting')
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE3F2FD),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFBBDEFB)),
                    ),
                    child: Text(
                      'Waiting for master',
                      style: GoogleFonts.inter(
                        color: const Color(0xFF1976D2),
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                const SizedBox(width: 8),
                const Icon(
                  Icons.phone_outlined,
                  color: Color(0xFF4CAF50),
                  size: 22,
                ),
              ],
            ),
          ),
          body: isInputDisabled
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 40),
                    child: Text(
                      'The chat will open once the master accepts the order',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        fontSize: 15,
                        color: Colors.grey[500],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                )
              : Column(
                  children: [
                    Expanded(
                      child: ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.all(20),
                        itemCount: uiMessages.length,
                        itemBuilder: (context, index) =>
                            _buildMessageBubble(uiMessages[index]),
                      ),
                    ),
                    if (widget.orderStatus == 'accepted' && widget.isMaster)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        child: ElevatedButton(
                          onPressed: () {
                            final updated = currentChat.copyWith(
                              orderStatus: 'completed',
                            );
                            ChatStorage.updateChat(updated);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Work completed!')),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF009688),
                            foregroundColor: Colors.white,
                            minimumSize: const Size(double.infinity, 50),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 0,
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.check_circle_outline_rounded,
                                size: 20,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Complete job',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    _buildInputBar(),
                  ],
                ),
        );
      },
    );
  }

  Widget _buildMessageBubble(ChatMessage msg) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment: msg.isMine
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Flexible(
            child: Container(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.72,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: msg.isMine ? const Color(0xFF4CAF50) : context.cardColor,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(20),
                  topRight: const Radius.circular(20),
                  bottomLeft: msg.isMine
                      ? const Radius.circular(20)
                      : const Radius.circular(4),
                  bottomRight: msg.isMine
                      ? const Radius.circular(4)
                      : const Radius.circular(20),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: msg.isMine
                    ? CrossAxisAlignment.end
                    : CrossAxisAlignment.start,
                children: [
                  Text(
                    msg.text,
                    style: GoogleFonts.inter(
                      fontSize: 15,
                      color: msg.isMine ? Colors.white : context.textColor,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    msg.time,
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      color: msg.isMine
                          ? Colors.white.withOpacity(0.75)
                          : context.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 200.ms).slideY(begin: 0.1, end: 0);
  }

  Widget _buildInputBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: context.cardColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: const Color(0xFFF1F3F4),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.add_rounded,
                color: Color(0xFF555555),
                size: 24,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Container(
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F3F4),
                  borderRadius: BorderRadius.circular(24),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _messageController,
                        style: GoogleFonts.inter(
                          fontSize: 15,
                          color: context.textColor,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Сообщение',
                          hintStyle: GoogleFonts.inter(
                            fontSize: 15,
                            color: context.textSecondary.withOpacity(0.6),
                          ),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.zero,
                          isCollapsed: true,
                        ),
                        textCapitalization: TextCapitalization.sentences,
                        onSubmitted: (_) => _sendMessage(),
                      ),
                    ),
                    const Icon(
                      Icons.sentiment_satisfied_alt_rounded,
                      color: Color(0xFF888888),
                      size: 22,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            GestureDetector(
              onTap: _sendMessage,
              child: Container(
                width: 46,
                height: 46,
                decoration: const BoxDecoration(
                  color: Color(0xFF4CAF50),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.send_rounded,
                  color: Colors.white,
                  size: 22,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- Profile Screen ---
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    cartManager.addListener(_rebuild);
  }

  @override
  void dispose() {
    cartManager.removeListener(_rebuild);
    super.dispose();
  }

  void _rebuild() => setState(() {});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          _buildLocalizedProfileHeader(context, currentUser),
          const SizedBox(height: 55),
          Text(
            localizedCurrentDisplayName(context),
            style: GoogleFonts.inter(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: context.textColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '+992 ${GlobalState.userPhone}',
            style: GoogleFonts.inter(
              fontSize: 14,
              color: context.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 32),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                Expanded(
                  child: ValueListenableBuilder<List<Order>>(
                    valueListenable: GlobalState.ordersNotifier,
                    builder: (context, orders, _) {
                      return _buildStatCard(
                        context.l10n.profOrders,
                        '${orders.length}',
                        Icons.assignment_outlined,
                        const Color(0xFF2196F3),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const OrdersScreen(),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ValueListenableBuilder<Set<String>>(
                    valueListenable: GlobalState.favoritesNotifier,
                    builder: (context, favorites, _) {
                      return _buildStatCard(
                        context.l10n.profFav,
                        '${favorites.length}',
                        Icons.favorite_border,
                        const Color(0xFFE91E63),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const FavoritesScreen(),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Builder(
                    builder: (context) {
                      final orders = ChatStorage.getChats();
                      int spent = 0;
                      for (final o in orders) {
                        if (o.isProductOrder &&
                            (o.orderStatus == 'accepted' ||
                                o.orderStatus == 'completed')) {
                          spent += int.tryParse(o.servicePrice ?? '0') ?? 0;
                        }
                      }
                      return _buildStatCard(
                        context.l10n.profSpent,
                        '${spent} с.',
                        Icons.account_balance_wallet_outlined,
                        const Color(0xFF4CAF50),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const PaymentsScreen(),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _buildMasterCabinetCard(),
          _buildAdminCabinetCard(),
          _buildSuperAdminCabinetCard(),
          const SizedBox(height: 24),
          _buildLocalizedProfileGrid(currentUser),
          const SizedBox(height: 24),
          ValueListenableBuilder<bool>(
            valueListenable: masterApplicationSent,
            builder: (context, sent, _) {
              if (!sent) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 24),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFFF8E1), Color(0xFFFFF3CD)],
                    ),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: const Color(0xFFFFD54F),
                      width: 1.5,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFF9800).withOpacity(0.15),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.hourglass_top_rounded,
                          color: Color(0xFFFF9800),
                          size: 26,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Ваш запрос в процессе',
                              style: GoogleFonts.inter(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: const Color(0xFF795548),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Мы рассматриваем вашу заявку на становление мастером. Ответ придёт в течение 24 часов.',
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                color: const Color(0xFF795548),
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ).animate().fadeIn(duration: 400.ms).slideY(begin: -0.1, end: 0),
              );
            },
          ),
          _buildLocalizedSettingsList(context),
          const SizedBox(height: 32),
          _buildLogoutButton(),
          const SizedBox(height: 16),
          _buildVersionFooter(),
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  Widget _buildStatCard(
    String label,
    String value,
    IconData icon,
    Color color, {
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        decoration: BoxDecoration(
          color: context.dividerColor.withOpacity(0.04),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          children: [
            Text(
              value,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: context.textColor,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 12,
                color: context.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMasterCabinetCard() {
    // РџСЂРѕвРµСЂСЏРµРј, СЏвР»СЏРµС‚СЃСЏ Р»Рё С‚РµРєСѓС‰РёР№ РїРѕР»СЊР·РѕвР°С‚РµР»СЊ РјР°СЃС‚РµСЂРѕРј
    final isMaster =
        UserStorage.findMasterByPhone(GlobalState.userPhone) != null;
    if (!isMaster) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: InkWell(
        onTap: () {
          final master = UserStorage.findMasterByPhone(GlobalState.userPhone);
          if (master != null) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => MasterCabinetScreen(master: master),
              ),
            );
          }
        },
        borderRadius: BorderRadius.circular(24),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: context.cardColor,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: context.dividerColor.withOpacity(0.3)),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF27AE60),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.work_outline_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Мой кабинет мастера',
                      style: GoogleFonts.inter(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF27AE60),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Заказы и доход',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: const Color(0xFF27AE60).withOpacity(0.7),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: const Color(0xFF27AE60).withOpacity(0.4),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAdminCabinetCard() {
    final admin = AdminStorage.findByLogin(GlobalState.userPhone);
    if (admin == null || admin.role != 'admin') return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(left: 24, right: 24, bottom: 20),
      child: InkWell(
        onTap: () {
          if (admin != null) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => AdminCabinetScreen(admin: admin),
              ),
            );
          }
        },
        borderRadius: BorderRadius.circular(24),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(
              0xFF27AE60,
            ), // Р—РµР»РµРЅС‹Р№ РєР°Рє РЅР° С„РѕС‚Рѕ
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF27AE60).withOpacity(0.3),
                blurRadius: 15,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.verified_user_outlined,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Панель администратора',
                      style: GoogleFonts.inter(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Заявки и заказы',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: Colors.white.withOpacity(0.8),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: Colors.white,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSuperAdminCabinetCard() {
    final admin = AdminStorage.findByLogin(GlobalState.userPhone);
    if (admin == null || admin.role != 'super_admin')
      return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(left: 24, right: 24, bottom: 20),
      child: InkWell(
        onTap: () {
          if (admin != null) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => SuperAdminCabinetScreen(admin: admin),
              ),
            );
          }
        },
        borderRadius: BorderRadius.circular(24),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                Color(0xFFF2994A),
                Color(0xFFEB5757),
              ], // РћСЂР°РЅР¶РµвРѕ-РєСЂР°СЃРЅС‹Р№ РіСЂР°РґРёРµРЅС‚
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFF2994A).withOpacity(0.3),
                blurRadius: 15,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.workspace_premium_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Панель супер-админа',
                      style: GoogleFonts.inter(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Полный обзор платформы',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: Colors.white.withOpacity(0.8),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: Colors.white,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileHeader(BuildContext context, UserProfile user) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: double.infinity,
          height: 200,
          padding: const EdgeInsets.only(top: 60, left: 24, right: 24),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF4CAF50), Color(0xFF2E7D32)],
            ),
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Профиль',
                style: GoogleFonts.inter(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: context.cardColor,
                ),
              ),
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: context.cardColor.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.settings_outlined,
                  color: context.cardColor,
                  size: 22,
                ),
              ),
            ],
          ),
        ),
        Positioned(
          bottom: -45,
          left: 24,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  color: Color(0xFFE8F5E9),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: context.cardColor, width: 4),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    GlobalState.initials,
                    style: GoogleFonts.inter(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF4CAF50),
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: -2,
                right: -2,
                child: Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: Color(0xFF4CAF50),
                    shape: BoxShape.circle,
                    border: Border.all(color: context.cardColor, width: 2.5),
                  ),
                  child: Icon(
                    Icons.edit_rounded,
                    color: context.cardColor,
                    size: 14,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    ).animate().fadeIn().slideY(begin: -0.1, end: 0);
  }

  Widget _buildProfileGrid(UserProfile user) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const CartScreen()),
              ),
              child: _buildGridCard(
                Icons.shopping_bag_outlined,
                'Корзина',
                'Оформить заказ',
                cartManager.itemCount.toString(),
                const Color(0xFF4CAF50),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: InkWell(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const FavoritesScreen(),
                ),
              ),
              child: _buildGridCard(
                Icons.favorite_outline_rounded,
                'Избранное',
                'Мастера и товары',
                GlobalState.favoritesNotifier.value.length.toString(),
                const Color(0xFF4CAF50),
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 400.ms);
  }

  Widget _buildGridCard(
    IconData icon,
    String title,
    String subtitle,
    String badge,
    Color color,
  ) {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: context.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: color, size: 28),
              if (badge != "0")
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    badge,
                    style: TextStyle(
                      color: context.cardColor,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: 24),
          Text(
            title,
            style: GoogleFonts.inter(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: context.textColor,
            ),
          ),
          Text(
            subtitle,
            style: GoogleFonts.inter(
              fontSize: 12,
              color: context.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsList(BuildContext context) {
    final orderHistoryTitle = tr(
      context,
      ru: 'История заказов',
      en: 'Order history',
      tg: 'Таърихи фармоишҳо',
    );
    final paymentMethodsTitle = tr(
      context,
      ru: 'Способы оплаты',
      en: 'Payment methods',
      tg: 'Усулҳои пардохт',
    );
    final myAddressesTitle = tr(
      context,
      ru: 'Мои адреса',
      en: 'My addresses',
      tg: 'Суроғаҳои ман',
    );
    final notificationsTitle = tr(
      context,
      ru: 'Уведомления',
      en: 'Notifications',
      tg: 'Огоҳиҳо',
    );
    final securityTitle = tr(
      context,
      ru: 'Безопасность',
      en: 'Security',
      tg: 'Амният',
    );
    final helpSupportTitle = tr(
      context,
      ru: 'Помощь и поддержка',
      en: 'Help and support',
      tg: 'Кумак ва дастгирӣ',
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        decoration: BoxDecoration(
          color: context.cardColor,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: context.dividerColor),
        ),
        child: Column(
          children: [
            _buildListItem(
              context,
              Icons.history_rounded,
              orderHistoryTitle,
              GlobalState.ordersNotifier.value.length.toString(),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const OrderHistoryScreen(),
                ),
              ),
            ),
            _buildDivider(),
            _buildListItem(
              context,
              Icons.credit_card_rounded,
              paymentMethodsTitle,
              'Visa •• 4521',
            ),
            _buildDivider(),
            _buildListItem(
              context,
              Icons.location_on_outlined,
              myAddressesTitle,
              '3',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const MyAddressesScreen(),
                ),
              ),
            ),
            _buildDivider(),
            _buildListItem(
              context,
              Icons.notifications_none_rounded,
              notificationsTitle,
              '',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const NotificationsScreen(),
                ),
              ),
            ),
            _buildDivider(),
            _buildListItem(
              context,
              Icons.security_rounded,
              securityTitle,
              '',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const SecurityScreen()),
              ),
            ),
            _buildDivider(),
            _buildListItem(
              context,
              Icons.settings_outlined,
              context.l10n.settings,
              '',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              ),
            ),
            _buildDivider(),
            _buildListItem(
              context,
              Icons.help_outline_rounded,
              helpSupportTitle,
              '',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const HelpSupportScreen(),
                ),
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: 500.ms);
  }

  Widget _buildListItem(
    BuildContext context,
    IconData icon,
    String title,
    String trailingText, {
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap:
          onTap ??
          () {
            if (icon == Icons.history_rounded) {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const OrderHistoryScreen(),
                ),
              );
            } else if (icon == Icons.credit_card_rounded) {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const PaymentMethodsScreen(),
                ),
              );
            } else if (icon == Icons.location_on_outlined) {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const MyAddressesScreen(),
                ),
              );
            } else if (icon == Icons.notifications_none_rounded) {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const NotificationsScreen(),
                ),
              );
            } else if (icon == Icons.security_rounded) {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const SecurityScreen()),
              );
            } else if (icon == Icons.settings_outlined) {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              );
            } else if (icon == Icons.help_outline_rounded) {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const HelpSupportScreen(),
                ),
              );
            }
          },
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: context.surfaceColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 20, color: context.textSecondary),
            ),
            const SizedBox(width: 16),
            Text(
              title,
              style: GoogleFonts.inter(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: context.textColor,
              ),
            ),
            const Spacer(),
            if (trailingText.isNotEmpty)
              Text(
                trailingText,
                style: GoogleFonts.inter(
                  fontSize: 13,
                  color: context.textSecondary,
                ),
              ),
            const SizedBox(width: 8),
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 14,
              color: context.textSecondary,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLocalizedProfileHeader(BuildContext context, UserProfile user) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: double.infinity,
          height: 200,
          padding: const EdgeInsets.only(top: 60, left: 24, right: 24),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF4CAF50), Color(0xFF2E7D32)],
            ),
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tr(context, ru: 'Профиль', en: 'Profile', tg: 'Профил'),
                style: GoogleFonts.inter(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: context.cardColor,
                ),
              ),
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: context.cardColor.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.settings_outlined,
                  color: context.cardColor,
                  size: 22,
                ),
              ),
            ],
          ),
        ),
        Positioned(
          bottom: -45,
          left: 24,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5E9),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: context.cardColor, width: 4),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    GlobalState.initials,
                    style: GoogleFonts.inter(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF4CAF50),
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: -2,
                right: -2,
                child: Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: const Color(0xFF4CAF50),
                    shape: BoxShape.circle,
                    border: Border.all(color: context.cardColor, width: 2.5),
                  ),
                  child: Icon(
                    Icons.edit_rounded,
                    color: context.cardColor,
                    size: 14,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    ).animate().fadeIn().slideY(begin: -0.1, end: 0);
  }

  Widget _buildLocalizedProfileGrid(UserProfile user) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const CartScreen()),
              ),
              child: _buildGridCard(
                Icons.shopping_bag_outlined,
                tr(context, ru: 'Корзина', en: 'Cart', tg: 'Сабад'),
                tr(
                  context,
                  ru: 'Оформить заказ',
                  en: 'Place order',
                  tg: 'Фармоиш додан',
                ),
                cartManager.itemCount.toString(),
                const Color(0xFF4CAF50),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: InkWell(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const FavoritesScreen(),
                ),
              ),
              child: _buildGridCard(
                Icons.favorite_outline_rounded,
                tr(
                  context,
                  ru: 'Избранное',
                  en: 'Favorites',
                  tg: 'Баргузидаҳо',
                ),
                tr(
                  context,
                  ru: 'Мастера и товары',
                  en: 'Masters and products',
                  tg: 'Устоҳо ва молҳо',
                ),
                GlobalState.favoritesNotifier.value.length.toString(),
                const Color(0xFF4CAF50),
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 400.ms);
  }

  Widget _buildLocalizedSettingsList(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        decoration: BoxDecoration(
          color: context.cardColor,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: context.dividerColor),
        ),
        child: Column(
          children: [
            _buildLocalizedListItem(
              context,
              Icons.history_rounded,
              tr(
                context,
                ru: 'История заказов',
                en: 'Order history',
                tg: 'Таърихи фармоишҳо',
              ),
              GlobalState.ordersNotifier.value.length.toString(),
              () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const OrderHistoryScreen(),
                ),
              ),
            ),
            _buildDivider(),
            _buildLocalizedListItem(
              context,
              Icons.credit_card_rounded,
              tr(
                context,
                ru: 'Способы оплаты',
                en: 'Payment methods',
                tg: 'Усулҳои пардохт',
              ),
              'Visa •• 4521',
              () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const PaymentMethodsScreen(),
                ),
              ),
            ),
            _buildDivider(),
            _buildLocalizedListItem(
              context,
              Icons.location_on_outlined,
              tr(
                context,
                ru: 'Мои адреса',
                en: 'My addresses',
                tg: 'Суроғаҳои ман',
              ),
              '3',
              () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const MyAddressesScreen(),
                ),
              ),
            ),
            _buildDivider(),
            _buildLocalizedListItem(
              context,
              Icons.notifications_none_rounded,
              tr(
                context,
                ru: 'Уведомления',
                en: 'Notifications',
                tg: 'Огоҳиҳо',
              ),
              '',
              () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const NotificationsScreen(),
                ),
              ),
            ),
            _buildDivider(),
            _buildLocalizedListItem(
              context,
              Icons.security_rounded,
              tr(context, ru: 'Безопасность', en: 'Security', tg: 'Амният'),
              '',
              () => Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const SecurityScreen()),
              ),
            ),
            _buildDivider(),
            _buildLocalizedListItem(
              context,
              Icons.settings_outlined,
              context.l10n.settings,
              '',
              () => Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              ),
            ),
            _buildDivider(),
            _buildLocalizedListItem(
              context,
              Icons.help_outline_rounded,
              tr(
                context,
                ru: 'Помощь и поддержка',
                en: 'Help and support',
                tg: 'Кӯмак ва дастгирӣ',
              ),
              '',
              () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const HelpSupportScreen(),
                ),
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: 500.ms);
  }

  Widget _buildLocalizedListItem(
    BuildContext context,
    IconData icon,
    String title,
    String trailingText,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: context.surfaceColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 20, color: context.textSecondary),
            ),
            const SizedBox(width: 16),
            Text(
              title,
              style: GoogleFonts.inter(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: context.textColor,
              ),
            ),
            const Spacer(),
            if (trailingText.isNotEmpty)
              Text(
                trailingText,
                style: GoogleFonts.inter(
                  fontSize: 13,
                  color: context.textSecondary,
                ),
              ),
            const SizedBox(width: 8),
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 14,
              color: context.textSecondary,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider() => Divider(
    height: 1,
    color: context.dividerColor,
    indent: 70,
    endIndent: 20,
  );

  Widget _buildLogoutButton() {
    return Center(
      child: TextButton.icon(
        onPressed: () {
          showDialog(
            context: context,
            builder: (ctx) => AlertDialog(
              title: Text(
                tr(
                  context,
                  ru: 'Выйти из аккаунта?',
                  en: 'Sign out?',
                  tg: 'Аз аккаунт бароед?',
                ),
                style: GoogleFonts.inter(fontWeight: FontWeight.bold),
              ),
              content: Text(
                tr(
                  context,
                  ru: 'Вы уверены, что хотите выйти?',
                  en: 'Are you sure you want to sign out?',
                  tg: 'Шумо мутмаин ҳастед, ки мехоҳед бароед?',
                ),
                style: GoogleFonts.inter(),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: Text(
                    tr(context, ru: 'Отмена', en: 'Cancel', tg: 'Бекор кардан'),
                    style: GoogleFonts.inter(),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    GlobalState.clearSession();
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                      (route) => false,
                    );
                  },
                  child: Text(
                    tr(context, ru: 'Выйти', en: 'Sign out', tg: 'Баромадан'),
                    style: GoogleFonts.inter(
                      color: Colors.redAccent,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
        icon: const Icon(
          Icons.logout_rounded,
          color: Colors.redAccent,
          size: 20,
        ),
        label: Text(
          tr(context, ru: 'Выйти', en: 'Sign out', tg: 'Баромадан'),
          style: GoogleFonts.inter(
            color: Colors.redAccent,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          backgroundColor: context.cardColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: Colors.redAccent.withOpacity(0.3)),
          ),
        ),
      ),
    ).animate().fadeIn(delay: 600.ms);
  }

  Widget _buildVersionFooter() {
    return Center(
      child: Text(
        'Master Chas - v1.0.0',
        style: GoogleFonts.inter(fontSize: 12, color: context.textSecondary),
      ),
    );
  }
}

// --- Become Master Screen ---
class BecomeMasterScreen extends StatefulWidget {
  const BecomeMasterScreen({super.key});

  @override
  State<BecomeMasterScreen> createState() => _BecomeMasterScreenState();
}

class _BecomeMasterScreenState extends State<BecomeMasterScreen> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _cityController = TextEditingController(text: 'Dushanbe');
  final _expController = TextEditingController();
  final _aboutController = TextEditingController();
  String _specialty = 'Electrician';
  bool _isLoading = false;

  final List<String> _specialties = [
    'Electrician',
    'Plumber',
    'Finishing specialist',
    'Carpenter',
    'Furniture assembler',
    'Painter',
    'Cleaner',
    'Other',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _cityController.dispose();
    _expController.dispose();
    _aboutController.dispose();
    super.dispose();
  }

  void _submit() async {
    if (_nameController.text.trim().isEmpty ||
        _phoneController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            tr(
              context,
              ru: 'Заполните обязательные поля: имя и телефон',
              en: 'Fill in the required fields: name and phone',
              tg: 'Майдонҳои ҳатмиро пур кунед: ном ва телефон',
            ),
          ),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 1500));
    masterApplicationSent.value = true;
    if (mounted) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            tr(
              context,
              ru: 'Заявка успешно отправлена! Ответ придёт в течение 24 часов.',
              en: 'Application sent successfully! You will receive a reply within 24 hours.',
              tg: 'Дархост бомуваффақият фиристода шуд! Ҷавоб дар давоми 24 соат мерасад.',
            ),
          ),
          backgroundColor: const Color(0xFF4CAF50),
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bgColor,
      appBar: AppBar(
        backgroundColor: context.cardColor,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new,
            size: 20,
            color: context.textColor,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          tr(
            context,
            ru: 'Стать мастером',
            en: 'Become a master',
            tg: 'Усто шавед',
          ),
          style: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: context.textColor,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // --- Hero Banner ---
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF43A047), Color(0xFF2E7D32)],
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          color: Colors.white,
                          size: 14,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          tr(
                            context,
                            ru: 'ЗАРАБАТЫВАЙТЕ БОЛЬШЕ',
                            en: 'EARN MORE',
                            tg: 'БЕШТАР ДАРОМАД ГИРЕД',
                          ),
                          style: GoogleFonts.inter(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    tr(
                      context,
                      ru: 'Принимайте заказы\nрядом с домом',
                      en: 'Accept orders\nnear your home',
                      tg: 'Фармоишҳоро\nназди хона қабул кунед',
                    ),
                    style: GoogleFonts.inter(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    tr(
                      context,
                      ru: 'Средний доход мастера — 80 000 в месяц',
                      en: 'Average master income — 80,000 per month',
                      tg: 'Даромади миёнаи усто — 80 000 дар як моҳ',
                    ),
                    style: GoogleFonts.inter(
                      color: Colors.white.withOpacity(0.85),
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      _buildStat(
                        '184',
                        tr(context, ru: 'Мастеров', en: 'Masters', tg: 'Усто'),
                      ),
                      _buildStatDivider(),
                      _buildStat(
                        '3.2k',
                        tr(
                          context,
                          ru: 'Заказов/мес',
                          en: 'Orders/month',
                          tg: 'Фармоиш/моҳ',
                        ),
                      ),
                      _buildStatDivider(),
                      _buildStat(
                        '4.8★',
                        tr(context, ru: 'Рейтинг', en: 'Rating', tg: 'Рейтинг'),
                      ),
                    ],
                  ),
                ],
              ),
            ).animate().fadeIn().slideY(begin: -0.05, end: 0),
            const SizedBox(height: 20),
            // --- Form ---
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: context.elevatedCardColor,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: context.dividerColor),
                boxShadow: context.softShadow,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tr(
                      context,
                      ru: 'Заявка мастера',
                      en: 'Master application',
                      tg: 'Дархости усто',
                    ),
                    style: GoogleFonts.inter(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: context.textColor,
                    ),
                  ),
                  const SizedBox(height: 20),
                  _buildField(
                    label: tr(
                      context,
                      ru: 'ВАШЕ ИМЯ*',
                      en: 'YOUR NAME*',
                      tg: 'НОМИ ШУМО*',
                    ),
                    icon: Icons.person_outline_rounded,
                    controller: _nameController,
                    hint: tr(
                      context,
                      ru: 'Иван Петров',
                      en: 'John Smith',
                      tg: 'Алишер Каримов',
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildField(
                    label: tr(
                      context,
                      ru: 'ТЕЛЕФОН*',
                      en: 'PHONE*',
                      tg: 'ТЕЛЕФОН*',
                    ),
                    icon: Icons.phone_outlined,
                    controller: _phoneController,
                    hint: '+992 900 000 000',
                    keyboard: TextInputType.phone,
                  ),
                  const SizedBox(height: 16),
                  _buildField(
                    label: tr(context, ru: 'ГОРОД', en: 'CITY', tg: 'ШАҲР'),
                    icon: Icons.location_on_outlined,
                    controller: _cityController,
                    hint: tr(
                      context,
                      ru: 'Душанбе',
                      en: 'Dushanbe',
                      tg: 'Душанбе',
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    tr(
                      context,
                      ru: 'СПЕЦИАЛЬНОСТЬ*',
                      en: 'SPECIALTY*',
                      tg: 'ИХТИСОС*',
                    ),
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: context.textSecondary,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    decoration: BoxDecoration(
                      color: context.cardColor,
                      border: Border.all(color: context.dividerColor),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Row(
                      children: [
                        Icon(
                          Icons.work_outline_rounded,
                          color: context.textSecondary,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _specialty,
                              dropdownColor: context.elevatedCardColor,
                              isExpanded: true,
                              icon: const Icon(
                                Icons.keyboard_arrow_down_rounded,
                                color: Color(0xFF4CAF50),
                              ),
                              style: GoogleFonts.inter(
                                fontSize: 15,
                                color: context.textColor,
                              ),
                              items: _specialties
                                  .map(
                                    (s) => DropdownMenuItem(
                                      value: s,
                                      child: Text(s),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) => setState(() => _specialty = v!),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildField(
                    label: tr(
                      context,
                      ru: 'ОПЫТ',
                      en: 'EXPERIENCE',
                      tg: 'ТАҶРИБА',
                    ),
                    icon: Icons.military_tech_outlined,
                    controller: _expController,
                    hint: tr(context, ru: '5 лет', en: '5 years', tg: '5 сол'),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    tr(
                      context,
                      ru: 'О СЕБЕ',
                      en: 'ABOUT YOU',
                      tg: 'ДАР БОРАИ ШУМО',
                    ),
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: context.textSecondary,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    decoration: BoxDecoration(
                      color: context.cardColor,
                      border: Border.all(color: context.dividerColor),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    padding: const EdgeInsets.all(14),
                    child: TextField(
                      controller: _aboutController,
                      maxLines: 4,
                      style: GoogleFonts.inter(
                        fontSize: 15,
                        color: context.textColor,
                      ),
                      decoration: InputDecoration(
                        hintText: tr(
                          context,
                          ru: 'Расскажите о своём опыте и услугах...',
                          en: 'Tell us about your experience and services...',
                          tg: 'Дар бораи таҷриба ва хизматҳои худ нависед...',
                        ),
                        hintStyle: GoogleFonts.inter(
                          color: context.textSecondary,
                          fontSize: 14,
                        ),
                        filled: false,
                        fillColor: Colors.transparent,
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                        isCollapsed: true,
                      ),
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(delay: 100.ms),
            const SizedBox(height: 20),
            // --- Submit Button ---
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4CAF50),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                  elevation: 0,
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2.5,
                        ),
                      )
                    : Text(
                        tr(
                          context,
                          ru: 'Отправить заявку',
                          en: 'Send application',
                          tg: 'Фиристодани дархост',
                        ),
                        style: GoogleFonts.inter(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
            ).animate().fadeIn(delay: 200.ms),
            const SizedBox(height: 12),
            Text(
              tr(
                context,
                ru: 'Нажимая кнопку, вы соглашаетесь с условиями работы мастера на платформе Master Chas',
                en: 'By pressing the button, you agree to the working terms for masters on the Master Chas platform',
                tg: 'Бо пахши тугма шумо ба шартҳои кори усто дар платформаи Master Chas розӣ мешавед',
              ),
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 12,
                color: context.textSecondary,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildStat(String value, String label) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: GoogleFonts.inter(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            label,
            style: GoogleFonts.inter(
              color: Colors.white.withOpacity(0.8),
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatDivider() {
    return Container(
      width: 1,
      height: 32,
      color: Colors.white.withOpacity(0.3),
    );
  }

  Widget _buildField({
    required String label,
    required IconData icon,
    required TextEditingController controller,
    required String hint,
    TextInputType keyboard = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: context.textSecondary,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: context.cardColor,
            border: Border.all(color: context.dividerColor),
            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          child: Row(
            children: [
              Icon(icon, color: context.textSecondary, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: controller,
                  keyboardType: keyboard,
                  style: GoogleFonts.inter(fontSize: 15, color: context.textColor),
                  decoration: InputDecoration(
                    hintText: hint,
                    hintStyle: GoogleFonts.inter(
                      color: context.textSecondary,
                      fontSize: 14,
                    ),
                    filled: false,
                    fillColor: Colors.transparent,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    isCollapsed: false,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// --- Order History Screen ---
class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key});
  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bgColor,
      appBar: AppBar(
        backgroundColor: context.cardColor,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new,
            color: context.textColor,
            size: 20,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Order history',
          style: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: context.textColor,
          ),
        ),
      ),
      body: Builder(
        builder: (context) {
          final chats = ChatStorage.getChats();
          if (chats.isEmpty) {
            return Center(
              child: Text(
                'You have no orders yet',
                style: GoogleFonts.inter(color: context.textSecondary),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(24),
            itemCount: chats.length,
            separatorBuilder: (context, index) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              final order = chats[index];
              String statusText;
              Color statusColor = const Color(0xFF4CAF50);
              IconData statusIcon = Icons.check_circle_outline_rounded;

              if (order.orderStatus == 'moderation') {
                statusText = 'Waiting in queue';
                statusColor = Colors.orange;
                statusIcon = Icons.timer_outlined;
              } else if (order.orderStatus == 'rejected') {
                statusText = 'Rejected';
                statusColor = Colors.red;
                statusIcon = Icons.cancel_outlined;
              } else if (order.orderStatus == 'accepted' ||
                  order.orderStatus == 'waiting') {
                statusText = 'Approved';
              } else {
                statusText = 'Completed';
              }

              final String title = order.isProductOrder
                  ? 'Product order'
                  : '${order.serviceName ?? context.l10n.orderServiceGeneric} · ${order.masterName}';

              final String subtitle = order.isProductOrder
                  ? (order.productItems ?? 'Tools')
                  : order.time;

              return _buildOrderCard(
                context,
                title,
                '$subtitle · $statusText',
                order.servicePrice ??
                    MoneyFormat.format(
                      0,
                      context.watch<AppSettings>().currency,
                      context.watch<AppSettings>().locale.languageCode,
                    ),
                statusColor,
                statusIcon,
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildOrderCard(
    BuildContext context,
    String title,
    String subtitle,
    String price,
    Color color,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.inter(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: context.textColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: context.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Text(
            price,
            style: GoogleFonts.inter(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: context.textColor,
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms).slideX(begin: 0.1, end: 0);
  }
}

// --- Cart Screen ---
class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  @override
  void initState() {
    super.initState();
    cartManager.addListener(_rebuild);
  }

  @override
  void dispose() {
    cartManager.removeListener(_rebuild);
    super.dispose();
  }

  void _rebuild() => setState(() {});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bgColor,
      appBar: AppBar(
        backgroundColor: context.cardColor,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new,
            color: context.textColor,
            size: 20,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          tr(context, ru: 'Корзина', en: 'Cart', tg: 'Сабад'),
          style: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: context.textColor,
          ),
        ),
      ),
      body: cartManager.items.isEmpty
          ? _buildEmptyCart()
          : Column(
              children: [
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(24),
                    itemCount: cartManager.items.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 16),
                    itemBuilder: (context, index) =>
                        _buildCartItem(cartManager.items[index]),
                  ),
                ),
                _buildCartFooter(),
              ],
            ),
    );
  }

  Widget _buildEmptyCart() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.shopping_bag_outlined, size: 80, color: Colors.grey[300]),
          SizedBox(height: 24),
          Text(
            'Your cart is empty',
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.grey[400],
            ),
          ),
          SizedBox(height: 12),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFF4CAF50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              'Go to store',
              style: TextStyle(color: context.cardColor),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCartItem(CartItem item) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.network(
              item.product.imageUrl,
              width: 80,
              height: 80,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) => Container(
                width: 80,
                height: 80,
                color: Colors.grey[100],
                child: const Icon(
                  Icons.image_not_supported_outlined,
                  color: Colors.black12,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        item.product.name,
                        style: GoogleFonts.inter(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    InkWell(
                      onTap: () => cartManager.removeItem(item.product.id),
                      child: const Icon(
                        Icons.delete_outline_rounded,
                        color: Colors.grey,
                        size: 20,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      MoneyFormat.format(
                        item.product.price,
                        context.watch<AppSettings>().currency,
                        context.watch<AppSettings>().locale.languageCode,
                      ),
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF4CAF50),
                      ),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        color: context.surfaceColor,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          _buildQtyBtn(
                            Icons.remove,
                            () =>
                                cartManager.updateQuantity(item.product.id, -1),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Text(
                              item.quantity.toString(),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          _buildQtyBtn(
                            Icons.add,
                            () =>
                                cartManager.updateQuantity(item.product.id, 1),
                            isAdd: true,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms).slideX(begin: 0.1, end: 0);
  }

  Widget _buildQtyBtn(IconData icon, VoidCallback onTap, {bool isAdd = false}) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: isAdd
            ? const BoxDecoration(
                color: Color(0xFF4CAF50),
                shape: BoxShape.circle,
              )
            : null,
        child: Icon(
          icon,
          size: 16,
          color: isAdd ? context.cardColor : Colors.black,
        ),
      ),
    );
  }

  Widget _buildCartFooter() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Delivery',
                style: GoogleFonts.inter(
                  fontSize: 15,
                  color: context.textSecondary,
                ),
              ),
              Text(
                'Free',
                style: TextStyle(
                  color: Color(0xFF4CAF50),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total',
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                MoneyFormat.format(
                  cartManager.totalAmount,
                  context.watch<AppSettings>().currency,
                  context.watch<AppSettings>().locale.languageCode,
                ),
                style: GoogleFonts.inter(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 60,
            child: ElevatedButton(
              onPressed: () {
                if (cartManager.items.isEmpty) return;

                final String productList = cartManager.items
                    .map((i) => '${i.product.name} (x${i.quantity})')
                    .join(', ');
                final newOrder = ChatData(
                  id: 'shop_order_${DateTime.now().millisecondsSinceEpoch}',
                  masterPhone: 'shop_admin',
                  masterName: tr(
                    context,
                    ru: 'Магазин инструментов',
                    en: 'Tool store',
                    tg: 'Мағозаи асбобҳо',
                  ),
                  masterImage:
                      'https://images.unsplash.com/photo-1581578731548-c64695cc6952?w=100&q=80',
                  lastMessage: 'New order: $productList',
                  time:
                      '${tr(context, ru: 'Сегодня', en: 'Today', tg: 'Имрӯз')}, ${DateTime.now().hour}:${DateTime.now().minute.toString().padLeft(2, '0')}',
                  orderStatus: 'moderation',
                  serviceName: 'Tool order',
                  servicePrice: MoneyFormat.format(
                    cartManager.totalAmount,
                    context.read<AppSettings>().currency,
                    context.read<AppSettings>().locale.languageCode,
                  ),
                  isProductOrder: true,
                  productItems: productList,
                );

                ChatStorage.updateChat(newOrder);
                cartManager.clearAll();

                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    title: const Text('Order received'),
                    content: const Text(
                      'Your request is in queue. We will contact you after review.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context); // Close dialog
                          Navigator.pop(context); // Close cart
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const OrderHistoryScreen(),
                            ),
                          );
                        },
                        child: const Text(
                          'ОК',
                          style: TextStyle(
                            color: Color(0xFF4CAF50),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4CAF50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: Text(
                'Place order',
                style: TextStyle(
                  color: context.cardColor,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// --- Shop Screen ---
class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  String _selectedCategory = 'All';
  final TextEditingController _searchController = TextEditingController();

  List<Product> _allProducts = [];

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  void _loadProducts() {
    final stored = ProductStorage.getProducts();
    setState(() {
      _allProducts = stored
          .map(
            (p) => Product(
              id: p.id,
              name: p.name,
              price: p.isDiscounted ? (p.discountPrice ?? p.price) : p.price,
              imageUrl: p.imageUrl,
            ),
          )
          .toList();
    });
  }

  List<Product> get _filteredProducts {
    final query = _searchController.text.toLowerCase();
    return _allProducts.where((p) {
      final matchesSearch = p.name.toLowerCase().contains(query);
      if (_selectedCategory == 'All') return matchesSearch;

      // РќР°С…РѕРґРёРј РѕСЂРёРіРёРЅР°Р»СЊРЅСѓСЋ РєР°С‚РµРіРѕСЂРёСЋ РёР· ProductStorage РґР»СЏ С„РёР»СЊС‚СЂР°С†РёРё
      final allStored = ProductStorage.getProducts();
      final original = allStored.firstWhere(
        (op) => op.id == p.id,
        orElse: () => allStored.first,
      );
      return matchesSearch && original.category == _selectedCategory;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bgColor,
      appBar: AppBar(
        backgroundColor: context.cardColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new,
            color: context.textColor,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          tr(context, ru: 'Магазин', en: 'Store', tg: 'Дӯкон'),
          style: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: context.textColor,
          ),
        ),
        centerTitle: true,
        actions: [
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: Icon(
                  Icons.shopping_cart_outlined,
                  color: context.textColor,
                ),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const CartScreen()),
                ),
              ),
              Positioned(
                right: 8,
                top: 8,
                child: ListenableBuilder(
                  listenable: CartManager(),
                  builder: (context, _) => CartManager().itemCount > 0
                      ? Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: Color(0xFF28a745),
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            CartManager().itemCount.toString(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        )
                      : const SizedBox(),
                ),
              ),
            ],
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildSearch(),
            _buildBanner(),
            _buildCategories(),
            _buildProductGrid(),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildSearch() {
    return Container(
      margin: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.elevatedCardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: context.softShadow,
      ),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: tr(
            context,
            ru: 'Поиск товара',
            en: 'Search products',
            tg: 'Ҷустуҷӯи мол',
          ),
          hintStyle: GoogleFonts.inter(color: context.textSecondary, fontSize: 15),
          prefixIcon: Icon(Icons.search, color: context.textSecondary),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 15),
        ),
      ),
    );
  }

  Widget _buildBanner() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF28a745), Color(0xFF218838)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            tr(
              context,
              ru: 'Скидка до 30%',
              en: 'Up to 30% off',
              tg: 'Тахфиф то 30%',
            ),
            style: GoogleFonts.inter(
              color: Colors.white.withOpacity(0.9),
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            tr(
              context,
              ru: 'На электроинструмент BERALI',
              en: 'On BERALI power tools',
              tg: 'Ба асбобҳои барқии BERALI',
            ),
            style: GoogleFonts.inter(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            tr(
              context,
              ru: 'Бесплатная доставка от 3000',
              en: 'Free delivery from 3000',
              tg: 'Расонидани ройгон аз 3000',
            ),
            style: GoogleFonts.inter(
              color: Colors.white.withOpacity(0.8),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategories() {
    final l = context.l10n;
    final tabs = <(String, String)>[
      ('All', l.shopCatAll),
      ('Power tools', l.shopCatPower),
      ('Hand tools', l.shopCatHand),
    ];
    return Container(
      height: 40,
      margin: const EdgeInsets.symmetric(vertical: 24),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: tabs.length,
        itemBuilder: (context, index) {
          final internal = tabs[index].$1;
          final label = tabs[index].$2;
          bool isSelected = _selectedCategory == internal;
          return GestureDetector(
            onTap: () => setState(() => _selectedCategory = internal),
            child: Container(
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFF28a745)
                    : context.elevatedCardColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected
                      ? const Color(0xFF28a745)
                      : context.dividerColor,
                ),
              ),
              child: Text(
                label,
                style: GoogleFonts.inter(
                  color: isSelected ? Colors.white : context.textColor,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildProductGrid() {
    final products = _filteredProducts;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: 0.72,
        ),
        itemCount: products.length,
        itemBuilder: (context, index) => _buildShopProductCard(products[index]),
      ),
    );
  }

  Widget _buildShopProductCard(Product product) {
    return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Center(
                    child: Image.network(
                      product.imageUrl,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) => Container(
                        color: Colors.grey[100],
                        child: const Icon(
                          Icons.image_not_supported_outlined,
                          color: Colors.black12,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          color: Colors.orange,
                          size: 14,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '4.8',
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '• в наличии',
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            color: Colors.grey[400],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      product.name,
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${product.price} ₽',
                          style: GoogleFonts.inter(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: Colors.black87,
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            CartManager().addItem(product);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  context.l10n.productAddedToCart(product.name),
                                ),
                                duration: const Duration(seconds: 1),
                                backgroundColor: const Color(0xFF28a745),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          },
                          child: Container(
                            width: 32,
                            height: 32,
                            decoration: const BoxDecoration(
                              color: Color(0xFF28a745),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.add,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        )
        .animate()
        .fadeIn(duration: 400.ms)
        .scale(begin: const Offset(0.95, 0.95), end: const Offset(1, 1));
  }
}

// --- Payment Methods Screen ---
class PaymentCard {
  final String id;
  final String type;
  final String lastFour;
  final String expiry;
  bool isPrimary;

  PaymentCard({
    required this.id,
    required this.type,
    required this.lastFour,
    required this.expiry,
    this.isPrimary = false,
  });
}

class CardNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    String text = newValue.text.replaceAll(' ', '');
    if (text.length > 16) text = text.substring(0, 16);

    String formatted = '';
    for (int i = 0; i < text.length; i++) {
      formatted += text[i];
      if ((i + 1) % 4 == 0 && i != text.length - 1) {
        formatted += ' ';
      }
    }

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

class ExpiryDateFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    String newText = newValue.text.replaceAll('/', '');
    if (newText.length > 4) newText = newText.substring(0, 4);

    String formatted = '';
    for (int i = 0; i < newText.length; i++) {
      formatted += newText[i];
      if (i == 1 && newText.length > 2) {
        formatted += '/';
      }
    }

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

class PaymentMethodsScreen extends StatefulWidget {
  const PaymentMethodsScreen({super.key});

  @override
  State<PaymentMethodsScreen> createState() => _PaymentMethodsScreenState();
}

class _PaymentMethodsScreenState extends State<PaymentMethodsScreen> {
  final List<PaymentCard> _cards = [
    PaymentCard(
      id: '1',
      type: 'Visa',
      lastFour: '4521',
      expiry: '09/27',
      isPrimary: true,
    ),
    PaymentCard(
      id: '2',
      type: 'Mastercard',
      lastFour: '8810',
      expiry: '03/28',
      isPrimary: false,
    ),
  ];

  bool _isAddHovered = false;

  void _setPrimary(String id) {
    setState(() {
      for (var card in _cards) {
        card.isPrimary = card.id == id;
      }
    });
  }

  void _deleteCard(String id) {
    setState(() {
      _cards.removeWhere((c) => c.id == id);
      if (_cards.isNotEmpty && !_cards.any((c) => c.isPrimary)) {
        _cards.first.isPrimary = true;
      }
    });
  }

  void _showAddCardDialog() {
    final numController = TextEditingController();
    final expController = TextEditingController();
    final cvvController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: context.cardColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      tr(
                        context,
                        ru: 'Новая карта',
                        en: 'New card',
                        tg: 'Корти нав',
                      ),
                      style: GoogleFonts.inter(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: context.textColor,
                      ),
                    ),
                    InkWell(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: context.surfaceColor,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: context.textColor,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Text(
                  tr(
                    context,
                    ru: 'Номер карты',
                    en: 'Card number',
                    tg: 'Рақами корт',
                  ),
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: context.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: context.surfaceColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: TextField(
                    controller: numController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      CardNumberFormatter(),
                    ],
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      color: context.textColor,
                    ),
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      hintText: '1234 5678 9012 3456',
                      hintStyle: TextStyle(color: context.textSecondary),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tr(
                              context,
                              ru: 'Срок (ММ/ГГ)',
                              en: 'Expiry (MM/YY)',
                              tg: 'Муҳлат (ММ/СС)',
                            ),
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: context.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            decoration: BoxDecoration(
                              color: context.surfaceColor,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: TextField(
                              controller: expController,
                              keyboardType: TextInputType.datetime,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                ExpiryDateFormatter(),
                              ],
                              style: GoogleFonts.inter(
                                fontSize: 16,
                                color: context.textColor,
                              ),
                              decoration: InputDecoration(
                                border: InputBorder.none,
                                hintText: '09/27',
                                hintStyle: TextStyle(
                                  color: context.textSecondary,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'CVV',
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: context.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            decoration: BoxDecoration(
                              color: context.surfaceColor,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: TextField(
                              controller: cvvController,
                              keyboardType: TextInputType.number,
                              obscureText: true,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(3),
                              ],
                              style: GoogleFonts.inter(
                                fontSize: 16,
                                color: context.textColor,
                              ),
                              decoration: InputDecoration(
                                border: InputBorder.none,
                                hintText: '123',
                                hintStyle: TextStyle(
                                  color: context.textSecondary,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      if (numController.text.length >= 4 &&
                          expController.text.isNotEmpty) {
                        setState(() {
                          _cards.add(
                            PaymentCard(
                              id: DateTime.now().toString(),
                              type:
                                  numController.text.startsWith('4') ||
                                      numController.text.startsWith('5')
                                  ? 'Mastercard'
                                  : 'Visa',
                              lastFour: numController.text.substring(
                                numController.text.length - 4,
                              ),
                              expiry: expController.text,
                              isPrimary: _cards.isEmpty,
                            ),
                          );
                        });
                        Navigator.pop(context);
                      }
                    },
                    icon: Icon(Icons.check, color: context.cardColor, size: 20),
                    label: Text(
                      tr(
                        context,
                        ru: 'Сохранить карту',
                        en: 'Save card',
                        tg: 'Нигоҳ доштани корт',
                      ),
                      style: TextStyle(
                        color: context.cardColor,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF28a745),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 0,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ).animate().scale(duration: 200.ms, curve: Curves.easeOutCubic);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bgColor,
      appBar: AppBar(
        backgroundColor: context.cardColor,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new,
            color: context.textColor,
            size: 20,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          tr(
            context,
            ru: 'Способы оплаты',
            en: 'Payment methods',
            tg: 'Усулҳои пардохт',
          ),
          style: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: context.textColor,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Column(
            children: [
              if (_cards.isNotEmpty)
                Container(
                  decoration: BoxDecoration(
                    color: context.cardColor,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.02),
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: _cards.asMap().entries.map((entry) {
                      int idx = entry.key;
                      PaymentCard card = entry.value;
                      return Column(
                        children: [
                          _buildPaymentItem(card),
                          if (idx < _cards.length - 1)
                            Divider(height: 1, color: context.dividerColor),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              const SizedBox(height: 24),
              MouseRegion(
                onEnter: (_) => setState(() => _isAddHovered = true),
                onExit: (_) => setState(() => _isAddHovered = false),
                child: AnimatedScale(
                  scale: _isAddHovered ? 1.02 : 1.0,
                  duration: const Duration(milliseconds: 200),
                  child: Container(
                    width: double.infinity,
                    height: 60,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF28a745).withOpacity(0.3),
                          blurRadius: 15,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: ElevatedButton.icon(
                      onPressed: _showAddCardDialog,
                      icon: Icon(Icons.add, color: context.cardColor),
                      label: Text(
                        tr(
                          context,
                          ru: 'Добавить карту',
                          en: 'Add card',
                          tg: 'Иловаи корт',
                        ),
                        style: TextStyle(
                          color: context.cardColor,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF28a745),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPaymentItem(PaymentCard card) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          const Icon(
            Icons.credit_card_outlined,
            color: Color(0xFF28a745),
            size: 28,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${card.type} •• ${card.lastFour}',
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: context.textColor,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      tr(
                        context,
                        ru: 'Истекает ${card.expiry}',
                        en: 'Expires ${card.expiry}',
                        tg: 'Муҳлат то ${card.expiry}',
                      ),
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        color: context.textSecondary,
                      ),
                    ),
                    if (card.isPrimary) ...[
                      Text(
                        ' · ',
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          color: context.textSecondary,
                        ),
                      ),
                      Text(
                        tr(context, ru: 'Основная', en: 'Primary', tg: 'Асосӣ'),
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          color: context.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          if (!card.isPrimary)
            InkWell(
              onTap: () => _setPrimary(card.id),
              child: Text(
                tr(
                  context,
                  ru: 'Сделать осн.',
                  en: 'Set primary',
                  tg: 'Асосӣ кардан',
                ),
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF28a745),
                ),
              ),
            ),
          const SizedBox(width: 16),
          InkWell(
            onTap: () => _deleteCard(card.id),
            child: const Icon(
              Icons.delete_outline_rounded,
              color: Colors.redAccent,
              size: 24,
            ),
          ),
        ],
      ),
    );
  }
}

// --- My Addresses Screen ---
class AddressItem {
  final String id;
  final String name;
  final String address;
  bool isPrimary;

  AddressItem({
    required this.id,
    required this.name,
    required this.address,
    this.isPrimary = false,
  });
}

class MyAddressesScreen extends StatefulWidget {
  const MyAddressesScreen({super.key});

  @override
  State<MyAddressesScreen> createState() => _MyAddressesScreenState();
}

class _MyAddressesScreenState extends State<MyAddressesScreen> {
  final List<AddressItem> _addresses = [
    AddressItem(
      id: '1',
      name: 'Дом',
      address: 'Москва, Тверская 12, кв. 45',
      isPrimary: true,
    ),
    AddressItem(
      id: '2',
      name: 'Работа',
      address: 'Москва, Лесная 5, офис 301',
      isPrimary: false,
    ),
  ];

  bool _isAddHovered = false;

  void _setPrimary(String id) {
    setState(() {
      for (var address in _addresses) {
        address.isPrimary = address.id == id;
      }
    });
  }

  void _deleteAddress(String id) {
    setState(() {
      _addresses.removeWhere((a) => a.id == id);
      if (_addresses.isNotEmpty && !_addresses.any((a) => a.isPrimary)) {
        _addresses.first.isPrimary = true;
      }
    });
  }

  void _showAddAddressDialog() {
    final nameController = TextEditingController();
    final addressController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: context.cardColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      tr(
                        context,
                        ru: 'Новый адрес',
                        en: 'New address',
                        tg: 'Суроғаи нав',
                      ),
                      style: GoogleFonts.inter(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: context.textColor,
                      ),
                    ),
                    InkWell(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: context.surfaceColor,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: context.textColor,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Text(
                  tr(context, ru: 'Название', en: 'Name', tg: 'Ном'),
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: context.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: context.surfaceColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: TextField(
                    controller: nameController,
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      color: context.textColor,
                    ),
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      hintText: tr(
                        context,
                        ru: 'Дом, Работа, Дача...',
                        en: 'Home, Work, Cottage...',
                        tg: 'Хона, Кор, Боғ...',
                      ),
                      hintStyle: TextStyle(color: context.textSecondary),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  tr(context, ru: 'Адрес', en: 'Address', tg: 'Суроға'),
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: context.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: context.surfaceColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: TextField(
                    controller: addressController,
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      color: context.textColor,
                    ),
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      hintText: 'Город, улица, дом, кв.',
                      hintStyle: TextStyle(color: context.textSecondary),
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      if (nameController.text.isNotEmpty &&
                          addressController.text.isNotEmpty) {
                        setState(() {
                          _addresses.add(
                            AddressItem(
                              id: DateTime.now().toString(),
                              name: nameController.text,
                              address: addressController.text,
                              isPrimary: _addresses.isEmpty,
                            ),
                          );
                        });
                        Navigator.pop(context);
                      }
                    },
                    icon: Icon(Icons.check, color: context.cardColor, size: 20),
                    label: Text(
                      tr(
                        context,
                        ru: 'Сохранить адрес',
                        en: 'Save address',
                        tg: 'Нигоҳ доштани суроға',
                      ),
                      style: TextStyle(
                        color: context.cardColor,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF28a745),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 0,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ).animate().scale(duration: 200.ms, curve: Curves.easeOutCubic);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bgColor,
      appBar: AppBar(
        backgroundColor: context.cardColor,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new,
            color: context.textColor,
            size: 20,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          tr(
            context,
            ru: 'Мои адреса',
            en: 'My addresses',
            tg: 'Суроғаҳои ман',
          ),
          style: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: context.textColor,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Column(
            children: [
              if (_addresses.isNotEmpty)
                Container(
                  decoration: BoxDecoration(
                    color: context.cardColor,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.02),
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: _addresses.asMap().entries.map((entry) {
                      int idx = entry.key;
                      AddressItem address = entry.value;
                      return Column(
                        children: [
                          _buildAddressItem(address),
                          if (idx < _addresses.length - 1)
                            Divider(height: 1, color: context.dividerColor),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              const SizedBox(height: 24),
              MouseRegion(
                onEnter: (_) => setState(() => _isAddHovered = true),
                onExit: (_) => setState(() => _isAddHovered = false),
                child: AnimatedScale(
                  scale: _isAddHovered ? 1.02 : 1.0,
                  duration: const Duration(milliseconds: 200),
                  child: Container(
                    width: double.infinity,
                    height: 60,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF28a745).withOpacity(0.3),
                          blurRadius: 15,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: ElevatedButton.icon(
                      onPressed: _showAddAddressDialog,
                      icon: Icon(Icons.add, color: context.cardColor),
                      label: Text(
                        tr(
                          context,
                          ru: 'Добавить адрес',
                          en: 'Add address',
                          tg: 'Иловаи суроға',
                        ),
                        style: TextStyle(
                          color: context.cardColor,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF28a745),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAddressItem(AddressItem address) {
    IconData iconData = Icons.location_on_outlined;
    final localizedName = switch (address.id) {
      '1' => tr(context, ru: 'Дом', en: 'Home', tg: 'Хона'),
      '2' => tr(context, ru: 'Работа', en: 'Work', tg: 'Кор'),
      _ => address.name,
    };

    if (address.id == '1') {
      iconData = Icons.home_outlined;
    } else if (address.id == '2') {
      iconData = Icons.business_outlined;
    }

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Icon(iconData, color: const Color(0xFF28a745), size: 28),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      localizedName,
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: context.textColor,
                      ),
                    ),
                    if (address.isPrimary) ...[
                      Text(
                        ' · ',
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          color: context.textSecondary,
                        ),
                      ),
                      Text(
                        tr(context, ru: 'Основной', en: 'Primary', tg: 'Асосӣ'),
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          color: const Color(0xFF28a745),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  address.address,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: context.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (!address.isPrimary)
            InkWell(
              onTap: () => _setPrimary(address.id),
              child: Text(
                tr(context, ru: 'Осн.', en: 'Primary', tg: 'Асосӣ'),
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF28a745),
                ),
              ),
            ),
          const SizedBox(width: 16),
          InkWell(
            onTap: () => _deleteAddress(address.id),
            child: const Icon(
              Icons.delete_outline_rounded,
              color: Colors.redAccent,
              size: 24,
            ),
          ),
        ],
      ),
    );
  }
}

// --- Notifications Screen ---
class NotificationSetting {
  final String title;
  final String subtitle;
  final IconData icon;
  bool isActive;

  NotificationSetting({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.isActive,
  });
}

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final List<NotificationSetting> _settings = [
    NotificationSetting(
      title: 'Push-уведомления',
      subtitle: 'Статусы заказов и сообщения',
      icon: Icons.notifications_none_rounded,
      isActive: true,
    ),
    NotificationSetting(
      title: 'Сообщения от мастеров',
      subtitle: 'Чаты и звонки',
      icon: Icons.chat_bubble_outline_rounded,
      isActive: true,
    ),
    NotificationSetting(
      title: 'Акции и скидки',
      subtitle: 'Спецпредложения и бонусы',
      icon: Icons.star_border_rounded,
      isActive: false,
    ),
    NotificationSetting(
      title: 'Email-рассылка',
      subtitle: 'Новости и отчёты',
      icon: Icons.mail_outline_rounded,
      isActive: false,
    ),
  ];

  List<SystemNotification> _notifications = [];

  @override
  void initState() {
    super.initState();
    _notifications = NotificationStorage.getNotifications();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bgColor,
      appBar: AppBar(
        backgroundColor: context.cardColor,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new,
            color: context.textColor,
            size: 20,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          tr(context, ru: 'Уведомления', en: 'Notifications', tg: 'Огоҳиҳо'),
          style: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: context.textColor,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
              child: Container(
                decoration: BoxDecoration(
                  color: context.cardColor,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.02),
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: _settings.asMap().entries.map((entry) {
                    int idx = entry.key;
                    NotificationSetting setting = entry.value;
                    return Column(
                      children: [
                        _buildNotificationItem(setting),
                        if (idx < _settings.length - 1)
                          Divider(height: 1, color: context.dividerColor),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),
            if (_notifications.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Последние сообщения',
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: context.textColor,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Container(
                  decoration: BoxDecoration(
                    color: context.cardColor,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.02),
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: _notifications.asMap().entries.map((entry) {
                      int idx = entry.key;
                      SystemNotification n = entry.value;
                      return Column(
                        children: [
                          _buildSystemNotificationItem(n),
                          if (idx < _notifications.length - 1)
                            Divider(height: 1, color: context.dividerColor),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSystemNotificationItem(SystemNotification n) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                n.title,
                style: GoogleFonts.inter(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: context.textColor,
                ),
              ),
              Text(
                '${n.date.day.toString().padLeft(2, '0')}.${n.date.month.toString().padLeft(2, '0')}',
                style: GoogleFonts.inter(
                  fontSize: 11,
                  color: context.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            n.body,
            style: GoogleFonts.inter(
              fontSize: 13,
              color: context.textSecondary,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationItem(NotificationSetting setting) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: context.surfaceColor,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(setting.icon, color: context.textColor, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  setting.title,
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: context.textColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  setting.subtitle,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: context.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Switch(
            value: setting.isActive,
            onChanged: (value) {
              setState(() {
                setting.isActive = value;
              });
            },
            activeColor: context.cardColor,
            activeTrackColor: const Color(0xFF28a745),
            inactiveThumbColor: context.cardColor,
            inactiveTrackColor: const Color(0xFFD6D6D6),
            trackOutlineColor: MaterialStateProperty.all(Colors.transparent),
          ),
        ],
      ),
    );
  }
}

// --- Security Screen ---
class SecurityScreen extends StatefulWidget {
  const SecurityScreen({super.key});

  @override
  State<SecurityScreen> createState() => _SecurityScreenState();
}

class _SecurityScreenState extends State<SecurityScreen> {
  bool _twoFactorEnabled = true;

  void _showChangePinDialog() {
    final curPinController = TextEditingController();
    final newPinController = TextEditingController();
    final repeatPinController = TextEditingController();

    Widget pinField(String label, TextEditingController controller) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: context.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: context.surfaceColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: TextField(
              controller: controller,
              obscureText: true,
              keyboardType: TextInputType.number,
              style: GoogleFonts.inter(fontSize: 16, color: context.textColor),
              decoration: const InputDecoration(border: InputBorder.none),
            ),
          ),
        ],
      );
    }

    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: context.cardColor,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      tr(
                        context,
                        ru: '\u0421\u043c\u0435\u043d\u0438\u0442\u044c \u043f\u0438\u043d-\u043a\u043e\u0434',
                        en: 'Change PIN code',
                        tg: '\u0418\u0432\u0430\u0437\u0438 \u0440\u0430\u043c\u0437\u0438 PIN',
                      ),
                      style: GoogleFonts.inter(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: context.textColor,
                      ),
                    ),
                    InkWell(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: context.surfaceColor,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: context.textColor,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                pinField(
                  tr(
                    context,
                    ru: '\u0422\u0435\u043a\u0443\u0449\u0438\u0439 \u043f\u0438\u043d-\u043a\u043e\u0434',
                    en: 'Current PIN code',
                    tg: '\u0420\u0430\u043c\u0437\u0438 PIN-\u0438 \u04b7\u043e\u0440\u04e3',
                  ),
                  curPinController,
                ),
                const SizedBox(height: 16),
                pinField(
                  tr(
                    context,
                    ru: '\u041d\u043e\u0432\u044b\u0439 \u043f\u0438\u043d-\u043a\u043e\u0434',
                    en: 'New PIN code',
                    tg: '\u0420\u0430\u043c\u0437\u0438 PIN-\u0438 \u043d\u0430\u0432',
                  ),
                  newPinController,
                ),
                const SizedBox(height: 16),
                pinField(
                  tr(
                    context,
                    ru: '\u041f\u043e\u0432\u0442\u043e\u0440\u0438\u0442\u0435 \u043d\u043e\u0432\u044b\u0439',
                    en: 'Repeat the new one',
                    tg: '\u0420\u0430\u043c\u0437\u0438 \u043d\u0430\u0432\u0440\u043e \u0442\u0430\u043a\u0440\u043e\u0440 \u043a\u0443\u043d\u0435\u0434',
                  ),
                  repeatPinController,
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.check, color: context.cardColor, size: 20),
                    label: Text(
                      tr(
                        context,
                        ru: '\u0421\u043e\u0445\u0440\u0430\u043d\u0438\u0442\u044c',
                        en: 'Save',
                        tg: '\u041d\u0438\u0433\u043e\u04b3 \u0434\u043e\u0448\u0442\u0430\u043d',
                      ),
                      style: TextStyle(
                        color: context.cardColor,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF28a745),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 0,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ).animate().scale(duration: 200.ms, curve: Curves.easeOutCubic);
      },
    );
  }

  void _showActiveSessionsDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: context.cardColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      tr(
                        context,
                        ru: '\u0410\u043a\u0442\u0438\u0432\u043d\u044b\u0435 \u0441\u0435\u0441\u0441\u0438\u0438',
                        en: 'Active sessions',
                        tg: '\u0421\u0435\u0441\u0441\u0438\u044f\u04b3\u043e\u0438 \u0444\u0430\u044a\u043e\u043b',
                      ),
                      style: GoogleFonts.inter(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: context.textColor,
                      ),
                    ),
                    InkWell(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: context.surfaceColor,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: context.textColor,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: context.surfaceColor,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(
                        Icons.smartphone_rounded,
                        color: context.textColor,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'iPhone 15 ? ??????',
                            style: GoogleFonts.inter(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: context.textColor,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            tr(
                              context,
                              ru: '\u0421\u0435\u0439\u0447\u0430\u0441 \u0430\u043a\u0442\u0438\u0432\u043d\u0430',
                              en: 'Active now',
                              tg: '\u04b2\u043e\u043b\u043e \u0444\u0430\u044a\u043e\u043b \u0430\u0441\u0442',
                            ),
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              color: context.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Divider(height: 1, color: context.dividerColor),
                ),
                Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: context.surfaceColor,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(
                        Icons.laptop_mac_rounded,
                        color: context.textColor,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'MacBook Pro ? ??????',
                            style: GoogleFonts.inter(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: context.textColor,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            tr(
                              context,
                              ru: '2 \u0447\u0430\u0441\u0430 \u043d\u0430\u0437\u0430\u0434',
                              en: '2 hours ago',
                              tg: '2 \u0441\u043e\u0430\u0442 \u043f\u0435\u0448',
                            ),
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              color: context.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    InkWell(
                      onTap: () {},
                      child: Text(
                        tr(
                          context,
                          ru: '\u0412\u044b\u0439\u0442\u0438',
                          en: 'Sign out',
                          tg: '\u0411\u0430\u0440\u043e\u043c\u0430\u0434\u0430\u043d',
                        ),
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.redAccent,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ).animate().scale(duration: 200.ms, curve: Curves.easeOutCubic);
      },
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bgColor,
      appBar: AppBar(
        backgroundColor: context.cardColor,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new,
            color: context.textColor,
            size: 20,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          tr(context, ru: 'Безопасность', en: 'Security', tg: 'Амният'),
          style: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: context.textColor,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Container(
            decoration: BoxDecoration(
              color: context.cardColor,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.02),
                  blurRadius: 10,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                InkWell(
                  onTap: _showChangePinDialog,
                  child: _buildSettingItem(
                    Icons.lock_outline_rounded,
                    'Сменить пин-код',
                    'Последняя смена 2 мес. назад',
                  ),
                ),
                Divider(height: 1, color: context.dividerColor),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: context.surfaceColor,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Icon(
                          Icons.smartphone_rounded,
                          color: context.textColor,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Двухфакторная защита',
                              style: GoogleFonts.inter(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: context.textColor,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Защита через SMS',
                              style: GoogleFonts.inter(
                                fontSize: 13,
                                color: context.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Switch(
                        value: _twoFactorEnabled,
                        onChanged: (value) {
                          setState(() {
                            _twoFactorEnabled = value;
                          });
                        },
                        activeColor: context.cardColor,
                        activeTrackColor: const Color(0xFF28a745),
                        inactiveThumbColor: context.cardColor,
                        inactiveTrackColor: const Color(0xFFD6D6D6),
                        trackOutlineColor: MaterialStateProperty.all(
                          Colors.transparent,
                        ),
                      ),
                    ],
                  ),
                ),
                Divider(height: 1, color: context.dividerColor),
                InkWell(
                  onTap: _showActiveSessionsDialog,
                  child: _buildSettingItem(
                    Icons.shield_outlined,
                    'Активные сессии',
                    '2 устройства',
                  ),
                ),
                Divider(height: 1, color: context.dividerColor),
                _buildSettingItem(
                  Icons.description_outlined,
                  'История входов',
                  'Последний вход сегодня, 12:30',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSettingItem(IconData icon, String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: context.surfaceColor,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: context.textColor, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: context.textColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: context.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// --- Settings Screen ---
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _name = 'Ползователь';
  String _age = '0';
  late String _phone;

  @override
  void initState() {
    super.initState();
    _phone = GlobalState.userPhone.isEmpty
        ? '+992 000 000 00'
        : '+992 ${GlobalState.userPhone}';
  }

  bool _pushEnabled = true;
  bool _callsEnabled = true;

  String _city = 'Душанбе';

  void _showEditDialog(
    String title,
    String currentValue,
    Function(String) onSave, {
    bool isPhone = false,
    bool isNumber = false,
  }) {
    final controller = TextEditingController(text: currentValue);
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: context.cardColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.inter(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: context.textColor,
                      ),
                    ),
                    InkWell(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: context.surfaceColor,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: context.textColor,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: context.surfaceColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color(0xFF28a745),
                      width: 1,
                    ),
                  ),
                  child: TextField(
                    controller: controller,
                    keyboardType: (isPhone || isNumber)
                        ? TextInputType.number
                        : TextInputType.text,
                    inputFormatters: isPhone
                        ? [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(9),
                          ]
                        : (isNumber
                              ? [FilteringTextInputFormatter.digitsOnly]
                              : []),
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      color: context.textColor,
                    ),
                    decoration: const InputDecoration(border: InputBorder.none),
                  ),
                ),
                const SizedBox(height: 32),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 56,
                        child: ElevatedButton(
                          onPressed: () => Navigator.pop(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: context.surfaceColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            elevation: 0,
                          ),
                          child: Text(
                            context.l10n.cancel,
                            style: TextStyle(
                              color: context.textColor,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: SizedBox(
                        height: 56,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            onSave(controller.text);
                            Navigator.pop(context);
                          },
                          icon: const Icon(
                            Icons.check,
                            color: Colors.white,
                            size: 20,
                          ),
                          label: Text(
                            context.l10n.save,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF28a745),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            elevation: 0,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ).animate().scale(duration: 200.ms, curve: Curves.easeOutCubic);
      },
    );
  }

  void _showSelectionDialog(
    String title,
    List<String> options,
    String currentValue,
    Function(String) onSelect,
  ) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: context.cardColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.inter(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: context.textColor,
                      ),
                    ),
                    InkWell(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: context.surfaceColor,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: context.textColor,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 300,
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: options.length,
                    separatorBuilder: (context, index) =>
                        Divider(height: 1, color: context.dividerColor),
                    itemBuilder: (context, index) {
                      final option = options[index];
                      final isSelected = option == currentValue;
                      return ListTile(
                        title: Text(
                          option,
                          style: GoogleFonts.inter(
                            fontSize: 16,
                            color: context.textColor,
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                        trailing: isSelected
                            ? const Icon(Icons.check, color: Color(0xFF28a745))
                            : null,
                        onTap: () async {
                          Navigator.of(context).pop();
                          await Future<void>.delayed(
                            const Duration(milliseconds: 10),
                          );
                          onSelect(option);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ).animate().scale(duration: 200.ms, curve: Curves.easeOutCubic);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppSettings>();
    final l = context.l10n;
    final langLabel = switch (app.locale.languageCode) {
      'en' => l.langEnglish,
      'tg' => l.langTajik,
      _ => l.langRussian,
    };
    final currencyLabel = switch (app.currency) {
      AppCurrency.tjs => l.currencyTjs,
      AppCurrency.usd => l.currencyUsd,
      AppCurrency.rub => l.currencyRub,
    };

    return Scaffold(
      backgroundColor: context.bgColor,
      appBar: AppBar(
        backgroundColor: context.cardColor,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new,
            color: context.textColor,
            size: 20,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          context.l10n.settingsTitle,
          style: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: context.textColor,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionTitle(context.l10n.personalData),
              Container(
                decoration: BoxDecoration(
                  color: context.cardColor,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.02),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        children: [
                          Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              color: const Color(0xFFE8F5E9),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Center(
                              child: Text(
                                'ИП',
                                style: GoogleFonts.inter(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF4CAF50),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _name,
                                style: GoogleFonts.inter(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: context.textColor,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _phone,
                                style: GoogleFonts.inter(
                                  fontSize: 14,
                                  color: context.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Divider(height: 1, color: context.dividerColor),
                    _buildEditableItem(
                      Icons.person_outline_rounded,
                      context.l10n.name,
                      _name,
                      () => _showEditDialog(
                        context.l10n.editName,
                        _name,
                        (val) => setState(() => _name = val),
                      ),
                    ),
                    Divider(height: 1, color: context.dividerColor),
                    _buildEditableItem(
                      Icons.cake_outlined,
                      context.l10n.age,
                      _age,
                      () => _showEditDialog(
                        context.l10n.editAge,
                        _age,
                        (val) => setState(() => _age = val),
                        isNumber: true,
                      ),
                    ),
                    Divider(height: 1, color: context.dividerColor),
                    _buildEditableItem(
                      Icons.phone_outlined,
                      context.l10n.phone,
                      _phone,
                      () => _showEditDialog(
                        context.l10n.editPhone,
                        _phone,
                        (val) => setState(() => _phone = val),
                        isPhone: true,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              _buildSectionTitle(l.appearance),
              Container(
                decoration: BoxDecoration(
                  color: context.cardColor,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.02),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                      child: Text(
                        l.themeMode,
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: context.textSecondary,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    RadioListTile<ThemeMode>(
                      title: Text(
                        l.themeSystem,
                        style: GoogleFonts.inter(
                          fontSize: 15,
                          color: context.textColor,
                        ),
                      ),
                      value: ThemeMode.system,
                      groupValue: app.themeMode,
                      onChanged: (v) async {
                        if (v != null)
                          await context.read<AppSettings>().setThemeMode(v);
                      },
                    ),
                    RadioListTile<ThemeMode>(
                      title: Text(
                        l.themeLight,
                        style: GoogleFonts.inter(
                          fontSize: 15,
                          color: context.textColor,
                        ),
                      ),
                      value: ThemeMode.light,
                      groupValue: app.themeMode,
                      onChanged: (v) async {
                        if (v != null)
                          await context.read<AppSettings>().setThemeMode(v);
                      },
                    ),
                    RadioListTile<ThemeMode>(
                      title: Text(
                        l.themeDark,
                        style: GoogleFonts.inter(
                          fontSize: 15,
                          color: context.textColor,
                        ),
                      ),
                      value: ThemeMode.dark,
                      groupValue: app.themeMode,
                      onChanged: (v) async {
                        if (v != null)
                          await context.read<AppSettings>().setThemeMode(v);
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              _buildSectionTitle(context.l10n.region),
              Container(
                decoration: BoxDecoration(
                  color: context.cardColor,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.02),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    InkWell(
                      onTap: () => _showSelectionDialog(
                        l.selectLanguage,
                        [l.langRussian, l.langEnglish, l.langTajik],
                        langLabel,
                        (val) async {
                          final loc = val == l.langEnglish
                              ? const Locale('en')
                              : val == l.langTajik
                              ? const Locale('tg')
                              : const Locale('ru');
                          await context.read<AppSettings>().setLocale(loc);
                          if (mounted) setState(() {});
                        },
                      ),
                      child: _buildSelectableItem(
                        Icons.language_rounded,
                        l.languageLabel,
                        langLabel,
                      ),
                    ),
                    Divider(height: 1, color: context.dividerColor),
                    InkWell(
                      onTap: () => _showSelectionDialog(
                        l.currency,
                        [l.currencyTjs, l.currencyUsd, l.currencyRub],
                        currencyLabel,
                        (val) async {
                          final cur = val == l.currencyUsd
                              ? AppCurrency.usd
                              : val == l.currencyRub
                              ? AppCurrency.rub
                              : AppCurrency.tjs;
                          await context.read<AppSettings>().setCurrency(cur);
                          if (mounted) setState(() {});
                        },
                      ),
                      child: _buildSelectableItem(
                        Icons.payments_outlined,
                        l.currency,
                        currencyLabel,
                      ),
                    ),
                    Divider(height: 1, color: context.dividerColor),
                    InkWell(
                      onTap: () => _showSelectionDialog(
                        l.selectCity,
                        [
                          'Москва',
                          'Санкт-Петербург',
                          'Нью-Йорк',
                          'Париж',
                          'Лондон',
                          'Токио',
                          'Дубай',
                          'Берлин',
                          'Стамбул',
                          'Ташкент',
                          'Душанбе',
                          'Алматы',
                        ],
                        _city,
                        (val) => setState(() => _city = val),
                      ),
                      child: _buildSelectableItem(
                        Icons.location_on_outlined,
                        context.l10n.city,
                        _city,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              _buildSectionTitle(context.l10n.notifications),
              Container(
                decoration: BoxDecoration(
                  color: context.cardColor,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.02),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    _buildToggleItem(
                      Icons.notifications_none_rounded,
                      context.l10n.push,
                      _pushEnabled,
                      (val) => setState(() => _pushEnabled = val),
                    ),
                    Divider(height: 1, color: context.dividerColor),
                    _buildToggleItem(
                      Icons.phone_iphone_rounded,
                      context.l10n.callsInChat,
                      _callsEnabled,
                      (val) => setState(() => _callsEnabled = val),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        size: 16,
                        color: context.textSecondary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Master Chas · v1.0.0',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          color: context.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 16, bottom: 12, top: 12),
      child: Text(
        title,
        style: GoogleFonts.inter(
          fontSize: 13,
          fontWeight: FontWeight.bold,
          color: context.textSecondary,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildEditableItem(
    IconData icon,
    String title,
    String value,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: context.surfaceColor,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: const Color(0xFF4CAF50), size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: context.textColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: context.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.edit_outlined, color: context.textSecondary, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSelectableItem(IconData icon, String title, String value) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: context.surfaceColor,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: context.textColor, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              title,
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: context.textColor,
              ),
            ),
          ),
          Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 14,
              color: context.textSecondary,
            ),
          ),
          const SizedBox(width: 8),
          Icon(
            Icons.arrow_forward_ios_rounded,
            color: context.textSecondary,
            size: 14,
          ),
        ],
      ),
    );
  }

  Widget _buildToggleItem(
    IconData icon,
    String title,
    bool value,
    Function(bool) onChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: context.surfaceColor,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: context.textColor, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              title,
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: context.textColor,
              ),
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: Colors.white,
            activeTrackColor: const Color(0xFF28a745),
          ),
        ],
      ),
    );
  }
}

// --- Help and Support Screen ---
class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  void _showChatDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: context.cardColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      tr(
                        context,
                        ru: '\u0427\u0430\u0442 \u0441 \u043f\u043e\u0434\u0434\u0435\u0440\u0436\u043a\u043e\u0439',
                        en: 'Support chat',
                        tg: '\u0427\u0430\u0442 \u0431\u043e \u0434\u0430\u0441\u0442\u0433\u0438\u0440\u04e3',
                      ),
                      style: GoogleFonts.inter(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: context.textColor,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(
                        Icons.close_rounded,
                        color: context.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  tr(
                    context,
                    ru: '\u041e\u043f\u0438\u0448\u0438\u0442\u0435 \u0432\u0430\u0448 \u0432\u043e\u043f\u0440\u043e\u0441, \u0438 \u043c\u044b \u043e\u0442\u0432\u0435\u0442\u0438\u043c \u0432 \u0442\u0435\u0447\u0435\u043d\u0438\u0435 5 \u043c\u0438\u043d\u0443\u0442.',
                    en: 'Describe your issue and we will reply within 5 minutes.',
                    tg: '\u0421\u0430\u0432\u043e\u043b\u0438 \u0445\u0443\u0434\u0440\u043e \u043d\u0430\u0432\u0438\u0441\u0435\u0434 \u0432\u0430 \u043c\u043e \u0434\u0430\u0440 \u0434\u0430\u0432\u043e\u043c\u0438 5 \u0434\u0430\u049b\u0438\u049b\u0430 \u04b7\u0430\u0432\u043e\u0431 \u043c\u0435\u0434\u0438\u04b3\u0435\u043c.',
                  ),
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: context.textSecondary,
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  height: 120,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: context.surfaceColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: context.dividerColor),
                  ),
                  child: TextField(
                    maxLines: null,
                    style: GoogleFonts.inter(color: context.textColor),
                    decoration: InputDecoration(
                      hintText: tr(
                        context,
                        ru: '\u0412\u0430\u0448 \u0432\u043e\u043f\u0440\u043e\u0441...',
                        en: 'Your message...',
                        tg: '\u0421\u0430\u0432\u043e\u043b\u0438 \u0448\u0443\u043c\u043e...',
                      ),
                      hintStyle: GoogleFonts.inter(
                        color: context.textSecondary.withOpacity(0.5),
                      ),
                      border: InputBorder.none,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.check, color: Colors.white),
                    label: Text(
                      tr(
                        context,
                        ru: '\u041e\u0442\u043f\u0440\u0430\u0432\u0438\u0442\u044c',
                        en: 'Send',
                        tg: '\u0424\u0438\u0440\u0438\u0441\u0442\u043e\u0434\u0430\u043d',
                      ),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF28a745),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 0,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ).animate().scale(duration: 200.ms, curve: Curves.easeOutCubic);
      },
    );
  }


  void _showFAQDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: context.cardColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 500, maxHeight: 700),
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Частые вопросы',
                      style: GoogleFonts.inter(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: context.textColor,
                      ),
                    ),
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: context.surfaceColor,
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        onPressed: () => Navigator.pop(context),
                        icon: Icon(
                          Icons.close_rounded,
                          color: context.textSecondary,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        _buildFAQItem(
                          context,
                          'Как заказать мастера?',
                          'Выберите категорию услуги, мастера и удобное время.\nПодтверждение придёт в чат.',
                          0,
                        ),
                        _buildFAQDivider(context),
                        _buildFAQItem(
                          context,
                          'Как оплатить заказ?',
                          'Картой в приложении или наличными мастеру после выполнения работ.',
                          1,
                        ),
                        _buildFAQDivider(context),
                        _buildFAQItem(
                          context,
                          'Можно ли отменить заказ?',
                          'Да, бесплатно за 1 час до приезда мастера.',
                          2,
                        ),
                        _buildFAQDivider(context),
                        _buildFAQItem(
                          context,
                          tr(
                            context,
                            ru: 'Как стать мастером?',
                            en: 'How do I become a master?',
                            tg: 'Чӣ тавр усто шавам?',
                          ),
                          tr(
                            context,
                            ru: 'Откройте «Стать мастером» в меню действий и заполните анкету.',
                            en: 'Open “Become a master” in the actions menu and fill out the form.',
                            tg: 'Дар менюи амалҳо «Усто шавед»-ро кушоед ва анкетаро пур кунед.',
                          ),
                          3,
                        ),
                        _buildFAQDivider(context),
                        _buildFAQItem(
                          context,
                          'Кто несёт ответственность за качество?',
                          'Каждый мастер проходит проверку. При спорах поможет поддержка.',
                          4,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ).animate().scale(duration: 200.ms, curve: Curves.easeOutCubic);
      },
    );
  }

  Widget _buildFAQItem(BuildContext context, String q, String a, int index) {
    return InkWell(
          onTap: () {},
          borderRadius: BorderRadius.circular(12),
          hoverColor: context.surfaceColor.withOpacity(0.5),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  q,
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: context.textColor,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  a,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: context.textSecondary,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        )
        .animate()
        .fadeIn(delay: (100 * index).ms, duration: 400.ms)
        .moveY(begin: 10, end: 0);
  }

  Widget _buildFAQDivider(BuildContext context) =>
      Divider(height: 1, color: context.dividerColor);

  void _showEmailDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: context.cardColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      tr(
                        context,
                        ru: '\u041d\u0430\u043f\u0438\u0441\u0430\u0442\u044c \u043d\u0430 email',
                        en: 'Write to email',
                        tg: '\u0411\u0430 email \u043d\u0430\u0432\u0438\u0441\u0435\u0434',
                      ),
                      style: GoogleFonts.inter(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: context.textColor,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(
                        Icons.close_rounded,
                        color: context.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  tr(
                    context,
                    ru: '\u041f\u0438\u0441\u044c\u043c\u043e \u0431\u0443\u0434\u0435\u0442 \u043e\u0442\u043f\u0440\u0430\u0432\u043b\u0435\u043d\u043e \u043d\u0430 support@masterchas.ru',
                    en: 'Your email will be sent to support@masterchas.ru',
                    tg: '\u041f\u0430\u0451\u043c \u0431\u0430 support@masterchas.ru \u0444\u0438\u0440\u0438\u0441\u0442\u043e\u0434\u0430 \u043c\u0435\u0448\u0430\u0432\u0430\u0434',
                  ),
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: context.textSecondary,
                  ),
                ),
                const SizedBox(height: 20),
                _buildLabelField(
                  context,
                  tr(context, ru: '\u0412\u0430\u0448 email', en: 'Your email', tg: 'Email-\u0438 \u0448\u0443\u043c\u043e'),
                  'you@example.com',
                ),
                const SizedBox(height: 16),
                _buildLabelField(
                  context,
                  tr(context, ru: '\u0422\u0435\u043c\u0430', en: 'Subject', tg: '\u041c\u0430\u0432\u0437\u04ef\u044a'),
                  tr(context, ru: '\u041a\u0440\u0430\u0442\u043a\u043e \u043e \u043f\u0440\u043e\u0431\u043b\u0435\u043c\u0435', en: 'Briefly describe the issue', tg: '\u041a\u04ef\u0442\u043e\u04b3 \u0434\u0430\u0440 \u0431\u043e\u0440\u0430\u0438 \u043c\u0443\u0448\u043a\u0438\u043b\u043e\u0442'),
                ),
                const SizedBox(height: 16),
                _buildLabelField(
                  context,
                  tr(context, ru: '\u0421\u043e\u043e\u0431\u0449\u0435\u043d\u0438\u0435', en: 'Message', tg: '\u041f\u0430\u0451\u043c'),
                  tr(context, ru: '\u041e\u043f\u0438\u0448\u0438\u0442\u0435 \u0432\u043e\u043f\u0440\u043e\u0441...', en: 'Describe your issue...', tg: '\u0421\u0430\u0432\u043e\u043b\u0440\u043e \u0442\u0430\u0432\u0441\u0438\u0444 \u043a\u0443\u043d\u0435\u0434...'),
                  isLarge: true,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.email_outlined, color: Colors.white),
                    label: Text(
                      tr(
                        context,
                        ru: '\u041e\u0442\u043f\u0440\u0430\u0432\u0438\u0442\u044c \u043f\u0438\u0441\u044c\u043c\u043e',
                        en: 'Send email',
                        tg: '\u0424\u0438\u0440\u0438\u0441\u0442\u043e\u0434\u0430\u043d\u0438 email',
                      ),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF28a745),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 0,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ).animate().scale(duration: 200.ms, curve: Curves.easeOutCubic);
      },
    );
  }


  Widget _buildLabelField(
    BuildContext context,
    String label,
    String hint, {
    bool isLarge = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: context.textColor,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          height: isLarge ? 100 : 48,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: context.surfaceColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: context.dividerColor),
          ),
          alignment: isLarge ? Alignment.topLeft : Alignment.centerLeft,
          child: TextField(
            maxLines: isLarge ? null : 1,
            style: GoogleFonts.inter(color: context.textColor, fontSize: 14),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: GoogleFonts.inter(
                color: context.textSecondary.withOpacity(0.5),
              ),
              border: InputBorder.none,
            ),
          ),
        ),
      ],
    );
  }

  void _showTermsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: context.cardColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Условия использования',
                      style: GoogleFonts.inter(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: context.textColor,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(
                        Icons.close_rounded,
                        color: context.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildTermsSection(
                          context,
                          '1. Общие положения',
                          'Используя приложение Master Chas, вы соглашаетесь с условиями настоящего соглашения. Сервис предоставляет платформу для связи пользователей с мастерами по бытовому ремонту.',
                        ),
                        _buildTermsSection(
                          context,
                          '2. Регистрация',
                          'Регистрация осуществляется по номеру телефона. Вы обязуетесь предоставлять достоверные данные и нести ответственность за сохранность доступа к аккаунту.',
                        ),
                        _buildTermsSection(
                          context,
                          '3. Заказы и оплата',
                          'Стоимость услуг указывается мастером. Оплата производится картой в приложении или наличными после выполнения работ. Отмена бесплатна за 1 час до визита.',
                        ),
                        _buildTermsSection(
                          context,
                          '4. Ответственность',
                          'Каждый мастер проходит проверку документов. Споры разрешаются службой поддержки. Сервис не несёт ответственности за действия третьих лиц.',
                        ),
                        _buildTermsSection(
                          context,
                          '5. Контакты',
                          'По всем вопросам: support@masterchas.ru · +7 800 555 35 35',
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Дата вступления в силу: 1 января 2026 г.',
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: context.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ).animate().scale(duration: 200.ms, curve: Curves.easeOutCubic);
      },
    );
  }

  Widget _buildTermsSection(
    BuildContext context,
    String title,
    String content,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.inter(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: context.textColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            content,
            style: GoogleFonts.inter(
              fontSize: 14,
              color: context.textSecondary,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  void _showPrivacyDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: context.cardColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 500, maxHeight: 700),
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Политика конфиденциальности',
                        style: GoogleFonts.inter(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: context.textColor,
                        ),
                      ),
                    ),
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: context.surfaceColor,
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        onPressed: () => Navigator.pop(context),
                        icon: Icon(
                          Icons.close_rounded,
                          color: context.textSecondary,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Flexible(
                  child: Theme(
                    data: Theme.of(context).copyWith(
                      scrollbarTheme: ScrollbarThemeData(
                        thumbColor: WidgetStateProperty.all(
                          context.textSecondary.withOpacity(0.3),
                        ),
                        radius: const Radius.circular(10),
                        thickness: WidgetStateProperty.all(6),
                      ),
                    ),
                    child: Scrollbar(
                      thumbVisibility: true,
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.only(right: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildTermsSection(
                              context,
                              '1. Какие данные мы собираем',
                              'Имя, возраст, номер телефона, адреса доставки, данные платёжных карт (в зашифрованном виде), история заказов и сообщения с мастерами.',
                            ),
                            _buildTermsSection(
                              context,
                              '2. Зачем нужны данные',
                              'Для подбора мастера, проведения оплаты, доставки товаров, поддержки пользователей и улучшения качества сервиса.',
                            ),
                            _buildTermsSection(
                              context,
                              '3. Передача третьим лицам',
                              'Мы не продаём ваши данные. Передаём только мастерам в объёме, необходимом для выполнения заказа, и платёжным системам для проведения транзакций.',
                            ),
                            _buildTermsSection(
                              context,
                              '4. Хранение и защита',
                              'Данные хранятся на защищённых серверах. Используется шифрование, двухфакторная защита и регулярный аудит безопасности.',
                            ),
                            _buildTermsSection(
                              context,
                              '5. Ваши права',
                              'Вы можете запросить, изменить или удалить свои данные в любой момент через настройки или поддержку: support@masterchas.ru.',
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Последнее обновление: 1 января 2026 г.',
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                color: context.textSecondary.withOpacity(0.6),
                              ),
                            ),
                            const SizedBox(height: 8),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ).animate().scale(duration: 200.ms, curve: Curves.easeOutCubic);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bgColor,
      appBar: AppBar(
        backgroundColor: context.cardColor,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new,
            color: context.textColor,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          tr(
            context,
            ru: 'Помощь и поддержка',
            en: 'Help and support',
            tg: 'Кӯмак ва дастгирӣ',
          ),
          style: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: context.textColor,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Container(
          decoration: BoxDecoration(
            color: context.cardColor,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: context.dividerColor),
          ),
          child: Column(
            children: [
              _buildActionItem(
                context,
                Icons.chat_bubble_outline_rounded,
                'Чат с поддержкой',
                'Среднее время ответа — 5 мин',
                const Color(0xFF28a745),
                () => _showChatDialog(context),
              ),
              _buildDivider(context),
              _buildActionItem(
                context,
                Icons.help_outline_rounded,
                'Частые вопросы',
                'Ответы на популярные вопросы',
                Colors.blueGrey,
                () => _showFAQDialog(context),
              ),
              _buildDivider(context),
              _buildActionItem(
                context,
                Icons.phone_outlined,
                tr(
                  context,
                  ru: 'Позвонить в поддержку',
                  en: 'Call support',
                  tg: 'Ба дастгирӣ занг занед',
                ),
                '+7 800 555 35 35',
                Colors.blue,
                () {},
              ),
              _buildDivider(context),
              _buildActionItem(
                context,
                Icons.email_outlined,
                'Написать на email',
                'support@masterchas.ru',
                Colors.redAccent,
                () => _showEmailDialog(context),
              ),
              _buildDivider(context),
              _buildActionItem(
                context,
                Icons.description_outlined,
                'Условия использования',
                '',
                Colors.grey,
                () => _showTermsDialog(context),
              ),
              _buildDivider(context),
              _buildActionItem(
                context,
                Icons.security_rounded,
                'Политика конфиденциальности',
                '',
                Colors.blueAccent,
                () => _showPrivacyDialog(context),
              ),
            ],
          ),
        ),
      ),
    ).animate().fadeIn();
  }

  Widget _buildActionItem(
    BuildContext context,
    IconData icon,
    String title,
    String subtitle,
    Color iconColor,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: iconColor, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: context.textColor,
                    ),
                  ),
                  if (subtitle.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        color: context.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider(BuildContext context) => Divider(
    height: 1,
    color: context.dividerColor,
    indent: 84,
    endIndent: 20,
  );
}

// --- Booking Screen ---
class BookingScreen extends StatefulWidget {
  final _MasterData master;
  const BookingScreen({super.key, required this.master});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  String? _selectedTime;
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _commentController = TextEditingController();

  final List<String> _morningSlots = ['09:00', '10:00', '11:00', '12:00'];
  final List<String> _afternoonSlots = [
    '13:00',
    '14:00',
    '15:00',
    '16:00',
    '17:00',
  ];
  final List<String> _eveningSlots = ['18:00', '19:00', '20:00', '21:00'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bgColor,
      appBar: AppBar(
        backgroundColor: context.cardColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new,
            size: 20,
            color: context.textColor,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          tr(
            context,
            ru: 'Запись к мастеру',
            en: 'Book a master',
            tg: 'Сабт ба усто',
          ),
          style: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: context.textColor,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildMasterSmallCard(),
            const SizedBox(height: 30),
            Text(
              tr(
                context,
                ru: 'Выберите дату',
                en: 'Choose a date',
                tg: 'Санаро интихоб кунед',
              ),
              style: GoogleFonts.inter(
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),
            _buildCalendar(),
            const SizedBox(height: 30),
            Text(
              tr(
                context,
                ru: 'Выберите время',
                en: 'Choose a time',
                tg: 'Вақтро интихоб кунед',
              ),
              style: GoogleFonts.inter(
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),
            _buildTimeSlots(),
            const SizedBox(height: 30),
            Text(
              tr(
                context,
                ru: 'Адрес и детали',
                en: 'Address and details',
                tg: 'Суроға ва тафсилот',
              ),
              style: GoogleFonts.inter(
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),
            _buildInputs(),
            const SizedBox(height: 100),
          ],
        ),
      ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.05, end: 0),
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  Widget _buildMasterSmallCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: widget.master.avatarColor.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: widget.master.avatarColor.withOpacity(0.1)),
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: widget.master.avatarColor.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                widget.master.localizedInitials(context),
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.bold,
                  color: widget.master.avatarColor,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.master.localizedName(context),
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                widget.master.localizedSpecialty(context),
                style: GoogleFonts.inter(fontSize: 13, color: Colors.grey[600]),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCalendar() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.elevatedCardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: context.dividerColor),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _getMonthName(_selectedDate),
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left),
                    onPressed: () => setState(
                      () => _selectedDate = DateTime(
                        _selectedDate.year,
                        _selectedDate.month - 1,
                        1,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right),
                    onPressed: () => setState(
                      () => _selectedDate = DateTime(
                        _selectedDate.year,
                        _selectedDate.month + 1,
                        1,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children:
                [
                      tr(context, ru: 'Пн', en: 'Mon', tg: 'Дш'),
                      tr(context, ru: 'Вт', en: 'Tue', tg: 'Сш'),
                      tr(context, ru: 'Ср', en: 'Wed', tg: 'Чш'),
                      tr(context, ru: 'Чт', en: 'Thu', tg: 'Пш'),
                      tr(context, ru: 'Пт', en: 'Fri', tg: 'Ҷм'),
                      tr(context, ru: 'Сб', en: 'Sat', tg: 'Шн'),
                      tr(context, ru: 'Вс', en: 'Sun', tg: 'Як'),
                    ]
                    .map(
                      (d) => Text(
                        d,
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: context.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    )
                    .toList(),
          ),
          const SizedBox(height: 10),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
            ),
            itemCount: 42,
            itemBuilder: (context, index) {
              DateTime firstDayOfMonth = DateTime(
                _selectedDate.year,
                _selectedDate.month,
                1,
              );
              int offset = firstDayOfMonth.weekday - 1;
              int day = index + 1 - offset;

              if (day <= 0 ||
                  day >
                      DateTime(
                        _selectedDate.year,
                        _selectedDate.month + 1,
                        0,
                      ).day)
                return const SizedBox();

              bool isSelected = _selectedDate.day == day;
              bool isToday =
                  DateTime.now().day == day &&
                  DateTime.now().month == _selectedDate.month &&
                  DateTime.now().year == _selectedDate.year;

              return GestureDetector(
                onTap: () => setState(
                  () => _selectedDate = DateTime(
                    _selectedDate.year,
                    _selectedDate.month,
                    day,
                  ),
                ),
                child: Container(
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFF4CAF50)
                        : (isToday
                              ? const Color(0xFF4CAF50).withOpacity(0.1)
                              : Colors.transparent),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(
                      day.toString(),
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: isSelected
                            ? Colors.white
                            : (isToday
                                  ? const Color(0xFF4CAF50)
                                  : context.textColor),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTimeSlots() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _timeSection(
          tr(context, ru: 'Утро', en: 'Morning', tg: 'Субҳ'),
          _morningSlots,
        ),
        const SizedBox(height: 16),
        _timeSection(
          tr(context, ru: 'День', en: 'Afternoon', tg: 'Рӯз'),
          _afternoonSlots,
        ),
        const SizedBox(height: 16),
        _timeSection(
          tr(context, ru: 'Вечер', en: 'Evening', tg: 'Бегоҳ'),
          _eveningSlots,
        ),
      ],
    );
  }

  Widget _timeSection(String label, List<String> slots) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 13,
            color: context.textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: slots.map((time) {
            bool isSelected = _selectedTime == time;
            return GestureDetector(
              onTap: () => setState(() => _selectedTime = time),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? const Color(0xFF4CAF50)
                      : context.elevatedCardColor,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isSelected
                        ? const Color(0xFF4CAF50)
                        : context.dividerColor,
                  ),
                ),
                child: Text(
                  time,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected ? Colors.white : context.textColor,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildInputs() {
    return Column(
      children: [
        TextField(
          controller: _addressController,
          decoration: InputDecoration(
            hintText: tr(
              context,
              ru: 'Адрес выезда',
              en: 'Visit address',
              tg: 'Суроғаи хизмат',
            ),
            prefixIcon: const Icon(
              Icons.location_on_outlined,
              color: Color(0xFF4CAF50),
            ),
            filled: false,
            fillColor: Colors.transparent,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.all(18),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _commentController,
          maxLines: 3,
          decoration: InputDecoration(
            hintText: tr(
              context,
              ru: 'Комментарий (что нужно сделать)',
              en: 'Comment (what needs to be done)',
              tg: 'Шарҳ (чӣ бояд анҷом дода шавад)',
            ),
            prefixIcon: const Icon(
              Icons.edit_note_rounded,
              color: Color(0xFF4CAF50),
            ),
            filled: false,
            fillColor: Colors.transparent,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.all(18),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 34),
      decoration: BoxDecoration(
        color: context.cardColor,
        boxShadow: context.softShadow,
      ),
      child: ElevatedButton(
        onPressed: _selectedTime == null
            ? null
            : () {
                _showSuccessDialog();
              },
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF4CAF50),
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 54),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          elevation: 0,
        ),
        child: Text(
          _selectedTime == null
              ? tr(
                  context,
                  ru: 'Выберите время',
                  en: 'Select a time',
                  tg: 'Вақтро интихоб кунед',
                )
              : tr(
                  context,
                  ru: 'Записаться на $_selectedTime',
                  en: 'Book for $_selectedTime',
                  tg: 'Барои $_selectedTime фармоиш диҳед',
                ),
          style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: context.cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 20),
            Container(
              width: 80,
              height: 80,
              decoration: const BoxDecoration(
                color: Color(0xFFE8F5E9),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle_rounded,
                color: Color(0xFF4CAF50),
                size: 50,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              tr(
                context,
                ru: 'Запись подтверждена!',
                en: 'Booking confirmed!',
                tg: 'Фармоиш тасдиқ шуд!',
              ),
              style: GoogleFonts.inter(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: context.textColor,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              tr(
                context,
                ru: 'Мастер приедет в $_selectedTime по адресу:\n${_addressController.text.isEmpty ? "Ваш адрес" : _addressController.text}',
                en: 'Your master will arrive at $_selectedTime to:\n${_addressController.text.isEmpty ? "Your address" : _addressController.text}',
                tg: 'Усто соати $_selectedTime ба ин суроға меояд:\n${_addressController.text.isEmpty ? "Суроғаи шумо" : _addressController.text}',
              ),
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 14,
                color: context.textSecondary,
              ),
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: () {
                // РЎРѕР·РґР°РµРј РЅРѕвС‹Р№ С‡Р°С‚
                final chat = ChatData(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  masterPhone: widget.master.phone ?? 'unknown',
                  masterName: widget.master.localizedName(context),
                  masterImage:
                      'https://i.pravatar.cc/150?u=${widget.master.id.hashCode}',
                  lastMessage: tr(
                    context,
                    ru: 'Запись на $_selectedTime',
                    en: 'Booking for $_selectedTime',
                    tg: 'Фармоиш барои $_selectedTime',
                  ),
                  time: '${DateTime.now().hour}:${DateTime.now().minute}',
                  isPending: true,
                  serviceName: widget
                      .master
                      .specialty, // РСЃРїРѕР»СЊР·СѓРµРј СЃРїРµС†РёР°Р»СЊРЅРѕСЃС‚СЊ РєР°Рє РёРјСЏ СѓСЃР»СѓРіРё РґР»СЏ РїСЂРёРјРµСЂР°
                  servicePrice: MoneyFormat.format(
                    600,
                    context.read<AppSettings>().currency,
                    context.read<AppSettings>().locale.languageCode,
                  ),
                  orderStatus: 'moderation',
                  clientName: localizedCurrentDisplayName(context),
                  clientPhone: '+992900000000',
                  bookingDate:
                      '${_selectedDate.day} ${_getMonthName(_selectedDate)}',
                  bookingTime: _selectedTime,
                  bookingAddress: _addressController.text.isNotEmpty
                      ? _addressController.text
                      : tr(
                          context,
                          ru: 'Указанный адрес',
                          en: 'Provided address',
                          tg: 'Суроғаи нишоншуда',
                        ),
                );
                ChatStorage.addChat(chat);

                Navigator.pop(context); // Close dialog
                Navigator.pop(context); // Back to Master Detail

                // РџРµСЂРµРєР»СЋС‡Р°РµРј С‚Р°Р± РЅР° Р§Р°С‚С‹
                dashboardKey.currentState?.setIndex(2);

                // РџРµСЂРµС…РѕРґРёРј в РґРµС‚Р°Р»Рё С‡Р°С‚Р°
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ChatDetailScreen(
                      chatId: chat.id,
                      masterPhone: chat.masterPhone,
                      name: chat.masterName,
                      imageUrl: chat.masterImage,
                      isOnline: false,
                      initialMessages: const [],
                      orderStatus: chat.orderStatus,
                      serviceName: chat.serviceName,
                      servicePrice: chat.servicePrice,
                      bookingDate: chat.bookingDate,
                      bookingTime: chat.bookingTime,
                      clientName: chat.clientName,
                      isMaster: false,
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4CAF50),
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
              ),
              child: Text(
                tr(
                  context,
                  ru: 'Открыть чат',
                  en: 'Open chat',
                  tg: 'Кушодани чат',
                ),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getMonthName(DateTime date) {
    final months = [
      tr(context, ru: 'Январь', en: 'January', tg: 'Январ'),
      tr(context, ru: 'Февраль', en: 'February', tg: 'Феврал'),
      tr(context, ru: 'Март', en: 'March', tg: 'Март'),
      tr(context, ru: 'Апрель', en: 'April', tg: 'Апрел'),
      tr(context, ru: 'Май', en: 'May', tg: 'Май'),
      tr(context, ru: 'Июнь', en: 'June', tg: 'Июн'),
      tr(context, ru: 'Июль', en: 'July', tg: 'Июл'),
      tr(context, ru: 'Август', en: 'August', tg: 'Август'),
      tr(context, ru: 'Сентябрь', en: 'September', tg: 'Сентябр'),
      tr(context, ru: 'Октябрь', en: 'October', tg: 'Октябр'),
      tr(context, ru: 'Ноябрь', en: 'November', tg: 'Ноябр'),
      tr(context, ru: 'Декабрь', en: 'December', tg: 'Декабр'),
    ];
    return months[date.month - 1];
  }
}

// --- Orders Screen ---
class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          tr(
            context,
            ru: 'История заказов',
            en: 'Order history',
            tg: 'Таърихи фармоишҳо',
          ),
          style: GoogleFonts.inter(fontWeight: FontWeight.bold),
        ),
        backgroundColor: context.scaffoldBackgroundColor,
        elevation: 0,
        foregroundColor: context.textColor,
      ),
      body: ValueListenableBuilder<List<Order>>(
        valueListenable: GlobalState.ordersNotifier,
        builder: (context, orders, _) {
          if (orders.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.assignment_outlined,
                    size: 64,
                    color: context.hintColor.withOpacity(0.3),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'You have no orders yet',
                    style: GoogleFonts.inter(color: context.hintColor),
                  ),
                ],
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(24),
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final order = orders[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: context.cardColor,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.02),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.build_outlined,
                        color: Colors.blue,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            order.serviceName,
                            style: GoogleFonts.inter(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            order.date,
                            style: GoogleFonts.inter(
                              color: context.hintColor,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '${order.price} с.',
                          style: GoogleFonts.inter(
                            fontWeight: FontWeight.bold,
                            color: context.primaryColor,
                          ),
                        ),
                        Text(
                          order.status,
                          style: GoogleFonts.inter(
                            color: Colors.green,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: (index * 100).ms).slideX();
            },
          );
        },
      ),
    );
  }
}

// --- Favorites Screen ---
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          tr(context, ru: 'Избранное', en: 'Favorites', tg: 'Баргузидаҳо'),
          style: GoogleFonts.inter(fontWeight: FontWeight.bold),
        ),
        backgroundColor: context.scaffoldBackgroundColor,
        elevation: 0,
        foregroundColor: context.textColor,
      ),
      body: ValueListenableBuilder<Set<String>>(
        valueListenable: GlobalState.favoritesNotifier,
        builder: (context, favorites, _) {
          final favMasters = _allMasters
              .where((m) => favorites.contains(m.id))
              .toList();
          if (favMasters.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.favorite_border,
                    size: 64,
                    color: context.hintColor.withOpacity(0.3),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Список пуст',
                    style: GoogleFonts.inter(color: context.hintColor),
                  ),
                ],
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(24),
            itemCount: favMasters.length,
            itemBuilder: (context, index) {
              final master = favMasters[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: context.cardColor,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.02),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: master.avatarColor.withOpacity(0.1),
                    child: Text(
                      master.localizedInitials(context),
                      style: TextStyle(
                        color: master.avatarColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  title: Text(
                    master.localizedName(context),
                    style: GoogleFonts.inter(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    master.localizedSpecialty(context),
                    style: GoogleFonts.inter(color: context.hintColor),
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.favorite, color: Colors.red),
                    onPressed: () {
                      final current = Set<String>.from(
                        GlobalState.favoritesNotifier.value,
                      );
                      current.remove(master.id);
                      GlobalState.favoritesNotifier.value = current;
                    },
                  ),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => MasterDetailScreen(master: master),
                    ),
                  ),
                ),
              ).animate().fadeIn(delay: (index * 100).ms).slideX();
            },
          );
        },
      ),
    );
  }
}

// --- Payments Screen ---
class PaymentsScreen extends StatelessWidget {
  const PaymentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final List<PaymentRecord> payments = [
      PaymentRecord(
        id: 'p1',
        title: 'Оплата услуги: Электрика',
        amount: 120,
        date: '12 Май, 2024',
        icon: Icons.bolt,
      ),
      PaymentRecord(
        id: 'p2',
        title: 'Оплата услуги: Сантехника',
        amount: 85,
        date: '10 Май, 2024',
        icon: Icons.water_drop,
      ),
      PaymentRecord(
        id: 'p3',
        title: 'Оплата услуги: Клининг',
        amount: 150,
        date: '05 Май, 2024',
        icon: Icons.cleaning_services,
      ),
      PaymentRecord(
        id: 'p4',
        title: 'Пополнение баланса',
        amount: 500,
        date: '01 Май, 2024',
        icon: Icons.add_card,
      ),
    ];

    return Scaffold(
      backgroundColor: context.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Транзакции',
          style: GoogleFonts.inter(fontWeight: FontWeight.bold),
        ),
        backgroundColor: context.scaffoldBackgroundColor,
        elevation: 0,
        foregroundColor: context.textColor,
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(24),
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  context.primaryColor,
                  context.primaryColor.withOpacity(0.8),
                ],
              ),
              borderRadius: BorderRadius.circular(32),
              boxShadow: [
                BoxShadow(
                  color: context.primaryColor.withOpacity(0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              children: [
                Text(
                  'Общий баланс',
                  style: GoogleFonts.inter(color: Colors.white70, fontSize: 16),
                ),
                const SizedBox(height: 8),
                Text(
                  '1,250.00 c.',
                  style: GoogleFonts.inter(
                    color: Colors.white,
                    fontSize: 36,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ).animate().scale().fadeIn(),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              itemCount: payments.length,
              itemBuilder: (context, index) {
                final payment = payments[index];
                final isExpense = !payment.title.contains('Пополнение');
                return Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: context.cardColor,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.02),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: (isExpense ? Colors.red : Colors.green)
                                  .withOpacity(0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              payment.icon,
                              color: isExpense ? Colors.red : Colors.green,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  payment.title,
                                  style: GoogleFonts.inter(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                                Text(
                                  payment.date,
                                  style: GoogleFonts.inter(
                                    color: context.hintColor,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '${isExpense ? "-" : "+"}${payment.amount} c.',
                            style: GoogleFonts.inter(
                              fontWeight: FontWeight.bold,
                              color: isExpense ? Colors.red : Colors.green,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    )
                    .animate()
                    .fadeIn(delay: (index * 100).ms)
                    .slideY(begin: 0.2, end: 0);
              },
            ),
          ),
        ],
      ),
    );
  }
}

// --- Master Cabinet Screen ---
class MasterCabinetScreen extends StatefulWidget {
  final MasterData master;
  const MasterCabinetScreen({super.key, required this.master});

  @override
  State<MasterCabinetScreen> createState() => _MasterCabinetScreenState();
}

class _MasterCabinetScreenState extends State<MasterCabinetScreen> {
  bool isAcceptingOrders = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bgColor,
      appBar: AppBar(
        title: Text(
          'Кабинет мастера',
          style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        backgroundColor: context.cardColor,
        elevation: 0,
        foregroundColor: Colors.black,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Main Earnings Card ---
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF0E8A5E), Color(0xFF065F46)],
                ),
                borderRadius: BorderRadius.circular(32),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.account_balance_wallet_outlined,
                        color: Colors.white70,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Заработано в этом месяце',
                        style: GoogleFonts.inter(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '0 c.',
                        style: GoogleFonts.inter(
                          color: Colors.white,
                          fontSize: 36,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'АКТИВЕН',
                          style: GoogleFonts.inter(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(
                        Icons.trending_up,
                        color: Colors.white70,
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '+0 новых заказов',
                        style: GoogleFonts.inter(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(child: _buildMiniStat('0', 'Заказы')),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildMiniStat(
                          widget.master.rating.toString(),
                          'Рейтинг',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(child: _buildMiniStat('0', 'Отзывы')),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => setState(
                            () => isAcceptingOrders = !isAcceptingOrders,
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isAcceptingOrders
                                ? Colors.white.withOpacity(0.2)
                                : Colors.red.withOpacity(0.8),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                          ),
                          child: Text(
                            isAcceptingOrders ? 'Принимать заказы' : 'Отдыхаю',
                            style: GoogleFonts.inter(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {},
                          style: ElevatedButton.styleFrom(
                            backgroundColor: context.cardColor,
                            foregroundColor: const Color(0xFF0E8A5E),
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                          ),
                          child: Text(
                            'Вывести деньги',
                            style: GoogleFonts.inter(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),
            Builder(
              builder: (context) {
                final allChats = ChatStorage.getChats()
                    .where((c) => c.masterPhone == widget.master.phone)
                    .toList();
                final newOrders = allChats
                    .where((c) => c.orderStatus == 'waiting')
                    .toList();
                final activeOrders = allChats
                    .where((c) => c.orderStatus == 'accepted')
                    .toList();

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (newOrders.isNotEmpty) ...[
                      _buildSectionHeader(
                        Icons.inventory_2_outlined,
                        'Новые заказы · ${newOrders.length}',
                        color: const Color(0xFFF2994A),
                      ),
                      ...newOrders
                          .map((o) => _buildMasterOrderCard(o, isNew: true))
                          .toList(),
                      const SizedBox(height: 24),
                    ],
                    _buildSectionHeader(
                      Icons.calendar_today_outlined,
                      '${tr(context, ru: 'Сегодня', en: 'Today', tg: 'Имрӯз')} · ${activeOrders.length} ${tr(context, ru: 'активных', en: 'active', tg: 'фаъол')}',
                    ),
                    if (activeOrders.isEmpty)
                      _buildEmptyCard('Активных заказов нет')
                    else
                      ...activeOrders
                          .map((o) => _buildMasterOrderCard(o, isNew: false))
                          .toList(),
                  ],
                );
              },
            ),

            const SizedBox(height: 24),
            _buildSectionHeader(
              Icons.history_outlined,
              'История заказов · ${ChatStorage.getChats().where((c) => c.masterPhone == GlobalState.userPhone && c.orderStatus == 'completed').length}',
            ),
            _buildEmptyCard('Ещё нет завершённых заказов с отзывами'),

            const SizedBox(height: 32),
            _buildSmsNotifications(),

            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Мои услуги',
                  style: GoogleFonts.inter(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                TextButton.icon(
                  onPressed: () {},
                  icon: const Icon(
                    Icons.add,
                    size: 18,
                    color: Color(0xFF0E8A5E),
                  ),
                  label: Text(
                    'Добавить',
                    style: GoogleFonts.inter(
                      color: Color(0xFF0E8A5E),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.black12.withOpacity(0.05)),
              ),
              child: Column(
                children: widget.master.services.asMap().entries.map((entry) {
                  final index = entry.key;
                  final service = entry.value;
                  return Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0E8A5E).withOpacity(0.1),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.inventory_2_outlined,
                                color: Color(0xFF0E8A5E),
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    service.name,
                                    style: GoogleFonts.inter(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    service.category,
                                    style: GoogleFonts.inter(
                                      fontSize: 12,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              '${service.price} c.',
                              style: GoogleFonts.inter(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              icon: const Icon(
                                Icons.delete_outline,
                                color: Colors.red,
                                size: 20,
                              ),
                              onPressed: () {
                                // Р›РѕРіРёРєР° СѓРґР°Р»РµРЅРёСЏ
                                final currentCustom = MasterStorage.getServices(
                                  widget.master.phone,
                                );
                                currentCustom.removeWhere(
                                  (s) => s.name == service.name,
                                );
                                MasterStorage.saveServices(
                                  widget.master.phone,
                                  currentCustom,
                                );
                                setState(() {});
                              },
                            ),
                          ],
                        ),
                      ),
                      if (index != widget.master.services.length - 1)
                        const Divider(
                          height: 1,
                          indent: 70,
                          endIndent: 20,
                          color: Colors.black12,
                        ),
                    ],
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          AddServiceScreen(phone: widget.master.phone),
                    ),
                  );
                  setState(() {});
                },
                icon: const Icon(Icons.add),
                label: const Text('Добавить услугу'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF27AE60),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  elevation: 0,
                ),
              ),
            ),
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  Widget _buildMiniStat(String value, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: GoogleFonts.inter(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: GoogleFonts.inter(color: Colors.white70, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(
    IconData icon,
    String title, {
    Color color = Colors.black54,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 8),
          Text(
            title,
            style: GoogleFonts.inter(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyCard(String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.black12.withOpacity(0.05)),
      ),
      child: Center(
        child: Text(
          text,
          style: GoogleFonts.inter(color: Colors.black38, fontSize: 14),
        ),
      ),
    );
  }

  Widget _buildMasterOrderCard(ChatData order, {required bool isNew}) {
    return InkWell(
      onTap: () {
        if (!isNew) {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => ChatDetailScreen(
                chatId: order.id,
                masterPhone: order.masterPhone,
                name: order.clientName ?? "Client",
                imageUrl:
                    'https://i.pravatar.cc/150?u=${(order.clientName ?? "Client").hashCode}',
                isOnline: true,
                initialMessages: const [],
                orderStatus: order.orderStatus,
                serviceName: order.serviceName,
                servicePrice: order.servicePrice,
                bookingDate: order.bookingDate,
                bookingTime: order.bookingTime,
                clientName: order.clientName,
                isMaster: true,
              ),
            ),
          );
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isNew
                ? const Color(0xFFFFECB3)
                : Colors.black12.withOpacity(0.05),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  order.serviceName ?? context.l10n.orderServiceGeneric,
                  style: GoogleFonts.inter(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (isNew)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF8E1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      'New',
                      style: TextStyle(
                        color: Color(0xFFF2994A),
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  )
                else
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F5E9),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      'Active',
                      style: TextStyle(
                        color: Color(0xFF4CAF50),
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              '${order.clientName ?? "Client"} · ${order.bookingAddress ?? "Address not specified"}',
              style: GoogleFonts.inter(fontSize: 14, color: Colors.grey[700]),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${order.servicePrice ?? ""} · ${order.bookingDate ?? ""} at ${order.bookingTime ?? ""}',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF0E8A5E),
                  ),
                ),
                if (isNew)
                  Row(
                    children: [
                      TextButton(
                        onPressed: () => _showRejectMasterDialog(order),
                        style: TextButton.styleFrom(
                          foregroundColor: const Color(0xFFF44336),
                        ),
                        child: const Text('Reject'),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton.icon(
                        onPressed: () {
                          final timeStr =
                              '${DateTime.now().hour.toString().padLeft(2, '0')}:${DateTime.now().minute.toString().padLeft(2, '0')}';
                          final welcomeMsg = ChatMessageData(
                            text:
                                'Hello! I accepted your order "${order.serviceName ?? context.l10n.orderServiceGeneric}". I will be there on ${order.bookingDate ?? "soon"} at ${order.bookingTime ?? ""}.',
                            time: timeStr,
                            isMine: true, // РћС‚ РјР°СЃС‚РµСЂР°
                          );

                          final updated = order.copyWith(
                            orderStatus: 'accepted',
                            lastMessage: welcomeMsg.text,
                            time: timeStr,
                            messages: [welcomeMsg],
                          );
                          ChatStorage.updateChat(updated);
                          setState(() {});
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => ChatDetailScreen(
                                chatId: order.id,
                                masterPhone: order.masterPhone,
                                name: order.clientName ?? "Client",
                                imageUrl:
                                    'https://i.pravatar.cc/150?u=${(order.clientName ?? "Client").hashCode}',
                                isOnline: true,
                                initialMessages: const [],
                                orderStatus: 'accepted',
                                serviceName: order.serviceName,
                                servicePrice: order.servicePrice,
                                bookingDate: order.bookingDate,
                                bookingTime: order.bookingTime,
                                clientName: order.clientName,
                                isMaster: true,
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.check_circle_outline, size: 18),
                        label: const Text('Accept'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0E8A5E),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showRejectMasterDialog(ChatData order) {
    final TextEditingController reasonController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Rejection reason'),
        content: TextField(
          controller: reasonController,
          decoration: const InputDecoration(hintText: 'Specify the reason...'),
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (reasonController.text.isNotEmpty) {
                final updated = order.copyWith(
                  orderStatus: 'rejected',
                  rejectReason: reasonController.text,
                );
                ChatStorage.updateChat(updated);
                Navigator.pop(context);
                setState(() {});
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFF44336),
            ),
            child: const Text('Reject'),
          ),
        ],
      ),
    );
  }

  Widget _buildSmsNotifications() {
    final allNotifications = NotificationStorage.getNotifications();
    // Р¤РёР»СЊС‚СЂСѓРµРј СѓвРµРґРѕРјР»РµРЅРёСЏ РґР»СЏ С‚РµРєСѓС‰РµРіРѕ РјР°СЃС‚РµСЂР°
    final myNotifications = allNotifications
        .where(
          (n) =>
              n.title == 'SMS to master' &&
              n.body.contains(widget.master.localizedName(context)),
        )
        .toList();

    if (myNotifications.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(Icons.sms_outlined, 'SMS notifications'),
        const SizedBox(height: 12),
        ...myNotifications.map((n) => _buildSmsCard(n)).toList(),
      ],
    );
  }

  Widget _buildSmsCard(SystemNotification notification) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFF3E5F5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Stack(
              children: [
                const Icon(
                  Icons.mail_outline_rounded,
                  color: Color(0xFF9C27B0),
                  size: 24,
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.arrow_downward_rounded,
                      color: Color(0xFFE91E63),
                      size: 10,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  notification.title,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  notification.body,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: const Color(0xFF636E72),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// --- Add Service Screen ---
// --- Admin Cabinet Screen ---
// --- Admin Orders Screen ---
class AdminOrdersScreen extends StatefulWidget {
  const AdminOrdersScreen({super.key});

  @override
  State<AdminOrdersScreen> createState() => _AdminOrdersScreenState();
}

class _AdminOrdersScreenState extends State<AdminOrdersScreen> {
  String selectedFilter = 'Все';
  String selectedMaster = 'Все мастера';
  final List<String> filters = [
    'Все',
    'Under review',
    'Одобрен',
    'В работе',
    'Завершён',
    'С отзывом',
    'Отклонен',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bgColor,
      appBar: AppBar(
        title: Text(
          'Все заказы',
          style: GoogleFonts.inter(
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: const Color(0xFF1A1C1E),
          ),
        ),
        backgroundColor: context.cardColor,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.black,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Search and Filters
            Container(
              color: Colors.white,
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Search Bar
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F3F4),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: 'Search by service, client, or master',
                        hintStyle: GoogleFonts.inter(
                          color: Colors.grey[500],
                          fontSize: 14,
                        ),
                        icon: Icon(
                          Icons.search_rounded,
                          color: Colors.grey[500],
                        ),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Filter Chips
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: filters
                          .map((f) => _buildFilterChip(f))
                          .toList(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Dropdowns
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F3F4),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: selectedMaster,
                              isExpanded: true,
                              items:
                                  [
                                        'Все мастера',
                                        ...mastersDatabase.map(
                                          (m) => m.localizedName(context),
                                        ),
                                      ]
                                      .map(
                                        (e) => DropdownMenuItem(
                                          value: e,
                                          child: Text(
                                            e,
                                            style: GoogleFonts.inter(
                                              fontSize: 13,
                                              color: const Color(0xFF1A1C1E),
                                            ),
                                          ),
                                        ),
                                      )
                                      .toList(),
                              onChanged: (val) {
                                if (val != null)
                                  setState(() => selectedMaster = val);
                              },
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F3F4),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'ДД.ММ.ГГГГ',
                                style: GoogleFonts.inter(
                                  fontSize: 13,
                                  color: Colors.grey[600],
                                ),
                              ),
                              Icon(
                                Icons.calendar_today_rounded,
                                size: 16,
                                color: Colors.grey[600],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // List of Orders
            Builder(
              builder: (context) {
                final allChats = ChatStorage.getChats();
                final orders = allChats.where((c) {
                  if (selectedFilter == 'Under review' &&
                      c.orderStatus != 'moderation')
                    return false;
                  if (selectedFilter == 'В работе' &&
                      c.orderStatus != 'accepted')
                    return false;
                  if (selectedFilter == 'Отклонен' &&
                      c.orderStatus != 'rejected')
                    return false;
                  if (selectedMaster != 'Все мастера' &&
                      c.masterName != selectedMaster)
                    return false;
                  return true;
                }).toList();

                if (orders.isEmpty) {
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.02),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.inventory_2_outlined,
                          size: 40,
                          color: Color(0xFF43734F),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Заказов не найдено. Измените фильтры.',
                          style: GoogleFonts.inter(
                            color: Colors.grey[600],
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 8,
                      ),
                      child: Row(
                        children: [
                          Text(
                            'Заказы · ${orders.length}',
                            style: GoogleFonts.inter(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    ...orders.map((order) => _buildOrderItem(order)).toList(),
                  ],
                );
              },
            ),

            const SizedBox(height: 20),

            // Revenue Chart
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(32),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Выручка',
                        style: GoogleFonts.inter(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F3F4),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            _buildMiniTab(
                              tr(
                                context,
                                ru: 'Сегодня',
                                en: 'Today',
                                tg: 'Имрӯз',
                              ),
                              true,
                            ),
                            _buildMiniTab(
                              tr(
                                context,
                                ru: 'Неделя',
                                en: 'Week',
                                tg: 'Ҳафта',
                              ),
                              false,
                            ),
                            _buildMiniTab(
                              tr(context, ru: 'Месяц', en: 'Month', tg: 'Моҳ'),
                              false,
                            ),
                            _buildMiniTab('Год', false),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 30),
                  SizedBox(
                    height: 160,
                    width: double.infinity,
                    child: CustomPaint(painter: LineChartPainter()),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '0',
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      color: Colors.black26,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label) {
    final isSelected = selectedFilter == label;
    return GestureDetector(
      onTap: () => setState(() => selectedFilter = label),
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF27AE60) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF27AE60)
                : const Color(0xFFEEEEEE),
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.inter(
            color: isSelected ? Colors.white : const Color(0xFF1A1C1E),
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildOrderItem(ChatData order) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  order.masterImage,
                  width: 48,
                  height: 48,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    width: 48,
                    height: 48,
                    color: const Color(0xFFE8F5E9),
                    child: const Icon(
                      Icons.person,
                      color: Color(0xFF4CAF50),
                      size: 24,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          order.serviceName ?? context.l10n.orderServiceGeneric,
                          style: GoogleFonts.inter(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (order.orderStatus == 'moderation')
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF8E1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'Under review',
                              style: TextStyle(
                                color: Color(0xFFF2994A),
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          )
                        else if (order.orderStatus == 'waiting')
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE3F2FD),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'Ждёт мастера',
                              style: TextStyle(
                                color: Color(0xFF2196F3),
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          )
                        else if (order.orderStatus == 'accepted')
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE8F5E9),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'В работе',
                              style: TextStyle(
                                color: Color(0xFF4CAF50),
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          )
                        else if (order.orderStatus == 'rejected')
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFEBEE),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'Отклонен',
                              style: TextStyle(
                                color: Color(0xFFF44336),
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Мастер: ${order.masterName} · ${order.servicePrice ?? ""}',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${order.clientName ?? "Client"} · ${order.bookingDate ?? "Soon"} at ${order.bookingTime ?? ""}',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (order.orderStatus == 'moderation') ...[
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      final updated = order.copyWith(
                        orderStatus: order.isProductOrder
                            ? 'accepted'
                            : 'waiting',
                      );
                      ChatStorage.updateChat(updated);

                      // РћС‚РїСЂР°вРєР° СѓвРµРґРѕРјР»РµРЅРёСЏ РїРѕР»СЊР·РѕвР°С‚РµР»СЋ
                      if (order.isProductOrder) {
                        NotificationStorage.addNotification(
                          'Заказ одобрен',
                          'Ваш заказ одобрен, будет в течение дня.',
                        );
                      } else {
                        NotificationStorage.addNotification(
                          'Заказ одобрен',
                          'Ваш заказ на услугу "${order.serviceName}" одобрен!',
                        );
                      }

                      setState(() {});
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF27AE60),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    child: const Text('✓ Одобрить'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _showRejectDialog(order),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFFEBEE),
                      foregroundColor: const Color(0xFFF44336),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    child: const Text('⊘ Отклонить'),
                  ),
                ),
              ],
            ),
          ] else if (order.orderStatus == 'rejected' &&
              order.rejectReason != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F3F4),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.info_outline_rounded,
                    color: Color(0xFFF44336),
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Причина отказа: ${order.rejectReason}',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: Colors.grey[800],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _showRejectDialog(ChatData order) {
    final TextEditingController reasonController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Причина отклонения'),
        content: TextField(
          controller: reasonController,
          decoration: const InputDecoration(hintText: 'Укажите причину...'),
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () {
              if (reasonController.text.isNotEmpty) {
                final updated = order.copyWith(
                  orderStatus: 'rejected',
                  rejectReason: reasonController.text,
                );
                ChatStorage.updateChat(updated);

                // РћС‚РїСЂР°вРєР° СѓвРµРґРѕРјР»РµРЅРёСЏ РѕР± РѕС‚РєР»РѕРЅРµРЅРёРё
                NotificationStorage.addNotification(
                  'Заказ отклонен',
                  order.isProductOrder
                      ? 'Ваш заказ отклонён.'
                      : 'Ваш заказ на услугу отклонен: ${reasonController.text}',
                );

                Navigator.pop(context);
                setState(() {});
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFF44336),
            ),
            child: const Text('Отклонить'),
          ),
        ],
      ),
    );
  }

  Widget _buildMiniTab(String label, bool isActive) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isActive ? Colors.white : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        boxShadow: isActive
            ? [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4)]
            : null,
      ),
      child: Text(
        label,
        style: GoogleFonts.inter(
          fontSize: 11,
          fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
          color: isActive ? const Color(0xFF27AE60) : Colors.black45,
        ),
      ),
    );
  }
}

// --- Admin Masters Screen ---
class AdminMastersScreen extends StatefulWidget {
  const AdminMastersScreen({super.key});

  @override
  State<AdminMastersScreen> createState() => _AdminMastersScreenState();

  static void showAddMasterDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final specCtrl = TextEditingController();
    final expCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    final cityCtrl = TextEditingController();
    final photoCtrl = TextEditingController();
    final aboutCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.9,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          children: [
            const SizedBox(height: 16),
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Новый мастер',
                  style: GoogleFonts.inter(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF1A1C1E),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F3F4),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.close_rounded, size: 20),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildInputLabel('ИМЯ И ФАМИЛИЯ'),
                    _buildInputField(nameCtrl, 'Иван Петров'),
                    const SizedBox(height: 20),
                    _buildInputLabel('ТЕЛЕФОН'),
                    _buildInputField(phoneCtrl, '+7 999 000 00 00'),
                    const SizedBox(height: 20),
                    _buildInputLabel('СПЕЦИАЛЬНОСТЬ'),
                    _buildInputField(specCtrl, 'Электрик'),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildInputLabel('ОПЫТ'),
                              _buildInputField(expCtrl, '5 лет'),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildInputLabel('ЦЕНА ОТ'),
                              _buildInputField(priceCtrl, '1 500 ₽'),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    _buildInputLabel('РАЙОН / ГОРОД'),
                    _buildInputField(cityCtrl, 'Москва, ЦАО'),
                    const SizedBox(height: 20),
                    _buildInputLabel('ФОТО (URL)'),
                    _buildInputField(photoCtrl, 'https://...'),
                    const SizedBox(height: 20),
                    _buildInputLabel('ОПИСАНИЕ'),
                    _buildInputField(aboutCtrl, 'О мастерие', maxLines: 4),
                    const SizedBox(height: 32),
                    ElevatedButton(
                      onPressed: () {
                        if (nameCtrl.text.isEmpty) return;
                        final newMaster = MasterData(
                          id: 'm_${DateTime.now().millisecondsSinceEpoch}',
                          name: nameCtrl.text,
                          specialty: specCtrl.text,
                          phone: phoneCtrl.text,
                          pin: '1234',
                          rating: 5.0,
                          city: cityCtrl.text,
                          experience: expCtrl.text,
                          price:
                              int.tryParse(
                                priceCtrl.text.replaceAll(
                                  RegExp(r'[^0-9]'),
                                  '',
                                ),
                              ) ??
                              0,
                          about: aboutCtrl.text,
                          services: [],
                        );
                        final currentList = List<MasterData>.from(
                          GlobalState.mastersNotifier.value,
                        );
                        currentList.insert(0, newMaster);
                        GlobalState.mastersNotifier.value = currentList;
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Мастер успешно добавлен'),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF27AE60),
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 56),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        'Добавить',
                        style: GoogleFonts.inter(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _buildInputLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        label,
        style: GoogleFonts.inter(
          fontSize: 12,
          fontWeight: FontWeight.w800,
          color: Colors.grey[600],
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  static Widget _buildInputField(
    TextEditingController ctrl,
    String hint, {
    int maxLines = 1,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF1F3F4),
        borderRadius: BorderRadius.circular(16),
      ),
      child: TextField(
        controller: ctrl,
        maxLines: maxLines,
        style: GoogleFonts.inter(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: const Color(0xFF1A1C1E),
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: GoogleFonts.inter(color: Colors.grey[400], fontSize: 15),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
          border: InputBorder.none,
        ),
      ),
    );
  }
}

class _AdminMastersScreenState extends State<AdminMastersScreen> {
  String searchQuery = "";

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<MasterData>>(
      valueListenable: GlobalState.mastersNotifier,
      builder: (context, masters, _) {
        final filteredMasters = masters
            .where(
              (m) =>
                  m.name.toLowerCase().contains(searchQuery.toLowerCase()) ||
                  m.specialty.toLowerCase().contains(searchQuery.toLowerCase()),
            )
            .toList();

        return Scaffold(
          backgroundColor: context.bgColor,
          appBar: AppBar(
            title: Text(
              'Мастера',
              style: GoogleFonts.inter(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: const Color(0xFF1A1C1E),
              ),
            ),
            backgroundColor: context.cardColor,
            elevation: 0,
            centerTitle: true,
            leading: IconButton(
              icon: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: Colors.black,
                size: 20,
              ),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              Container(
                margin: const EdgeInsets.only(right: 16),
                decoration: const BoxDecoration(
                  color: Color(0xFF27AE60),
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  icon: const Icon(
                    Icons.person_add_alt_1_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                  onPressed: () =>
                      AdminMastersScreen.showAddMasterDialog(context),
                ),
              ),
            ],
          ),
          body: Column(
            children: [
              // Search Bar
              Container(
                color: Colors.white,
                padding: const EdgeInsets.all(16),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F3F4),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: TextField(
                    onChanged: (val) => setState(() => searchQuery = val),
                    decoration: InputDecoration(
                      hintText: 'Search master',
                      hintStyle: GoogleFonts.inter(
                        color: Colors.grey[500],
                        fontSize: 14,
                      ),
                      icon: Icon(Icons.search_rounded, color: Colors.grey[500]),
                      border: InputBorder.none,
                    ),
                  ),
                ),
              ),

              // Masters List
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filteredMasters.length,
                  itemBuilder: (context, index) {
                    final m = filteredMasters[index];
                    return _buildMasterTile(context, m);
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  static Widget _buildInputField(
    TextEditingController ctrl,
    String hint, {
    int maxLines = 1,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF1F3F4),
        borderRadius: BorderRadius.circular(16),
      ),
      child: TextField(
        controller: ctrl,
        maxLines: maxLines,
        style: GoogleFonts.inter(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: const Color(0xFF1A1C1E),
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: GoogleFonts.inter(color: Colors.grey[400], fontSize: 15),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
          border: InputBorder.none,
        ),
      ),
    );
  }

  Widget _buildMasterTile(BuildContext context, MasterData m) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Avatar
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: Colors.grey[100],
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                m.name[0],
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  m.name,
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF1A1C1E),
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Text(
                      m.specialty,
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.star_rounded,
                      color: Colors.orange,
                      size: 14,
                    ),
                    const SizedBox(width: 2),
                    Text(
                      m.rating.toString(),
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF1A1C1E),
                      ),
                    ),
                    Text(
                      ' · ${(m.rating * 25).toInt()} отз.',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Status Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F5E9),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'Активен',
              style: GoogleFonts.inter(
                color: const Color(0xFF2E7D32),
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(
              Icons.delete_outline_rounded,
              color: Color(0xFFEB5757),
              size: 22,
            ),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text(
                    'Удалить мастера?',
                    style: GoogleFonts.inter(fontWeight: FontWeight.bold),
                  ),
                  content: Text(
                    'Вы уверены, что хотите удалить мастера ${m.name}?',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Отмена'),
                    ),
                    TextButton(
                      onPressed: () {
                        final currentList = List<MasterData>.from(
                          GlobalState.mastersNotifier.value,
                        );
                        currentList.removeWhere((item) => item.id == m.id);
                        GlobalState.mastersNotifier.value = currentList;
                        Navigator.pop(context);
                      },
                      child: const Text(
                        'Удалить',
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

// --- Admin Revenue Screen ---
class AdminRevenueScreen extends StatefulWidget {
  const AdminRevenueScreen({super.key});

  @override
  State<AdminRevenueScreen> createState() => _AdminRevenueScreenState();
}

class _AdminRevenueScreenState extends State<AdminRevenueScreen> {
  String selectedPeriod = 'День';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bgColor,
      appBar: AppBar(
        title: Text(
          'Выручка',
          style: GoogleFonts.inter(
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: const Color(0xFF1A1C1E),
          ),
        ),
        backgroundColor: context.cardColor,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.black,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Revenue Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFF27AE60),
                borderRadius: BorderRadius.circular(32),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Всего за период',
                    style: GoogleFonts.inter(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '0 ₽',
                    style: GoogleFonts.inter(
                      color: Colors.white,
                      fontSize: 36,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(
                        Icons.trending_up_rounded,
                        color: Colors.white,
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '+0% к прошлому периоду',
                        style: GoogleFonts.inter(
                          color: Colors.white.withOpacity(0.9),
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Chart Card
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(32),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.bar_chart_rounded,
                            color: Color(0xFF27AE60),
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'График',
                            style: GoogleFonts.inter(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF1A1C1E),
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F3F4),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: ['День', 'Неделя', 'Месяц']
                              .map(
                                (p) => GestureDetector(
                                  onTap: () =>
                                      setState(() => selectedPeriod = p),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: selectedPeriod == p
                                          ? Colors.white
                                          : Colors.transparent,
                                      borderRadius: BorderRadius.circular(8),
                                      boxShadow: selectedPeriod == p
                                          ? [
                                              BoxShadow(
                                                color: Colors.black.withOpacity(
                                                  0.05,
                                                ),
                                                blurRadius: 4,
                                              ),
                                            ]
                                          : [],
                                    ),
                                    child: Text(
                                      p,
                                      style: GoogleFonts.inter(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: selectedPeriod == p
                                            ? const Color(0xFF27AE60)
                                            : Colors.grey[500],
                                      ),
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 40),
                  // Placeholder for Chart
                  SizedBox(
                    height: 200,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Center(
                            child: Text(
                              'Нет данных для отображения',
                              style: GoogleFonts.inter(
                                color: Colors.grey[300],
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ),
                        const Divider(height: 1),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: ['00', '04', '08', '12', '16', '20']
                              .map(
                                (t) => Text(
                                  t,
                                  style: GoogleFonts.inter(
                                    fontSize: 12,
                                    color: Colors.grey[400],
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Bottom Cards
            Row(
              children: [
                Expanded(child: _buildSmallStatCard('Средний чек', '0 ₽')),
                const SizedBox(width: 16),
                Expanded(child: _buildSmallStatCard('Комиссия 15%', '0 ₽')),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSmallStatCard(String label, String value) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 13,
              color: Colors.grey[500],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF1A1C1E),
            ),
          ),
        ],
      ),
    );
  }
}

class AdminCabinetScreen extends StatefulWidget {
  final AdminEntry admin;
  const AdminCabinetScreen({super.key, required this.admin});

  @override
  State<AdminCabinetScreen> createState() => _AdminCabinetScreenState();

  static void showAddProductDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    final discountCtrl = TextEditingController();
    final catCtrl = TextEditingController();
    final brandCtrl = TextEditingController();
    final stockCtrl = TextEditingController();
    final photoCtrl = TextEditingController();
    final descCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.9,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          children: [
            const SizedBox(height: 16),
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Новый товар',
                  style: GoogleFonts.inter(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF1A1C1E),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F3F4),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.close_rounded, size: 20),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AdminMastersScreen._buildInputLabel('НАЗВАНИЕ'),
                    AdminMastersScreen._buildInputField(
                      nameCtrl,
                      'Шуруповёрт BERALI',
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AdminMastersScreen._buildInputLabel('ЦЕНА'),
                              AdminMastersScreen._buildInputField(
                                priceCtrl,
                                '5 990 ₽',
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AdminMastersScreen._buildInputLabel('СКИДКА %'),
                              AdminMastersScreen._buildInputField(
                                discountCtrl,
                                '10',
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AdminMastersScreen._buildInputLabel('КАТЕГОРИЯ'),
                              AdminMastersScreen._buildInputField(
                                catCtrl,
                                'Электроинструмент',
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AdminMastersScreen._buildInputLabel('БРЕНД'),
                              AdminMastersScreen._buildInputField(
                                brandCtrl,
                                'BERALI',
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    AdminMastersScreen._buildInputLabel('ОСТАТОК НА СКЛАДЕ'),
                    AdminMastersScreen._buildInputField(stockCtrl, '25'),
                    const SizedBox(height: 20),
                    AdminMastersScreen._buildInputLabel('ФОТО (URL)'),
                    AdminMastersScreen._buildInputField(
                      photoCtrl,
                      'https://...',
                    ),
                    const SizedBox(height: 20),
                    AdminMastersScreen._buildInputLabel('ОПИСАНИЕ'),
                    AdminMastersScreen._buildInputField(
                      descCtrl,
                      'Характеристики и комплектация',
                      maxLines: 4,
                    ),
                    const SizedBox(height: 32),
                    ElevatedButton(
                      onPressed: () {
                        if (nameCtrl.text.isEmpty) return;
                        final newProduct = {
                          'id': 'p_${DateTime.now().millisecondsSinceEpoch}',
                          'name': nameCtrl.text,
                          'price': priceCtrl.text,
                          'discount': discountCtrl.text,
                          'category': catCtrl.text,
                          'brand': brandCtrl.text,
                          'stock': stockCtrl.text,
                          'photo': photoCtrl.text,
                          'desc': descCtrl.text,
                        };
                        final currentList = List<Map<String, dynamic>>.from(
                          GlobalState.productsNotifier.value,
                        );
                        currentList.insert(0, newProduct);
                        GlobalState.productsNotifier.value = currentList;
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Товар успешно добавлен'),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF27AE60),
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 56),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        'Добавить',
                        style: GoogleFonts.inter(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AdminCabinetScreenState extends State<AdminCabinetScreen> {
  int moderationCount = 0;

  @override
  void initState() {
    super.initState();
    GlobalState.initPersistedData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bgColor,
      appBar: AppBar(
        title: Text(
          'Панель администратора',
          style: GoogleFonts.inter(
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: const Color(0xFF1A1C1E),
          ),
        ),
        backgroundColor: context.cardColor,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.black,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome Card
            _buildWelcomeCard(),
            const SizedBox(height: 24),

            // Stats Grid
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 1.2,
              children: [
                GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const AdminOrdersScreen(),
                    ),
                  ),
                  child: _buildStatCard(
                    Icons.inventory_2_outlined,
                    ChatStorage.getChats().length.toString(),
                    'Заказов',
                    const Color(0xFF27AE60),
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const AdminMastersScreen(),
                    ),
                  ),
                  child: ValueListenableBuilder<List<MasterData>>(
                    valueListenable: GlobalState.mastersNotifier,
                    builder: (context, masters, _) => _buildStatCard(
                      Icons.people_alt_outlined,
                      masters.length.toString(),
                      'Мастеров',
                      const Color(0xFF27AE60),
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const AdminRevenueScreen(),
                    ),
                  ),
                  child: _buildStatCard(
                    Icons.trending_up_rounded,
                    '${ChatStorage.getChats().length * 600} ₽',
                    'Выручка',
                    const Color(0xFF27AE60),
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const AdminRatingScreen(),
                    ),
                  ),
                  child: _buildStatCard(
                    Icons.star_outline_rounded,
                    '4.9',
                    'Рейтинг',
                    const Color(0xFF27AE60),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Quick Actions
            Row(
              children: [
                Expanded(
                  child: _buildQuickActionCard(
                    Icons.person_add_alt_1_rounded,
                    'Добавить мастера',
                    'Новый исполнитель',
                    const Color(0xFFE8F5E9),
                    const Color(0xFF27AE60),
                    () => AdminMastersScreen.showAddMasterDialog(context),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildQuickActionCard(
                    Icons.add_box_rounded,
                    'Добавить товар',
                    'В магазин',
                    const Color(0xFFFFF4E5),
                    const Color(0xFFFF9800),
                    () => AdminCabinetScreen.showAddProductDialog(context),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),

            // Moderation Section
            if (moderationCount > 0) ...[
              _buildSectionHeader('Заказы на модерации · $moderationCount'),
              const SizedBox(height: 16),
              _buildOrderModerationCard(),
              const SizedBox(height: 32),
            ],

            // Applications Section
            ValueListenableBuilder<List<MasterApplication>>(
              valueListenable: GlobalState.applicationsNotifier,
              builder: (context, apps, _) {
                if (apps.isEmpty) return const SizedBox.shrink();
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionHeader('Заявки мастеров · ${apps.length}'),
                    const SizedBox(height: 16),
                    ...apps.map(
                      (app) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _buildMasterApplicationCard(app),
                      ),
                    ),
                    const SizedBox(height: 28),
                  ],
                );
              },
            ),
            const SizedBox(height: 12),

            // Promo Codes Section
            _buildPromoCodesSection(),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildPromoCodesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeaderWithIcon(
          Icons.confirmation_num_outlined,
          'Промокоды',
        ),
        const SizedBox(height: 16),
        const _PromoManagerCard(),
      ],
    );
  }

  Widget _buildSectionHeaderWithIcon(IconData icon, String title) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFFE02424), size: 20),
        const SizedBox(width: 8),
        Text(
          title,
          style: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF1A1C1E),
          ),
        ),
      ],
    );
  }

  Widget _buildWelcomeCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF27AE60),
        borderRadius: BorderRadius.circular(32),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.verified_user_outlined,
                color: Colors.white,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Administrator',
                style: GoogleFonts.inter(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Welcome!',
            style: GoogleFonts.inter(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Orders under review: $moderationCount',
            style: GoogleFonts.inter(
              color: Colors.white.withOpacity(0.9),
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(
    IconData icon,
    String value,
    String label,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: color, size: 24),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: GoogleFonts.inter(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF1A1C1E),
                ),
              ),
              Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 13,
                  color: Colors.grey[500],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: GoogleFonts.inter(
        fontSize: 18,
        fontWeight: FontWeight.w800,
        color: const Color(0xFF1A1C1E),
      ),
    );
  }

  Widget _buildOrderModerationCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.network(
                  'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?q=80&w=100&auto=format&fit=crop',
                  width: 56,
                  height: 56,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    width: 56,
                    height: 56,
                    color: Colors.grey[200],
                    child: const Icon(Icons.person),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Outlet replacement',
                      style: GoogleFonts.inter(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF1A1C1E),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Master: Mikhail Sokolov · 600',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Ivan Petrov · May 5 at 11:00',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on,
                          color: Color(0xFFEB5757),
                          size: 14,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            '12 Tverskaya St, Apt 45',
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              color: Colors.grey[500],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _buildActionButton(
                  'Approve',
                  const Color(0xFF27AE60),
                  Colors.white,
                  () {
                    setState(() => moderationCount--);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Order approved')),
                    );
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildActionButton(
                  'Reject',
                  const Color(0xFFFDE8E8),
                  const Color(0xFFE02424),
                  () {
                    setState(() => moderationCount--);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Order rejected')),
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMasterApplicationCard(MasterApplication app) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F3F4),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    app.name[0],
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      app.name,
                      style: GoogleFonts.inter(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF1A1C1E),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${app.specialty} · Опыт ${app.experience}',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    app.date,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: Colors.grey[500],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    app.phone,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF27AE60),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: _buildActionButton(
                  'Одобрить',
                  const Color(0xFF27AE60),
                  Colors.white,
                  () {
                    // РћРґРѕР±СЂРµРЅРёРµ: РґРѕР±Р°вР»СЏРµРј в РјР°СЃС‚РµСЂР°
                    final newMaster = MasterData(
                      id: 'm_app_${app.id}',
                      name: app.name,
                      specialty: app.specialty,
                      phone: app.phone,
                      pin: '1234',
                      rating: 5.0,
                      city: 'Москва',
                      experience: app.experience,
                      price: 2000,
                      about: 'Новый мастер через систему заявок',
                      services: [],
                    );

                    final currentMasters = List<MasterData>.from(
                      GlobalState.mastersNotifier.value,
                    );
                    currentMasters.insert(0, newMaster);
                    GlobalState.mastersNotifier.value = currentMasters;

                    // РЈРґР°Р»СЏРµРј РёР· Р·Р°СЏвРѕРє
                    final currentApps = List<MasterApplication>.from(
                      GlobalState.applicationsNotifier.value,
                    );
                    currentApps.removeWhere((a) => a.id == app.id);
                    GlobalState.applicationsNotifier.value = currentApps;
                    GlobalState.saveApplications();

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Мастер одобрен и добавлен в базу'),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildActionButton(
                  'Отклонить',
                  const Color(0xFFFDE8E8),
                  const Color(0xFFE02424),
                  () {
                    // РЈРґР°Р»СЏРµРј РёР· Р·Р°СЏвРѕРє
                    final currentApps = List<MasterApplication>.from(
                      GlobalState.applicationsNotifier.value,
                    );
                    currentApps.removeWhere((a) => a.id == app.id);
                    GlobalState.applicationsNotifier.value = currentApps;
                    GlobalState.saveApplications();

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Заявка мастера отклонена')),
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionCard(
    IconData icon,
    String title,
    String subtitle,
    Color bgColor,
    Color iconColor,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: iconColor, size: 24),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF1A1C1E),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: GoogleFonts.inter(
                fontSize: 12,
                color: Colors.grey[500],
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(
    String label,
    Color bgColor,
    Color textColor,
    VoidCallback onPressed,
  ) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: bgColor,
        foregroundColor: textColor,
        elevation: 0,
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      child: Text(
        label,
        style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.bold),
      ),
    );
  }
}

class _PromoManagerCard extends StatefulWidget {
  const _PromoManagerCard();

  @override
  State<_PromoManagerCard> createState() => _PromoManagerCardState();
}

class _PromoManagerCardState extends State<_PromoManagerCard> {
  final TextEditingController _newCodeCtrl = TextEditingController();
  final TextEditingController _checkCodeCtrl = TextEditingController();
  int _selectedDiscount = 10;
  final List<int> _discounts = [10, 15, 20, 25, 30];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Create Promo Card
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(32),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'новый код',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[600],
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _newCodeCtrl,
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                ),
                decoration: InputDecoration(
                  hintText: 'WELCOME10',
                  hintStyle: GoogleFonts.inter(color: Colors.grey[400]),
                  filled: true,
                  fillColor: const Color(0xFFF8F9FA),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 18,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide(color: Colors.grey[200]!),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: const BorderSide(
                      color: Color(0xFF27AE60),
                      width: 2,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _discounts.map((d) {
                    final isSelected = _selectedDiscount == d;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: GestureDetector(
                        onTap: () => setState(() => _selectedDiscount = d),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? const Color(0xFF27AE60)
                                : const Color(0xFFF1F3F4),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            '–$d%',
                            style: GoogleFonts.inter(
                              color: isSelected ? Colors.white : Colors.black87,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _createPromo,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2ECC71),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 60),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  'Создать промокод',
                  style: GoogleFonts.inter(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Check Promo Card
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(32),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Проверить промокод',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF1A1C1E),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _checkCodeCtrl,
                      decoration: InputDecoration(
                        hintText: 'Код',
                        hintStyle: GoogleFonts.inter(color: Colors.grey[400]),
                        filled: true,
                        fillColor: const Color(0xFFF8F9FA),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 16,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: _checkPromo,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF27AE60),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 16,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      'Проверить',
                      style: GoogleFonts.inter(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Promo List
        ValueListenableBuilder<List<PromoCode>>(
          valueListenable: GlobalState.promocodesNotifier,
          builder: (context, promos, _) {
            return Column(
              children: promos.map((p) => _buildPromoListItem(p)).toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _buildPromoListItem(PromoCode promo) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: Colors.red.withOpacity(0.1)),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.confirmation_num_outlined,
              color: Color(0xFFE02424),
              size: 18,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: promo.code,
                        style: GoogleFonts.inter(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF1A1C1E),
                        ),
                      ),
                      TextSpan(
                        text: '  –${promo.discount}%',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF27AE60),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${promo.used}/${promo.total} · до ${promo.expiryDate}',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: Colors.grey[500],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => _togglePromo(promo),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: promo.isActive
                    ? const Color(0xFFE8F5E9)
                    : const Color(0xFFF1F3F4),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                promo.isActive ? 'Активен' : 'Выкл',
                style: GoogleFonts.inter(
                  color: promo.isActive
                      ? const Color(0xFF27AE60)
                      : Colors.grey[600],
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _createPromo() {
    if (_newCodeCtrl.text.isEmpty) return;

    final now = DateTime.now();
    final expiry = DateTime(now.year, now.month + 1, now.day);
    final expiryStr =
        "${expiry.day.toString().padLeft(2, '0')}.${expiry.month.toString().padLeft(2, '0')}.${expiry.year}";

    final newPromo = PromoCode(
      id: 'pr_${DateTime.now().millisecondsSinceEpoch}',
      code: _newCodeCtrl.text.toUpperCase(),
      discount: _selectedDiscount,
      used: 0,
      total: 100,
      expiryDate: expiryStr,
    );

    final current = List<PromoCode>.from(GlobalState.promocodesNotifier.value);
    current.insert(0, newPromo);
    GlobalState.promocodesNotifier.value = current;
    GlobalState.savePromocodes();

    _newCodeCtrl.clear();
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Промокод успешно создан')));
  }

  void _checkPromo() {
    final code = _checkCodeCtrl.text.toUpperCase();
    if (code.isEmpty) return;

    final promo = GlobalState.promocodesNotifier.value
        .where((p) => p.code == code)
        .firstOrNull;

    if (promo == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Промокод не найден')));
    } else if (!promo.isActive) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Промокод отключен')));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Промокод активен: -${promo.discount}% скидка')),
      );
    }
  }

  void _togglePromo(PromoCode promo) {
    final current = List<PromoCode>.from(GlobalState.promocodesNotifier.value);
    final idx = current.indexWhere((p) => p.id == promo.id);
    if (idx != -1) {
      current[idx].isActive = !current[idx].isActive;
      GlobalState.promocodesNotifier.value = current;
      GlobalState.savePromocodes();
    }
  }
}

// --- Super Admin Cabinet Screen ---
class SuperAdminCabinetScreen extends StatefulWidget {
  final AdminEntry admin;
  const SuperAdminCabinetScreen({super.key, required this.admin});

  @override
  State<SuperAdminCabinetScreen> createState() =>
      _SuperAdminCabinetScreenState();
}

class _SuperAdminCabinetScreenState extends State<SuperAdminCabinetScreen> {
  String _selectedGraphRange = 'Неделя';

  void _showAddMasterDialog() {
    final nameController = TextEditingController();
    final specialtyController = TextEditingController();
    final phoneController = TextEditingController();
    final expController = TextEditingController();
    final priceController = TextEditingController();
    final cityController = TextEditingController();
    final photoController = TextEditingController();
    final aboutController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: context.cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(maxWidth: 500),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 16, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Новый мастер',
                      style: GoogleFonts.inter(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF1A1C1E),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F3F4),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.close,
                          size: 18,
                          color: Colors.black54,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, color: Color(0xFFF1F3F4)),

              // Content
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildModernField(
                        nameController,
                        'ИМЯ И ФАМИЛИЯ',
                        'Иван Петров',
                      ),
                      _buildModernField(
                        phoneController,
                        'ТЕЛЕФОН',
                        '+7 999 000 00 00',
                      ),
                      _buildModernField(
                        specialtyController,
                        'СПЕЦИАЛЬНОСТЬ',
                        'Электрик',
                      ),

                      Row(
                        children: [
                          Expanded(
                            child: _buildModernField(
                              expController,
                              'ОПЫТ',
                              '5 лет',
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildModernField(
                              priceController,
                              'ЦЕНА ОТ',
                              '1 500 ₽',
                            ),
                          ),
                        ],
                      ),

                      _buildModernField(
                        cityController,
                        'РАЙОН / ГОРОД',
                        'Москва, ЦАО',
                      ),
                      _buildModernField(
                        photoController,
                        'ФОТО (URL)',
                        'https://...',
                      ),
                      _buildModernField(
                        aboutController,
                        'ОПИСАНИЕ',
                        tr(
                          context,
                          ru: 'О мастере',
                          en: 'About the master',
                          tg: 'Дар бораи усто',
                        ),
                        maxLines: 4,
                      ),
                    ],
                  ),
                ),
              ),

              // Footer
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                child: SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: () {
                      if (nameController.text.isEmpty) return;
                      final newMaster = MasterData(
                        id: 'm${DateTime.now().millisecondsSinceEpoch}',
                        name: nameController.text,
                        specialty: specialtyController.text,
                        phone: phoneController.text,
                        pin: "1234",
                        rating: 5.0,
                        city: cityController.text,
                        experience: expController.text,
                        price:
                            int.tryParse(
                              priceController.text.replaceAll(
                                RegExp(r'[^0-9]'),
                                '',
                              ),
                            ) ??
                            0,
                        about: aboutController.text,
                        services: [],
                      );
                      final masters = MasterStorage.getCustomMasters();
                      masters.add(newMaster);
                      MasterStorage.saveCustomMasters(masters);
                      Navigator.pop(context);
                      setState(() {});
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Мастер ${newMaster.name} добавлен!'),
                          backgroundColor: const Color(0xFF2ECC71),
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2ECC71),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      textStyle: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    child: const Text('Добавить'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildModernField(
    TextEditingController controller,
    String label,
    String placeholder, {
    bool isNumber = false,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: GoogleFonts.inter(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: Colors.black45,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: isNumber ? TextInputType.number : TextInputType.text,
          maxLines: maxLines,
          style: GoogleFonts.inter(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: Colors.black87,
          ),
          decoration: InputDecoration(
            hintText: placeholder,
            hintStyle: GoogleFonts.inter(color: Colors.black26, fontSize: 14),
            filled: true,
            fillColor: const Color(0xFFF1F3F4),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
          ),
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  void _showAddProductDialog() {
    final nameController = TextEditingController();
    final categoryController = TextEditingController();
    final priceController = TextEditingController();
    final discountController = TextEditingController(); // РЎРєРёРґРєР° %
    final brandController = TextEditingController();
    final stockController = TextEditingController();
    final imageUrlController = TextEditingController();
    final aboutController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: context.cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(maxWidth: 500),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 16, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Новый товар',
                      style: GoogleFonts.inter(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF1A1C1E),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F3F4),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.close,
                          size: 18,
                          color: Colors.black54,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, color: Color(0xFFF1F3F4)),

              // Content
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildModernField(
                        nameController,
                        'НАЗВАНИЕ',
                        'Шуруповёрт BERALI',
                      ),

                      Row(
                        children: [
                          Expanded(
                            child: _buildModernField(
                              priceController,
                              'ЦЕНА',
                              '5 990 ₽',
                              isNumber: true,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildModernField(
                              discountController,
                              'СКИДКА %',
                              '10',
                              isNumber: true,
                            ),
                          ),
                        ],
                      ),

                      Row(
                        children: [
                          Expanded(
                            child: _buildModernField(
                              categoryController,
                              'КАТЕГОРИЯ',
                              'Электроинструмент',
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildModernField(
                              brandController,
                              'БРЕНД',
                              'BERALI',
                            ),
                          ),
                        ],
                      ),

                      _buildModernField(
                        stockController,
                        'ОСТАТОК НА СКЛАДЕ',
                        '25',
                        isNumber: true,
                      ),
                      _buildModernField(
                        imageUrlController,
                        'ФОТО (URL)',
                        'https://...',
                      ),
                      _buildModernField(
                        aboutController,
                        'ОПИСАНИЕ',
                        'Характеристики и комплектация',
                        maxLines: 4,
                      ),
                    ],
                  ),
                ),
              ),

              // Footer
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                child: SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: () {
                      if (nameController.text.isEmpty) return;

                      int price =
                          int.tryParse(
                            priceController.text.replaceAll(
                              RegExp(r'[^0-9]'),
                              '',
                            ),
                          ) ??
                          0;
                      int discountPercent =
                          int.tryParse(discountController.text) ?? 0;
                      bool isDiscounted = discountPercent > 0;
                      int? discountPrice = isDiscounted
                          ? (price * (100 - discountPercent) ~/ 100)
                          : null;

                      final newProduct = ProductData(
                        id: 'p${DateTime.now().millisecondsSinceEpoch}',
                        name: nameController.text,
                        category: categoryController.text,
                        price: price,
                        stock: int.tryParse(stockController.text) ?? 0,
                        imageUrl: imageUrlController.text,
                        isDiscounted: isDiscounted,
                        discountPrice: discountPrice,
                        brand: brandController.text,
                        description: aboutController.text,
                      );

                      final products = ProductStorage.getProducts();
                      products.add(newProduct);
                      ProductStorage.saveProducts(products);
                      Navigator.pop(context);
                      setState(() {});
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Товар ${newProduct.name} добавлен!'),
                          backgroundColor: const Color(0xFF2ECC71),
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2ECC71),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      textStyle: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    child: const Text('Добавить'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildClassicField(
    TextEditingController controller,
    String label, {
    bool isNumber = false,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: controller,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        maxLines: maxLines,
        style: GoogleFonts.inter(fontSize: 16),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: GoogleFonts.inter(color: Colors.black54, fontSize: 14),
          filled: true,
          fillColor: Colors.white.withOpacity(0.8),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 16,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(
        0xFFF4F7F6,
      ), // РЎвРµС‚Р»С‹Р№ СЃРµСЂРѕвР°С‚Рѕ-РіРѕР»СѓР±РѕР№ С„РѕРЅ
      body: SafeArea(
        child: Column(
          children: [
            _buildAppBar(),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 40),
                child: Column(
                  children: [
                    _buildMainGradientCard(),
                    const SizedBox(height: 24),
                    _buildStatsGrid(),
                    const SizedBox(height: 24),
                    _buildEarningsGraph(),
                    const SizedBox(height: 24),
                    _buildQuickActions(),
                    const SizedBox(height: 32),
                    _buildManagementModules(),
                    const SizedBox(height: 32),
                    _buildSystemStatus(),
                    const SizedBox(height: 32),
                    _buildTopMastersSection(),
                    const SizedBox(height: 32),
                    _buildActivityFeedSection(),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // РљРЅРѕРїРєР° РЅР°Р·Р°Рґ
          InkWell(
            onTap: () => Navigator.pop(context),
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.black12),
              ),
              child: const Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 20,
                color: Colors.black87,
              ),
            ),
          ),

          Text(
            'Супер-администратор',
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF1A1C1E),
            ),
          ),

          // РЈвРµРґРѕРјР»РµРЅРёСЏ
          Stack(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.notifications_none_rounded,
                  size: 24,
                  color: Colors.black87,
                ),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEB5757),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMainGradientCard() {
    return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                Color(0xFFF2994A), // РћСЂР°РЅР¶РµвС‹Р№
                Color(0xFFEB5757), // РљСЂР°СЃРЅС‹Р№/Р РѕР·РѕвС‹Р№
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(36),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFEB5757).withOpacity(0.35),
                blurRadius: 25,
                offset: const Offset(0, 15),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.workspace_premium_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Полный доступ',
                        style: GoogleFonts.inter(
                          color: Colors.white.withOpacity(0.9),
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.language_rounded,
                          color: Colors.white,
                          size: 14,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'online',
                          style: GoogleFonts.inter(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'Master Chas Platform',
                style: GoogleFonts.inter(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Управление и аналитика',
                style: GoogleFonts.inter(
                  color: Colors.white.withOpacity(0.8),
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        )
        .animate()
        .fadeIn(duration: 500.ms)
        .scale(begin: const Offset(0.95, 0.95), end: const Offset(1, 1));
  }

  Widget _buildMainStatBox(String value, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: GoogleFonts.inter(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: GoogleFonts.inter(
              color: Colors.white.withOpacity(0.7),
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsGrid() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                icon: Icons.attach_money_rounded,
                iconColor: const Color(0xFF27AE60),
                value: '0 ₽',
                label: 'Выручка / мес',
                trend: '+0%',
                isPositive: true,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AdminFinanceScreen(),
                  ),
                ).then((_) => setState(() {})),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildStatCard(
                icon: Icons.inventory_2_outlined,
                iconColor: const Color(0xFF28a745),
                value: ChatStorage.getChats().length.toString(),
                label: 'Заказов всего',
                trend: '+${ChatStorage.getChats().length}',
                isPositive: true,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AdminOrdersScreen(),
                  ),
                ).then((_) => setState(() {})),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                icon: Icons.groups_rounded,
                iconColor: const Color(0xFF4CAF50),
                value: UserStorage.allRegisteredUserPhones().length.toString(),
                label: 'Новые юзеры',
                trend: '+0%',
                isPositive: true,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AdminNewUsersScreen(),
                  ),
                ).then((_) => setState(() {})),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildStatCard(
                icon: Icons.star_outline_rounded,
                iconColor: const Color(0xFFF2C94C),
                value: '0.0',
                label: 'Средний рейтинг',
                trend: '+0.0',
                isPositive: true,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AdminRatingScreen(),
                  ),
                ).then((_) => setState(() {})),
              ),
            ),
          ],
        ),
      ],
    ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.1, end: 0);
  }

  Widget _buildStatCard({
    required IconData icon,
    required Color iconColor,
    required String value,
    required String label,
    required String trend,
    required bool isPositive,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(28),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, color: iconColor, size: 28),
                Row(
                  children: [
                    Icon(
                      isPositive
                          ? Icons.trending_up_rounded
                          : Icons.trending_down_rounded,
                      size: 14,
                      color: isPositive
                          ? const Color(0xFF27AE60)
                          : const Color(0xFFEB5757),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      trend,
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: isPositive
                            ? const Color(0xFF27AE60)
                            : const Color(0xFFEB5757),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              value,
              style: GoogleFonts.inter(
                fontSize: 24,
                fontWeight: FontWeight.w900,
                color: const Color(0xFF1A1C1E),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 13,
                color: const Color(0xFF636E72),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEarningsGraph() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.show_chart_rounded,
                    color: Color(0xFF27AE60),
                    size: 28,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'График',
                    style: GoogleFonts.inter(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF1A1C1E),
                    ),
                  ),
                ],
              ),
              // Switcher
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F3F4),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    _buildGraphTab('День'),
                    _buildGraphTab('Неделя'),
                    _buildGraphTab('Месяц'),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 48),
          // Chart
          SizedBox(
            height: 180,
            width: double.infinity,
            child: CustomPaint(painter: SmoothLinePainter()),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.1, end: 0);
  }

  Widget _buildGraphTab(String label) {
    bool isActive = _selectedGraphRange == label;
    return InkWell(
      onTap: () => setState(() => _selectedGraphRange = label),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isActive ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
            color: isActive ? Colors.black : Colors.black38,
          ),
        ),
      ),
    );
  }

  Widget _buildBar(double heightFactor) {
    return Container(
      width: 12,
      height: 160 * heightFactor,
      decoration: BoxDecoration(
        color: const Color(0xFF27AE60).withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: FractionallySizedBox(
        heightFactor:
            0.4, // Randomly highlight part of the bar for a more "active" look
        alignment: Alignment.bottomCenter,
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF27AE60),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      ),
    );
  }

  Widget _buildDayLabel(String label) {
    return SizedBox(
      width: 12,
      child: Center(
        child: Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 11,
            color: const Color(0xFF636E72),
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildQuickActions() {
    return Row(
      children: [
        Expanded(
          child: _buildQuickActionCard(
            title: 'Добавить мастера',
            subtitle: 'Новый исполнитель',
            icon: Icons.person_add_alt_1_rounded,
            iconBg: const Color(0xFFE0F2F1),
            iconColor: const Color(0xFF009688),
            onTap: () => _showAddMasterDialog(),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildQuickActionCard(
            title: 'Добавить товар',
            subtitle: 'В магазин',
            icon: Icons.add_box_outlined,
            iconBg: const Color(0xFFFFF3E0),
            iconColor: const Color(0xFFFF9800),
            onTap: () => _showAddProductDialog(),
          ),
        ),
      ],
    ).animate().fadeIn(delay: 700.ms).slideY(begin: 0.1, end: 0);
  }

  Widget _buildQuickActionCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(28),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: iconColor, size: 24),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              style: GoogleFonts.inter(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF1A1C1E),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: GoogleFonts.inter(
                fontSize: 12,
                color: const Color(0xFF636E72),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildManagementModules() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.bolt_rounded, color: Color(0xFF27AE60), size: 24),
            const SizedBox(width: 12),
            Text(
              'Модули управления',
              style: GoogleFonts.inter(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF1A1C1E),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 3,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: 0.75,
          children: [
            _ModuleCard(
              title: 'Магазин',
              subtitle: '${ProductStorage.getProducts().length} товаров',
              icon: Icons.local_mall_outlined,
              color: Colors.orange,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AdminStoreManagementScreen(),
                ),
              ).then((_) => setState(() {})),
            ),
            _ModuleCard(
              title: 'РЎРєР»Р°Рґ',
              subtitle:
                  '${ProductStorage.getProducts().where((p) => p.stock < 10).length} к пополнению',
              icon: Icons.warehouse_outlined,
              color: Colors.deepOrange,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AdminWarehouseScreen(),
                ),
              ).then((_) => setState(() {})),
            ),
            _ModuleCard(
              title: 'Отзывы',
              subtitle: 'Модерация',
              icon: Icons.chat_bubble_outline_rounded,
              color: Colors.purple,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AdminReviewsScreen(),
                ),
              ).then((_) => setState(() {})),
            ),
            _ModuleCard(
              title: 'Промокоды',
              subtitle:
                  '${PromoStorage.getPromos().where((p) => p.isActive).length} активных',
              icon: Icons.confirmation_number_outlined,
              color: Colors.pink,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AdminPromoScreen(),
                ),
              ).then((_) => setState(() {})),
            ),
            _ModuleCard(
              title: 'Рассылка',
              subtitle: 'Push / SMS',
              icon: Icons.campaign_outlined,
              color: Colors.blue,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AdminBroadcastScreen(),
                ),
              ).then((_) => setState(() {})),
            ),
            _ModuleCard(
              title: 'Финансы',
              subtitle: 'Отчёты и выплаты',
              icon: Icons.attach_money_rounded,
              color: Colors.green,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AdminFinanceScreen(),
                ),
              ).then((_) => setState(() {})),
            ),
            _ModuleCard(
              title: 'Админы',
              subtitle: '${AdminStorage.getAdmins().length} активных',
              icon: Icons.manage_accounts_outlined,
              color: Colors.indigo,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AdminManagementScreen(),
                ),
              ).then((_) => setState(() {})),
            ),
            _ModuleCard(
              title: 'Настройки',
              subtitle: 'Платформа',
              icon: Icons.tune_rounded,
              color: Colors.blueGrey,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AdminSettingsScreen(),
                ),
              ).then((_) => setState(() {})),
            ),
            _ModuleCard(
              title: 'Логи',
              subtitle: 'Аудит действий',
              icon: Icons.show_chart_rounded,
              color: Colors.teal,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AdminAuditScreen(),
                ),
              ).then((_) => setState(() {})),
            ),
          ],
        ),
      ],
    ).animate().fadeIn(delay: 900.ms).slideY(begin: 0.1, end: 0);
  }

  Widget _buildSystemStatus() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(
              Icons.shield_outlined,
              color: Color(0xFF27AE60),
              size: 24,
            ),
            const SizedBox(width: 12),
            Text(
              'Состояние системы',
              style: GoogleFonts.inter(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF1A1C1E),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 15,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            children: [
              _buildStatusItem('API сервер', '120 ms', Colors.green),
              _buildStatusDivider(),
              _buildStatusItem('База данных', '42 ms', Colors.green),
              _buildStatusDivider(),
              _buildStatusItem('Платежи', 'Stripe online', Colors.green),
              _buildStatusDivider(),
              _buildStatusItem('SMS шлюз', 'Задержка 8с', Colors.orange),
            ],
          ),
        ),
      ],
    ).animate().fadeIn(delay: 1100.ms).slideY(begin: 0.1, end: 0);
  }

  Widget _buildStatusItem(String label, String value, Color statusColor) {
    return InkWell(
      onTap: () {},
      borderRadius: BorderRadius.circular(28),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        child: Row(
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: statusColor,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: statusColor.withOpacity(0.4),
                    blurRadius: 6,
                    spreadRadius: 1,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1A1C1E),
                ),
              ),
            ),
            Text(
              value,
              style: GoogleFonts.inter(
                fontSize: 14,
                color: const Color(0xFF636E72),
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(width: 12),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              size: 14,
              color: Colors.black26,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusDivider() => Divider(
    height: 1,
    color: const Color(0xFFF1F3F4),
    indent: 54,
    endIndent: 24,
  );

  Widget _buildTopMastersSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Топ мастеров по выручке',
          style: GoogleFonts.inter(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF1A1C1E),
          ),
        ),
        const SizedBox(height: 20),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(32),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 15,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            children: [
              _TopMasterRow(
                rank: 1,
                name: 'Алишер Рахимов',
                specialty: 'Электрик',
                rating: 4.9,
                revenue: '120k ₽',
                imageIdx: 1,
              ),
              _buildListDivider(),
              _TopMasterRow(
                rank: 2,
                name: 'Бобур Назаров',
                specialty: 'Сантехник',
                rating: 4.8,
                revenue: '102k ₽',
                imageIdx: 2,
              ),
              _buildListDivider(),
              _TopMasterRow(
                rank: 3,
                name: 'Дилшод Каримов',
                specialty: 'Плотник',
                rating: 4.7,
                revenue: '84k ₽',
                imageIdx: 3,
              ),
              _buildListDivider(),
              _TopMasterRow(
                rank: 4,
                name: 'Фаррух Усманов',
                specialty: 'Кондиционеры',
                rating: 4.9,
                revenue: '66k ₽',
                imageIdx: 4,
              ),
              _buildListDivider(),
              _TopMasterRow(
                rank: 5,
                name: 'Жамшед Мирзоев',
                specialty: 'Маляр',
                rating: 4.6,
                revenue: '48k ₽',
                imageIdx: 5,
              ),
            ],
          ),
        ),
      ],
    ).animate().fadeIn(delay: 1300.ms).slideY(begin: 0.1, end: 0);
  }

  Widget _buildActivityFeedSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Лента активности',
          style: GoogleFonts.inter(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF1A1C1E),
          ),
        ),
        const SizedBox(height: 20),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(32),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 15,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            children: const [
              _ActivityRow(
                task: 'Замена розетки',
                master: 'Алишер Рахимов',
                price: '1 800 ₽',
              ),
              _ActivityDivider(),
              _ActivityRow(
                task: 'Установка смесителя',
                master: 'Бобур Назаров',
                price: '1 400 ₽',
              ),
              _ActivityDivider(),
              _ActivityRow(
                task: 'Сборка шкафа',
                master: 'Дилшод Каримов',
                price: '2 500 ₽',
              ),
              _ActivityDivider(),
              _ActivityRow(
                task: 'Поклейка обоев',
                master: 'Жамшед Мирзоев',
                price: '12 800 ₽',
              ),
            ],
          ),
        ),
      ],
    ).animate().fadeIn(delay: 1500.ms).slideY(begin: 0.1, end: 0);
  }

  Widget _buildListDivider() => Divider(
    height: 1,
    color: const Color(0xFFF1F3F4),
    indent: 80,
    endIndent: 24,
  );
}

class _ModuleCard extends StatefulWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;

  final VoidCallback? onTap;

  const _ModuleCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    this.onTap,
  });

  @override
  State<_ModuleCard> createState() => _ModuleCardState();
}

class _ModuleCardState extends State<_ModuleCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        transform: Matrix4.identity()..translate(0.0, _isHovered ? -4.0 : 0.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(_isHovered ? 0.08 : 0.03),
              blurRadius: _isHovered ? 20 : 15,
              offset: Offset(0, _isHovered ? 12 : 8),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: BorderRadius.circular(24),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: widget.color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(widget.icon, color: widget.color, size: 24),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    widget.title,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF1A1C1E),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.subtitle,
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      color: const Color(0xFF636E72),
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AddServiceScreen extends StatefulWidget {
  final String phone;
  const AddServiceScreen({super.key, required this.phone});

  @override
  State<AddServiceScreen> createState() => _AddServiceScreenState();
}

class _AddServiceScreenState extends State<AddServiceScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  String selectedCategory = 'Ремонт';

  @override
  Widget build(BuildContext context) {
    final catTabs = <(String, String)>[
      ('Электрик', context.l10n.masterProfElectrician),
      ('Сантехник', context.l10n.masterProfPlumber),
      ('Ремонт', context.l10n.masterProfRepair),
      ('Плотник', context.l10n.masterProfCarpenter),
      ('Стройка', context.l10n.masterProfConstruction),
      ('Авто', context.l10n.masterProfAuto),
    ];
    return Scaffold(
      backgroundColor: context.bgColor,
      appBar: AppBar(
        title: Text(
          'Новая услуга',
          style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        backgroundColor: context.cardColor,
        elevation: 0,
        foregroundColor: Colors.black,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildInputSection(
              'НАЗВАНИЕ УСЛУГИ',
              'Например, замена розетки',
              _nameController,
            ),
            const SizedBox(height: 24),
            Text(
              'КАТЕГОРИЯ',
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.grey[600],
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Wrap(
                spacing: 12,
                runSpacing: 12,
                children: catTabs
                    .map((t) => _buildCategoryTag(t.$1, t.$2))
                    .toList(),
              ),
            ),
            const SizedBox(height: 24),
            _buildInputSection(
              'ЦЕНА',
              '600',
              _priceController,
              suffix: 'Р ',
              isNumber: true,
            ),
            const SizedBox(height: 24),
            _buildInputSection(
              'ОПИСАНИЕ',
              'Опишите услугу подробно...',
              _descController,
              isMultiline: true,
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saveService,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2ECC71),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  'Сохранить услугу',
                  style: GoogleFonts.inter(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputSection(
    String label,
    String hint,
    TextEditingController controller, {
    String? suffix,
    bool isNumber = false,
    bool isMultiline = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Colors.grey[600],
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
          ),
          child: TextField(
            controller: controller,
            maxLines: isMultiline ? 4 : 1,
            keyboardType: isNumber
                ? TextInputType.number
                : (isMultiline ? TextInputType.multiline : TextInputType.text),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: GoogleFonts.inter(color: Colors.grey[400]),
              border: InputBorder.none,
              suffixText: suffix,
              suffixStyle: GoogleFonts.inter(
                color: Colors.grey[600],
                fontSize: 18,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryTag(String value, String label) {
    final isSelected = selectedCategory == value;
    return GestureDetector(
      onTap: () => setState(() => selectedCategory = value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF2ECC71) : const Color(0xFFF1F3F4),
          borderRadius: BorderRadius.circular(30),
        ),
        child: Text(
          label,
          style: GoogleFonts.inter(
            color: isSelected ? Colors.white : Colors.black87,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  void _saveService() {
    if (_nameController.text.isEmpty || _priceController.text.isEmpty) return;

    final newService = MasterServiceItem(
      name: _nameController.text,
      category: selectedCategory,
      price: int.tryParse(_priceController.text) ?? 0,
      description: _descController.text,
    );

    final currentCustom = MasterStorage.getServices(widget.phone);
    currentCustom.add(newService);
    MasterStorage.saveServices(widget.phone, currentCustom);

    print(
      'AI_SYNC_SERVICE: phone=${widget.phone}, name=${newService.name}, price=${newService.price}, category=${newService.category}',
    );

    Navigator.pop(context);
  }
}

class _ActivityDivider extends StatelessWidget {
  const _ActivityDivider();
  @override
  Widget build(BuildContext context) => Divider(
    height: 1,
    color: const Color(0xFFF1F3F4),
    indent: 24,
    endIndent: 24,
  );
}

class _TopMasterRow extends StatefulWidget {
  final int rank;
  final String name;
  final String specialty;
  final double rating;
  final String revenue;
  final int imageIdx;

  const _TopMasterRow({
    required this.rank,
    required this.name,
    required this.specialty,
    required this.rating,
    required this.revenue,
    required this.imageIdx,
  });

  @override
  State<_TopMasterRow> createState() => _TopMasterRowState();
}

class _TopMasterRowState extends State<_TopMasterRow> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        color: _isHovered ? const Color(0xFFF8F9FA) : Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        child: Row(
          children: [
            SizedBox(
              width: 24,
              child: Text(
                '${widget.rank}',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: const Color(0xFF27AE60),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                image: DecorationImage(
                  image: NetworkImage(
                    'https://i.pravatar.cc/150?u=${widget.name.hashCode}',
                  ),
                  fit: BoxFit.cover,
                ),
                border: Border.all(
                  color: Colors.black.withOpacity(0.05),
                  width: 1,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.name,
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1A1C1E),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        widget.specialty,
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          color: const Color(0xFF636E72),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.star_rounded,
                        color: Color(0xFFF2C94C),
                        size: 14,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${widget.rating}',
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          color: const Color(0xFF636E72),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Text(
              widget.revenue,
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF1A1C1E),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActivityRow extends StatefulWidget {
  final String task;
  final String master;
  final String price;

  const _ActivityRow({
    required this.task,
    required this.master,
    required this.price,
  });

  @override
  State<_ActivityRow> createState() => _ActivityRowState();
}

class _ActivityRowState extends State<_ActivityRow> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        color: _isHovered ? const Color(0xFFF8F9FA) : Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.task,
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1A1C1E),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.master,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: const Color(0xFF636E72),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              widget.price,
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF1A1C1E),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AdminStoreManagementScreen extends StatefulWidget {
  const AdminStoreManagementScreen({super.key});

  @override
  State<AdminStoreManagementScreen> createState() =>
      _AdminStoreManagementScreenState();
}

class _AdminStoreManagementScreenState
    extends State<AdminStoreManagementScreen> {
  List<ProductData> _allProducts = [];
  List<ProductData> _filteredProducts = [];
  final TextEditingController _searchController = TextEditingController();
  bool _showOnlyDiscounted = false;

  @override
  void initState() {
    super.initState();
    _loadProducts();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _loadProducts() {
    setState(() {
      _allProducts = ProductStorage.getProducts();
      _applyFilters();
    });
  }

  void _onSearchChanged() {
    _applyFilters();
  }

  void _applyFilters() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredProducts = _allProducts.where((p) {
        final matchesSearch =
            p.name.toLowerCase().contains(query) ||
            p.category.toLowerCase().contains(query);
        final matchesDiscount = _showOnlyDiscounted ? p.isDiscounted : true;
        return matchesSearch && matchesDiscount;
      }).toList();
    });
  }

  void _toggleDiscountFilter() {
    setState(() {
      _showOnlyDiscounted = !_showOnlyDiscounted;
      _applyFilters();
    });
  }

  void _deleteProduct(String id) {
    setState(() {
      _allProducts.removeWhere((p) => p.id == id);
      ProductStorage.saveProducts(_allProducts);
      _applyFilters();
    });
  }

  void _showProductDialog([ProductData? product]) {
    final isEdit = product != null;
    final nameController = TextEditingController(text: product?.name);
    final categoryController = TextEditingController(text: product?.category);
    final priceController = TextEditingController(
      text: product?.price?.toString(),
    );
    final stockController = TextEditingController(
      text: product?.stock?.toString(),
    );
    final imageUrlController = TextEditingController(text: product?.imageUrl);
    final discountPriceController = TextEditingController(
      text: product?.discountPrice?.toString(),
    );
    bool isDiscounted = product?.isDiscounted ?? false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => Dialog(
          backgroundColor: const Color(0xFFE5E9E2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(40),
          ),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            width: MediaQuery.of(context).size.width * 0.85,
            constraints: const BoxConstraints(maxWidth: 400),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isEdit ? 'Редактировать товар' : 'Добавить товар',
                    style: GoogleFonts.inter(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF1A1C1E),
                    ),
                  ),
                  const SizedBox(height: 24),

                  _buildClassicField(nameController, 'Название'),
                  _buildClassicField(categoryController, 'Категория'),
                  _buildClassicField(
                    priceController,
                    'Р¦РµРЅР°',
                    isNumber: true,
                  ),
                  _buildClassicField(stockController, 'Кол-во', isNumber: true),
                  _buildClassicField(imageUrlController, 'URL изображения'),

                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'РЎРєРёРґРєР°',
                        style: GoogleFonts.inter(
                          fontSize: 18,
                          color: const Color(0xFF1A1C1E),
                        ),
                      ),
                      Checkbox(
                        value: isDiscounted,
                        onChanged: (val) =>
                            setDialogState(() => isDiscounted = val ?? false),
                        activeColor: const Color(0xFF27AE60),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ],
                  ),

                  if (isDiscounted) ...[
                    const SizedBox(height: 8),
                    _buildClassicField(
                      discountPriceController,
                      'Цена со скидкой',
                      isNumber: true,
                    ),
                  ],

                  const SizedBox(height: 32),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text(
                          'Отмена',
                          style: GoogleFonts.inter(
                            fontSize: 18,
                            color: const Color(0xFF43734F),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      ElevatedButton(
                        onPressed: () {
                          final newProduct = ProductData(
                            id: isEdit
                                ? product.id
                                : 'p${DateTime.now().millisecondsSinceEpoch}',
                            name: nameController.text,
                            category: categoryController.text,
                            price: int.tryParse(priceController.text) ?? 0,
                            stock: int.tryParse(stockController.text) ?? 0,
                            imageUrl: imageUrlController.text,
                            isDiscounted: isDiscounted,
                            discountPrice: isDiscounted
                                ? int.tryParse(discountPriceController.text)
                                : null,
                          );

                          if (isEdit) {
                            final idx = _allProducts.indexWhere(
                              (p) => p.id == product.id,
                            );
                            _allProducts[idx] = newProduct;
                          } else {
                            _allProducts.add(newProduct);
                          }
                          ProductStorage.saveProducts(_allProducts);
                          Navigator.pop(context);
                          _loadProducts();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF27AE60),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 32,
                            vertical: 16,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          isEdit ? 'Сохранить' : 'Сохранить',
                          style: GoogleFonts.inter(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildClassicField(
    TextEditingController controller,
    String hint, {
    bool isNumber = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: controller,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: GoogleFonts.inter(color: Colors.black45),
          filled: true,
          fillColor: Colors.black.withOpacity(0.03),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 18,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
            borderSide: const BorderSide(color: Colors.black12),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
            borderSide: const BorderSide(color: Color(0xFF27AE60), width: 2),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final int total = _allProducts.length;
    final int inStock = _allProducts.where((p) => p.stock > 0).length;
    final int onSale = _allProducts.where((p) => p.isDiscounted).length;

    return Scaffold(
      backgroundColor: context.bgColor,
      body: SafeArea(
        child: Column(
          children: [
            _buildAppBar(),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
                child: Column(
                  children: [
                    _buildStatsRow(total, inStock, onSale),
                    const SizedBox(height: 24),
                    _buildSearchBar(),
                    const SizedBox(height: 24),
                    _buildProductGrid(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back_ios_new_rounded),
          ),
          const Spacer(),
          Text(
            'Магазин',
            style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const Spacer(),
          IconButton(
            onPressed: () {
              StorageHelper.remove('master_chas_products');
              _loadProducts();
            },
            icon: const Icon(Icons.refresh_rounded, color: Colors.black45),
            tooltip: 'Сбросить базу',
          ),
          InkWell(
            onTap: () => _showProductDialog(),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: const BoxDecoration(
                color: Color(0xFF27AE60),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.add_box_rounded,
                color: Colors.white,
                size: 24,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow(int total, int inStock, int onSale) {
    return Row(
      children: [
        Expanded(child: _buildStatItem('$total', 'Всего', false)),
        const SizedBox(width: 12),
        Expanded(child: _buildStatItem('$inStock', 'В наличии', false)),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatItem(
            '$onSale',
            'Со скидкой',
            _showOnlyDiscounted,
            onTap: _toggleDiscountFilter,
          ),
        ),
      ],
    );
  }

  Widget _buildStatItem(
    String value,
    String label,
    bool isActive, {
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: isActive
              ? const Color(0xFF27AE60).withOpacity(0.1)
              : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: isActive
              ? Border.all(color: const Color(0xFF27AE60), width: 1)
              : null,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Text(
              value,
              style: GoogleFonts.inter(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: isActive
                    ? const Color(0xFF27AE60)
                    : const Color(0xFF1A1C1E),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 12,
                color: isActive
                    ? const Color(0xFF27AE60)
                    : const Color(0xFF636E72),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'Поиск товара',
          hintStyle: GoogleFonts.inter(color: Colors.black26),
          border: InputBorder.none,
          icon: const Icon(Icons.search, color: Colors.black26),
        ),
      ),
    );
  }

  Widget _buildProductGrid() {
    if (_filteredProducts.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.only(top: 100),
          child: Column(
            children: [
              const Icon(
                Icons.inventory_2_outlined,
                size: 64,
                color: Colors.black12,
              ),
              const SizedBox(height: 16),
              Text(
                'Товары не найдены',
                style: GoogleFonts.inter(color: Colors.black26),
              ),
            ],
          ),
        ),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _filteredProducts.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: 0.68,
      ),
      itemBuilder: (context, index) {
        final product = _filteredProducts[index];
        return _buildProductCard(product);
      },
    );
  }

  Widget _buildProductCard(ProductData product) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(
                  child: Image.network(
                    product.imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: Colors.grey[100],
                      child: const Icon(
                        Icons.image_not_supported_outlined,
                        color: Colors.black12,
                      ),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withOpacity(0.05),
                        ],
                      ),
                    ),
                  ),
                ),
                if (product.isDiscounted)
                  Positioned(
                    top: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFF416C), Color(0xFFFF4B2B)],
                        ),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.red.withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Text(
                        'SALE',
                        style: GoogleFonts.inter(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  product.category,
                  style: GoogleFonts.inter(color: Colors.black26, fontSize: 12),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (product.isDiscounted)
                          Text(
                            '${product.price} ₽',
                            style: GoogleFonts.inter(
                              color: Colors.black26,
                              fontSize: 11,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                        Text(
                          '${product.isDiscounted ? product.discountPrice : product.price} ₽',
                          style: GoogleFonts.inter(
                            color: const Color(0xFF27AE60),
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      '${product.stock} шт',
                      style: GoogleFonts.inter(
                        color: const Color(0xFF27AE60),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () => _showProductDialog(product),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F3F4),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.edit_outlined,
                            size: 18,
                            color: Colors.black54,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: InkWell(
                        onTap: () => _deleteProduct(product.id),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.red.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.delete_outline_rounded,
                            size: 18,
                            color: Colors.redAccent,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class AdminWarehouseScreen extends StatefulWidget {
  const AdminWarehouseScreen({super.key});

  @override
  State<AdminWarehouseScreen> createState() => _AdminWarehouseScreenState();
}

class _AdminWarehouseScreenState extends State<AdminWarehouseScreen> {
  List<ProductData> _products = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    setState(() {
      _products = ProductStorage.getProducts();
    });
  }

  @override
  Widget build(BuildContext context) {
    int totalSku = _products.length;
    int totalUnits = _products.fold(0, (sum, p) => sum + p.stock);
    int lowStockCount = _products.where((p) => p.stock < 10).length;

    return Scaffold(
      backgroundColor: context.bgColor,
      appBar: AppBar(
        title: Text(
          'РЎРєР»Р°Рґ',
          style: GoogleFonts.inter(fontWeight: FontWeight.w900),
        ),
        centerTitle: true,
        backgroundColor: context.cardColor,
        elevation: 0,
        foregroundColor: Colors.black,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          // Stats Row
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: _buildStatCard('$totalSku', 'SKU', Colors.black),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard('$totalUnits', 'Единиц', Colors.black),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    '$lowStockCount',
                    'Заканчивается',
                    Colors.red,
                    isCritical: lowStockCount > 0,
                  ),
                ),
              ],
            ),
          ),

          // Product List
          Expanded(
            child: Container(
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(32),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.02),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(32),
                child: ListView.separated(
                  padding: const EdgeInsets.all(20),
                  itemCount: _products.length,
                  separatorBuilder: (context, index) =>
                      const Divider(height: 32, color: Color(0xFFF1F3F4)),
                  itemBuilder: (context, index) {
                    final p = _products[index];
                    return _buildWarehouseItem(p);
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(
    String value,
    String label,
    Color valueColor, {
    bool isCritical = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: isCritical ? Colors.red : valueColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 12,
              color: Colors.black38,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWarehouseItem(ProductData p) {
    // Calculate progress (max 100 for visual)
    double progress = (p.stock / 50).clamp(0.0, 1.0);
    Color progressColor = p.stock < 10
        ? Colors.orange
        : const Color(0xFF27AE60);

    return Row(
      children: [
        // Image
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: const Color(0xFFF1F3F4),
            borderRadius: BorderRadius.circular(16),
          ),
          clipBehavior: Clip.antiAlias,
          child: Image.network(
            p.imageUrl,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => const Icon(
              Icons.image_not_supported_outlined,
              color: Colors.black12,
            ),
          ),
        ),
        const SizedBox(width: 16),

        // Info
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                p.name,
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1A1C1E),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                p.category,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  color: Colors.black26,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              // Progress Bar
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 6,
                  backgroundColor: const Color(0xFFF1F3F4),
                  valueColor: AlwaysStoppedAnimation<Color>(progressColor),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 24),

        // Stock & Button
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '${p.stock}',
              style: GoogleFonts.inter(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: const Color(0xFF1A1C1E),
              ),
            ),
            const SizedBox(height: 4),
            InkWell(
              onTap: () => _showRestockDialog(p),
              child: Text(
                'Пополнить',
                style: GoogleFonts.inter(
                  fontSize: 12,
                  color: const Color(0xFF27AE60),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _showRestockDialog(ProductData p) {
    final controller = TextEditingController(text: '10');
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Пополнить склад',
          style: GoogleFonts.inter(fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              p.name,
              style: GoogleFonts.inter(fontSize: 14, color: Colors.black54),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Количество',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () {
              final add = int.tryParse(controller.text) ?? 0;
              final products = ProductStorage.getProducts();
              final idx = products.indexWhere((item) => item.id == p.id);
              if (idx != -1) {
                products[idx] = ProductData(
                  id: p.id,
                  name: p.name,
                  category: p.category,
                  price: p.price,
                  stock: p.stock + add,
                  imageUrl: p.imageUrl,
                  isDiscounted: p.isDiscounted,
                  discountPrice: p.discountPrice,
                  brand: p.brand,
                  description: p.description,
                );
                ProductStorage.saveProducts(products);
                Navigator.pop(context);
                _loadData();
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF27AE60),
              foregroundColor: Colors.white,
            ),
            child: const Text('Пополнить'),
          ),
        ],
      ),
    );
  }
}

class AdminPromoScreen extends StatefulWidget {
  const AdminPromoScreen({super.key});

  @override
  State<AdminPromoScreen> createState() => _AdminPromoScreenState();
}

class _AdminPromoScreenState extends State<AdminPromoScreen> {
  int _activeTab =
      0; // 0: РџСЂРѕРјРѕРєРѕРґС‹, 1: РљР°РјРїР°РЅРёРё, 2: РџСЂРѕвРµСЂРєР°

  // Promo Form
  final _promoCodeController = TextEditingController(text: 'WELCOME10');
  int _promoDiscount = 10;
  final _promoCampaignController = TextEditingController();
  final _promoLimitController = TextEditingController(text: '100');
  final _promoDaysController = TextEditingController(text: '30');

  // Campaign Form
  final _campNameController = TextEditingController();
  final _campDescController = TextEditingController();
  int _campDiscount = 20;
  final _campDaysController = TextEditingController(text: '14');
  String _campAudience = 'Все';

  // Check Form
  final _checkController = TextEditingController();

  List<PromoCodeData> _promos = [];
  List<CampaignData> _campaigns = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    setState(() {
      _promos = PromoStorage.getPromos();
      _campaigns = PromoStorage.getCampaigns();
    });
  }

  @override
  Widget build(BuildContext context) {
    int activePromos = _promos.where((p) => p.isActive).length;
    int totalUsed = _promos.fold(0, (sum, p) => sum + p.used);
    int activeCamps = _campaigns.where((c) => c.isRunning).length;

    return Scaffold(
      backgroundColor: context.bgColor,
      appBar: AppBar(
        title: Text(
          'Промокоды и кампании',
          style: GoogleFonts.inter(fontWeight: FontWeight.w900, fontSize: 18),
        ),
        centerTitle: true,
        backgroundColor: context.cardColor,
        elevation: 0,
        foregroundColor: Colors.black,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Stats Row
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      '$activePromos',
                      'Активные',
                      Colors.black,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildStatCard(
                      '$totalUsed',
                      'Использований',
                      Colors.black,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildStatCard(
                      '$activeCamps',
                      'Кампании',
                      Colors.red,
                    ),
                  ),
                ],
              ),
            ),

            // Tab Switcher
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Expanded(child: _buildTabButton('Промокоды', 0)),
                    Expanded(child: _buildTabButton('Кампании', 1)),
                    Expanded(child: _buildTabButton('Проверка', 2)),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Tab Content
            if (_activeTab == 0) _buildPromoTab(),
            if (_activeTab == 1) _buildCampaignTab(),
            if (_activeTab == 2) _buildCheckTab(),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String value, String label, Color valueColor) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: valueColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 10,
              color: Colors.black26,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabButton(String label, int index) {
    bool isActive = _activeTab == index;
    return GestureDetector(
      onTap: () => setState(() => _activeTab = index),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF27AE60) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: isActive ? Colors.white : Colors.black,
          ),
        ),
      ),
    );
  }

  // --- PROMO TAB ---
  Widget _buildPromoTab() {
    return Column(
      children: [
        // Create Form
        _buildSectionContainer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Создать промокод',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 20),
              _buildFieldLabel('КОД'),
              _buildTextField(_promoCodeController, 'WELCOME10', isCode: true),
              const SizedBox(height: 20),
              _buildFieldLabel('РАЗМЕР СКИДКИ'),
              _buildDiscountSelector(
                _promoDiscount,
                (val) => setState(() => _promoDiscount = val),
              ),
              const SizedBox(height: 20),
              _buildFieldLabel('КАМПАНИЯ (НЕОБЯЗАТЕЛЬНО)'),
              _buildTextField(_promoCampaignController, 'Летняя акция'),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildFieldLabel('ЛИМИТ ИСПОЛЬЗОВАНИЙ'),
                        _buildTextField(
                          _promoLimitController,
                          '100',
                          isNumber: true,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildFieldLabel('СРОК (ДНЕЙ)'),
                        _buildTextField(
                          _promoDaysController,
                          '30',
                          isNumber: true,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _buildActionButton('Создать промокод', () {
                final newPromo = PromoCodeData(
                  code: _promoCodeController.text.toUpperCase(),
                  discountPercent: _promoDiscount,
                  campaign: _promoCampaignController.text.isEmpty
                      ? null
                      : _promoCampaignController.text,
                  limit: int.tryParse(_promoLimitController.text) ?? 100,
                  expiryDate: DateTime.now().add(
                    Duration(
                      days: int.tryParse(_promoDaysController.text) ?? 30,
                    ),
                  ),
                );
                _promos.add(newPromo);
                PromoStorage.savePromos(_promos);
                _loadData();
              }),
            ],
          ),
        ),

        // List
        ..._promos.map((p) => _buildPromoItem(p)).toList(),
      ],
    );
  }

  // --- CAMPAIGN TAB ---
  Widget _buildCampaignTab() {
    return Column(
      children: [
        // Create Form
        _buildSectionContainer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Новая кампания',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 20),
              _buildFieldLabel('НАЗВАНИЕ'),
              _buildTextField(_campNameController, 'Чёрная пятница'),
              const SizedBox(height: 20),
              _buildFieldLabel('ОПИСАНИЕ'),
              _buildTextField(
                _campDescController,
                'Скидки на все услуги',
                maxLines: 3,
              ),
              const SizedBox(height: 20),
              _buildFieldLabel('СКИДКА'),
              _buildDiscountSelector(
                _campDiscount,
                (val) => setState(() => _campDiscount = val),
              ),
              const SizedBox(height: 20),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildFieldLabel('ДЛИТЕЛЬНОСТЬ (ДНЕЙ)'),
                        _buildTextField(
                          _campDaysController,
                          '14',
                          isNumber: true,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildFieldLabel('АУДИТОРИЯ'),
                        _buildAudienceSelector(),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _buildActionButton('Запустить кампанию', () {
                final newCamp = CampaignData(
                  id: 'c${DateTime.now().millisecondsSinceEpoch}',
                  name: _campNameController.text,
                  description: _campDescController.text,
                  discountPercent: _campDiscount,
                  durationDays: int.tryParse(_campDaysController.text) ?? 14,
                  audience: _campAudience,
                  startDate: DateTime.now(),
                );
                _campaigns.add(newCamp);
                PromoStorage.saveCampaigns(_campaigns);
                _loadData();
              }),
            ],
          ),
        ),

        // List
        ..._campaigns.map((c) => _buildCampaignItem(c)).toList(),
      ],
    );
  }

  // --- CHECK TAB ---
  Widget _buildCheckTab() {
    return Column(
      children: [
        _buildSectionContainer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Проверка промокода',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Введите код, чтобы проверить статус и зачесть использование.',
                style: GoogleFonts.inter(
                  fontSize: 12,
                  color: Colors.black26,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 24),
              _buildFieldLabel('ПРОМОКОД'),
              _buildTextField(
                _checkController,
                'WELCOME10',
                isCode: true,
                useGrayBg: true,
              ),
              const SizedBox(height: 24),
              _buildActionButton('Проверить и применить', () {
                final code = _checkController.text.toUpperCase();
                final idx = _promos.indexWhere((p) => p.code == code);
                if (idx != -1) {
                  final p = _promos[idx];
                  if (p.isActive && p.used < p.limit) {
                    _promos[idx] = PromoCodeData(
                      code: p.code,
                      discountPercent: p.discountPercent,
                      campaign: p.campaign,
                      limit: p.limit,
                      used: p.used + 1,
                      expiryDate: p.expiryDate,
                      isActive: p.isActive,
                    );
                    PromoStorage.savePromos(_promos);
                    _loadData();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Промокод $code применён!')),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Промокод не активен или исчерпан лимит.',
                        ),
                      ),
                    );
                  }
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Промокод не найден.')),
                  );
                }
              }),
            ],
          ),
        ),

        _buildSectionContainer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'ТОП ПО ИСПОЛЬЗОВАНИЮ',
                style: GoogleFonts.inter(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: Colors.black26,
                ),
              ),
              const SizedBox(height: 16),
              ..._promos
                  .take(3)
                  .map(
                    (p) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.confirmation_number_outlined,
                            size: 16,
                            color: Colors.redAccent,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            p.code,
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '-${p.discountPercent}%',
                            style: GoogleFonts.inter(
                              fontSize: 10,
                              color: Colors.black26,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            '${p.used}',
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                  .toList(),
            ],
          ),
        ),
      ],
    );
  }

  // --- REUSABLE COMPONENTS ---
  Widget _buildSectionContainer({required Widget child}) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: child,
    );
  }

  Widget _buildFieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        label,
        style: GoogleFonts.inter(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: Colors.black26,
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String hint, {
    bool isCode = false,
    bool isNumber = false,
    int maxLines = 1,
    bool useGrayBg = false,
  }) {
    return TextField(
      controller: controller,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      maxLines: maxLines,
      style: GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: const Color(0xFF1A1C1E),
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.inter(color: Colors.black12),
        filled: true,
        fillColor: useGrayBg ? const Color(0xFFF1F3F4) : Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: isCode ? const Color(0xFF27AE60) : const Color(0xFFF1F3F4),
            width: 1.5,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF27AE60), width: 2),
        ),
      ),
    );
  }

  Widget _buildDiscountSelector(int current, Function(int) onSelect) {
    final values = [5, 10, 15, 20, 25, 30, 40, 50];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: values.map((v) {
          bool isSel = current == v;
          return GestureDetector(
            onTap: () => onSelect(v),
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: isSel
                    ? const Color(0xFF27AE60)
                    : const Color(0xFFF1F3F4),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '-$v%',
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: isSel ? Colors.white : Colors.black,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildAudienceSelector() {
    final values = ['Все', 'Юзеры', 'Мастера'];
    return Row(
      children: values.map((v) {
        bool isSel = _campAudience == v;
        return Expanded(
          child: GestureDetector(
            onTap: () => setState(() => _campAudience = v),
            child: Container(
              margin: const EdgeInsets.only(right: 4),
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: isSel
                    ? const Color(0xFF27AE60)
                    : const Color(0xFFF1F3F4),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                v,
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: isSel ? Colors.white : Colors.black,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildActionButton(String label, VoidCallback onTap) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF27AE60),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 20),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w900),
        ),
      ),
    );
  }

  Widget _buildPromoItem(PromoCodeData p) {
    double progress = (p.used / p.limit).clamp(0.0, 1.0);
    return _buildSectionContainer(
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.confirmation_number_outlined,
                  color: Colors.redAccent,
                  size: 20,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          p.code,
                          style: GoogleFonts.inter(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '-${p.discountPercent}%',
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: const Color(0xFF27AE60),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      'Новым клиентам · до ${p.expiryDate.day.toString().padLeft(2, '0')}.${p.expiryDate.month.toString().padLeft(2, '0')}.${p.expiryDate.year}',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: Colors.black26,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Stack(
            children: [
              Container(
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F3F4),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              FractionallySizedBox(
                widthFactor: progress,
                child: Container(
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.redAccent,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              '${p.used}/${p.limit}',
              style: GoogleFonts.inter(
                fontSize: 10,
                color: Colors.black26,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFE3F9EC),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  p.isActive ? 'Активен' : 'Выключен',
                  style: GoogleFonts.inter(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF27AE60),
                  ),
                ),
              ),
              const Spacer(),
              _buildSmallAction('Копировать', Colors.teal),
              const SizedBox(width: 16),
              _buildSmallAction(
                p.isActive ? 'Выключить' : 'Включить',
                Colors.black,
                onTap: () {
                  final idx = _promos.indexOf(p);
                  _promos[idx] = PromoCodeData(
                    code: p.code,
                    discountPercent: p.discountPercent,
                    campaign: p.campaign,
                    limit: p.limit,
                    used: p.used,
                    expiryDate: p.expiryDate,
                    isActive: !p.isActive,
                  );
                  PromoStorage.savePromos(_promos);
                  _loadData();
                },
              ),
              const SizedBox(width: 16),
              GestureDetector(
                onTap: () {
                  _promos.remove(p);
                  PromoStorage.savePromos(_promos);
                  _loadData();
                },
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.05),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.delete_outline_rounded,
                    size: 16,
                    color: Colors.redAccent,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCampaignItem(CampaignData c) {
    return _buildSectionContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      c.name,
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      c.description,
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: Colors.black26,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '-${c.discountPercent}%',
                style: GoogleFonts.inter(
                  fontSize: 12,
                  color: const Color(0xFF27AE60),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '${c.startDate.day.toString().padLeft(2, '0')}.${c.startDate.month.toString().padLeft(2, '0')}.${c.startDate.year} — ${c.startDate.add(Duration(days: c.durationDays)).day.toString().padLeft(2, '0')}.${c.startDate.add(Duration(days: c.durationDays)).month.toString().padLeft(2, '0')}.${c.startDate.add(Duration(days: c.durationDays)).year}',
            style: GoogleFonts.inter(
              fontSize: 12,
              color: Colors.black26,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFE3F9EC),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  c.isRunning ? 'Идёт' : 'Остановлена',
                  style: GoogleFonts.inter(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF27AE60),
                  ),
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F3F4),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  c.audience,
                  style: GoogleFonts.inter(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              _buildSmallAction(
                c.isRunning ? 'Остановить' : 'Запустить',
                Colors.black,
                onTap: () {
                  final idx = _campaigns.indexOf(c);
                  _campaigns[idx] = CampaignData(
                    id: c.id,
                    name: c.name,
                    description: c.description,
                    discountPercent: c.discountPercent,
                    durationDays: c.durationDays,
                    audience: c.audience,
                    startDate: c.startDate,
                    isRunning: !c.isRunning,
                  );
                  PromoStorage.saveCampaigns(_campaigns);
                  _loadData();
                },
              ),
              const SizedBox(width: 16),
              GestureDetector(
                onTap: () {
                  _campaigns.remove(c);
                  PromoStorage.saveCampaigns(_campaigns);
                  _loadData();
                },
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.05),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.delete_outline_rounded,
                    size: 16,
                    color: Colors.redAccent,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSmallAction(String label, Color color, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Text(
        label,
        style: GoogleFonts.inter(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }
}

class AdminReviewsScreen extends StatefulWidget {
  const AdminReviewsScreen({super.key});

  @override
  State<AdminReviewsScreen> createState() => _AdminReviewsScreenState();
}

class _AdminReviewsScreenState extends State<AdminReviewsScreen> {
  int _activeTab =
      0; // 0: РќР° РјРѕРґРµСЂР°С†РёРё, 1: РћРїСѓР±Р»РёРєРѕвР°РЅРЅС‹Рµ, 2: Р’СЃРµ
  List<ReviewData> _allReviews = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    setState(() {
      _allReviews = ReviewStorage.getReviews();
    });
  }

  List<ReviewData> get _filteredReviews {
    if (_activeTab == 0)
      return _allReviews
          .where((r) => r.status == ReviewStatus.pending)
          .toList();
    if (_activeTab == 1)
      return _allReviews
          .where((r) => r.status == ReviewStatus.published)
          .toList();
    return _allReviews;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bgColor,
      appBar: AppBar(
        backgroundColor: context.cardColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.black,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Отзывы',
          style: GoogleFonts.inter(
            color: Colors.black,
            fontWeight: FontWeight.w900,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  _buildTab('На модерации', 0),
                  const SizedBox(width: 12),
                  _buildTab('Опубликованные', 1),
                  const SizedBox(width: 12),
                  _buildTab('Все', 2),
                ],
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              itemCount: _filteredReviews.length,
              itemBuilder: (context, index) =>
                  _buildReviewCard(_filteredReviews[index]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTab(String label, int index) {
    bool isSelected = _activeTab == index;
    return GestureDetector(
      onTap: () => setState(() => _activeTab = index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF27AE60) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: isSelected ? Colors.white : Colors.black,
          ),
        ),
      ),
    );
  }

  Widget _buildReviewCard(ReviewData r) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                r.authorName,
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                ),
              ),
              _buildRatingStars(r.rating),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '→ ${r.masterName} · ${_formatDate(r.date)}',
            style: GoogleFonts.inter(
              fontSize: 12,
              color: Colors.black26,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            r.comment,
            style: GoogleFonts.inter(
              fontSize: 14,
              color: Colors.black87,
              fontWeight: FontWeight.w500,
              height: 1.4,
            ),
          ),
          if (r.status == ReviewStatus.pending) ...[
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () =>
                        _updateReviewStatus(r, ReviewStatus.published),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF27AE60),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: Text(
                      'Опубликовать',
                      style: GoogleFonts.inter(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () =>
                        _updateReviewStatus(r, ReviewStatus.rejected),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFFEAEA),
                      foregroundColor: Colors.redAccent,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: Text(
                      'Отклонить',
                      style: GoogleFonts.inter(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ] else if (r.status == ReviewStatus.rejected) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.05),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text(
                  'Отклонен',
                  style: GoogleFonts.inter(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Colors.redAccent,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRatingStars(double rating) {
    return Row(
      children: List.generate(5, (index) {
        return Icon(
          index < rating ? Icons.star_rounded : Icons.star_outline_rounded,
          color: index < rating ? const Color(0xFFFFC107) : Colors.black12,
          size: 16,
        );
      }),
    );
  }

  void _updateReviewStatus(ReviewData r, ReviewStatus newStatus) {
    setState(() {
      r.status = newStatus;
      ReviewStorage.saveReviews(_allReviews);
    });
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date).inDays;
    if (diff == 0) return tr(context, ru: 'Сегодня', en: 'Today', tg: 'Имрӯз');
    if (diff == 1) {
      return tr(context, ru: 'Вчера', en: 'Yesterday', tg: 'Дирӯз');
    }
    if (diff < 7) {
      return tr(
        context,
        ru: '$diff дня назад',
        en: '$diff days ago',
        tg: '$diff рӯз пеш',
      );
    }
    return '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}';
  }
}

class AdminBroadcastScreen extends StatefulWidget {
  const AdminBroadcastScreen({super.key});

  @override
  State<AdminBroadcastScreen> createState() => _AdminBroadcastScreenState();
}

class _AdminBroadcastScreenState extends State<AdminBroadcastScreen> {
  int _activeAudience = 0; // 0: Р’СЃРµ, 1: Р®Р·РµСЂС‹, 2: РњР°СЃС‚РµСЂР°
  int _activeChannel = 0; // 0: PUSH, 1: SMS, 2: EMAIL
  final _titleController = TextEditingController();
  final _textController = TextEditingController();
  List<BroadcastData> _history = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    setState(() {
      _history = BroadcastStorage.getBroadcasts();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bgColor,
      appBar: AppBar(
        backgroundColor: context.cardColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.black,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Рассылка',
          style: GoogleFonts.inter(
            color: Colors.black,
            fontWeight: FontWeight.w900,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildMainForm(),
            const SizedBox(height: 24),
            _buildHistorySection(),
          ],
        ),
      ),
    );
  }

  Widget _buildMainForm() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildLabel('АУДИТОРИЯ'),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildToggleTab(
                  'Все',
                  0,
                  _activeAudience,
                  (val) => setState(() => _activeAudience = val),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildToggleTab(
                  'Юзеры',
                  1,
                  _activeAudience,
                  (val) => setState(() => _activeAudience = val),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildToggleTab(
                  'Мастера',
                  2,
                  _activeAudience,
                  (val) => setState(() => _activeAudience = val),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildLabel('КАНАЛ'),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildToggleTab(
                  'PUSH',
                  0,
                  _activeChannel,
                  (val) => setState(() => _activeChannel = val),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildToggleTab(
                  'SMS',
                  1,
                  _activeChannel,
                  (val) => setState(() => _activeChannel = val),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildToggleTab(
                  'EMAIL',
                  2,
                  _activeChannel,
                  (val) => setState(() => _activeChannel = val),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildLabel('ЗАГОЛОВОК'),
          const SizedBox(height: 8),
          _buildTextField(_titleController, 'Скидка 20% на этой неделе'),
          const SizedBox(height: 24),
          _buildLabel('ТЕКСТ'),
          const SizedBox(height: 8),
          _buildTextField(
            _textController,
            'Только до конца недели — успейте...',
            maxLines: 4,
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: _sendBroadcast,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF27AE60),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Text(
                'Отправить рассылку',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: GoogleFonts.inter(
        fontSize: 10,
        fontWeight: FontWeight.w700,
        color: Colors.black45,
        letterSpacing: 0.5,
      ),
    );
  }

  Widget _buildToggleTab(
    String label,
    int index,
    int activeIndex,
    Function(int) onTap,
  ) {
    bool isSelected = index == activeIndex;
    return GestureDetector(
      onTap: () => onTap(index),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF27AE60) : const Color(0xFFF1F3F4),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: isSelected ? Colors.white : Colors.black45,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String hint, {
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.inter(color: Colors.black26, fontSize: 14),
        filled: true,
        fillColor: const Color(0xFFF1F3F4),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
    );
  }

  Widget _buildHistorySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 16),
          child: Text(
            'История рассылок',
            style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w900),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 15,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _history.length,
            separatorBuilder: (context, index) =>
                const Divider(height: 1, color: Color(0xFFF1F3F4)),
            itemBuilder: (context, index) => _buildHistoryItem(_history[index]),
          ),
        ),
      ],
    );
  }

  Widget _buildHistoryItem(BroadcastData b) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  b.title,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${_formatDate(b.date)} · ${b.recipientsCount} получателей',
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color: Colors.black26,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Text(
            b.channel,
            style: GoogleFonts.inter(
              fontSize: 11,
              fontWeight: FontWeight.w900,
              color: const Color(0xFF27AE60),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date).inDays;
    if (diff == 0) return tr(context, ru: 'Сегодня', en: 'Today', tg: 'Имрӯз');
    if (diff == 1) {
      return tr(context, ru: 'Вчера', en: 'Yesterday', tg: 'Дирӯз');
    }
    return tr(
      context,
      ru: '$diff дня назад',
      en: '$diff days ago',
      tg: '$diff рӯз пеш',
    );
  }

  void _sendBroadcast() {
    if (_titleController.text.isEmpty || _textController.text.isEmpty) return;

    final audience = ['Все', 'Юзеры', 'Мастера'][_activeAudience];
    final channel = ['PUSH', 'SMS', 'EMAIL'][_activeChannel];

    final newBroadcast = BroadcastData(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: _titleController.text,
      text: _textController.text,
      audience: audience,
      channel: channel,
      date: DateTime.now(),
      recipientsCount: audience == 'Все'
          ? 12480
          : (audience == 'Юзеры' ? 8240 : 184),
    );

    setState(() {
      _history.insert(0, newBroadcast);
      BroadcastStorage.saveBroadcasts(_history);

      // Simulate "real work" - add to system notifications
      NotificationStorage.addNotification(
        _titleController.text,
        _textController.text,
      );

      _titleController.clear();
      _textController.clear();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Рассылка «${newBroadcast.title}» отправлена!'),
        backgroundColor: const Color(0xFF27AE60),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

class AdminManagementScreen extends StatefulWidget {
  const AdminManagementScreen({super.key});

  @override
  State<AdminManagementScreen> createState() => _AdminManagementScreenState();
}

class _AdminManagementScreenState extends State<AdminManagementScreen> {
  List<AdminEntry> _admins = [];
  final List<String> _availablePermissions = [
    'Заказы',
    'Мастера',
    'Финансы',
    'Поддержка',
    'Магазин',
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    setState(() {
      _admins = AdminStorage.getAdmins();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bgColor,
      appBar: AppBar(
        backgroundColor: context.cardColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.black,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Администраторы',
          style: GoogleFonts.inter(
            color: Colors.black,
            fontWeight: FontWeight.w900,
            fontSize: 18,
          ),
        ),
        actions: [
          IconButton(
            onPressed: _showAddAdminDialog,
            icon: Container(
              padding: const EdgeInsets.all(6),
              decoration: const BoxDecoration(
                color: Color(0xFF27AE60),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.add, color: Colors.white, size: 20),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: _admins.length,
        itemBuilder: (context, index) => _buildAdminCard(_admins[index]),
      ),
    );
  }

  Widget _buildAdminCard(AdminEntry admin) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F3F4),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(
                  child: Text(
                    admin.name[0].toUpperCase(),
                    style: GoogleFonts.inter(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: const Color(0xFF27AE60),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      admin.name,
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      admin.phone,
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        color: Colors.black45,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              if (admin.role != 'super_admin')
                IconButton(
                  onPressed: () {
                    setState(() {
                      _admins.remove(admin);
                      AdminStorage.saveAdmins(_admins);
                    });
                  },
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: Colors.redAccent,
                    size: 20,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            'ДОСТУПЫ',
            style: GoogleFonts.inter(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: Colors.black45,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _availablePermissions
                .map((p) => _buildPermissionChip(admin, p))
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildPermissionChip(AdminEntry admin, String permission) {
    bool hasAccess = admin.permissions.contains(permission);
    bool isSuper = admin.role == 'super_admin';

    return GestureDetector(
      onTap: isSuper
          ? null
          : () {
              setState(() {
                if (hasAccess) {
                  admin.permissions.remove(permission);
                } else {
                  admin.permissions.add(permission);
                }
                AdminStorage.saveAdmins(_admins);
              });
            },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: hasAccess ? const Color(0xFF27AE60) : const Color(0xFFF1F3F4),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (hasAccess) ...[
              const Icon(Icons.check, color: Colors.white, size: 14),
              const SizedBox(width: 6),
            ],
            Text(
              permission,
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: hasAccess ? Colors.white : Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddAdminDialog() {
    final nameController = TextEditingController();
    final phoneController = TextEditingController();
    final loginController = TextEditingController();
    final pinController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: context.cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Container(
          padding: const EdgeInsets.all(24),
          width: double.infinity,
          constraints: const BoxConstraints(maxWidth: 400),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Новый администратор',
                  style: GoogleFonts.inter(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 24),
                _buildField(nameController, 'ИМЯ И ФАМИЛИЯ', 'Парвиз Назаров'),
                _buildField(phoneController, 'ТЕЛЕФОН', '+992 ...'),
                _buildField(loginController, 'ЛОГИН (НОМЕР)', '900000000'),
                _buildField(pinController, 'ИНКОД (PIN)', '0000'),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: () {
                      if (nameController.text.isEmpty ||
                          loginController.text.isEmpty)
                        return;
                      final newAdmin = AdminEntry(
                        id: 'adm${DateTime.now().millisecondsSinceEpoch}',
                        name: nameController.text,
                        login: loginController.text,
                        password: '123',
                        pin: pinController.text.isEmpty
                            ? '1111'
                            : pinController.text,
                        role: 'admin',
                        phone: phoneController.text,
                        permissions: ['Заказы'],
                      );
                      setState(() {
                        _admins.add(newAdmin);
                        AdminStorage.saveAdmins(_admins);
                      });
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF27AE60),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Text(
                      'Создать',
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildField(
    TextEditingController controller,
    String label,
    String hint,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: Colors.black45,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: GoogleFonts.inter(color: Colors.black26, fontSize: 14),
            filled: true,
            fillColor: const Color(0xFFF1F3F4),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}

class AdminSettingsScreen extends StatefulWidget {
  const AdminSettingsScreen({super.key});

  @override
  State<AdminSettingsScreen> createState() => _AdminSettingsScreenState();
}

class _AdminSettingsScreenState extends State<AdminSettingsScreen> {
  late PlatformSettings _settings;
  final _commissionController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _settings = SettingsStorage.getSettings();
    _commissionController.text = _settings.platformCommission.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bgColor,
      appBar: AppBar(
        backgroundColor: context.cardColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.black,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Настройки платформы',
          style: GoogleFonts.inter(
            color: Colors.black,
            fontWeight: FontWeight.w900,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _buildTogglesSection(),
            const SizedBox(height: 20),
            _buildCommissionSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildTogglesSection() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildToggleItem(
            'Режим обслуживания',
            _settings.maintenanceMode,
            (val) => setState(() => _settings.maintenanceMode = val),
          ),
          _buildDivider(),
          _buildToggleItem(
            'Открытая регистрация',
            _settings.openRegistration,
            (val) => setState(() => _settings.openRegistration = val),
          ),
          _buildDivider(),
          _buildToggleItem(
            'Модерация мастеров',
            _settings.masterModeration,
            (val) => setState(() => _settings.masterModeration = val),
          ),
          _buildDivider(),
          _buildToggleItem(
            'Премодерация отзывов',
            _settings.reviewPreModeration,
            (val) => setState(() => _settings.reviewPreModeration = val),
          ),
          _buildDivider(),
          _buildToggleItem(
            'Промокоды активны',
            _settings.promoCodesActive,
            (val) => setState(() => _settings.promoCodesActive = val),
          ),
        ],
      ),
    );
  }

  Widget _buildToggleItem(String title, bool value, Function(bool) onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w700),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: const Color(0xFF27AE60),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return const Divider(height: 1, color: Color(0xFFF1F3F4));
  }

  Widget _buildCommissionSection() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'КОМИССИЯ ПЛАТФОРМЫ %',
            style: GoogleFonts.inter(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: Colors.black45,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _commissionController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              filled: true,
              fillColor: const Color(0xFFF1F3F4),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
            ),
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: _saveSettings,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF27AE60),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Text(
                'Сохранить',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _saveSettings() {
    _settings.platformCommission =
        int.tryParse(_commissionController.text) ?? 30;
    SettingsStorage.saveSettings(_settings);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Настройки успешно сохранены!'),
        backgroundColor: Color(0xFF27AE60),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

class AdminAuditScreen extends StatefulWidget {
  const AdminAuditScreen({super.key});

  @override
  State<AdminAuditScreen> createState() => _AdminAuditScreenState();
}

class _AdminAuditScreenState extends State<AdminAuditScreen> {
  List<AuditLogData> _logs = [];

  @override
  void initState() {
    super.initState();
    _logs = AuditLogStorage.getLogs();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bgColor,
      appBar: AppBar(
        backgroundColor: context.cardColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.black,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Аудит действий',
          style: GoogleFonts.inter(
            color: Colors.black,
            fontWeight: FontWeight.w900,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: _logs.isEmpty
          ? Center(
              child: Text(
                'Логов пока нет',
                style: GoogleFonts.inter(color: Colors.black45),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              itemCount: _logs.length,
              itemBuilder: (context, index) {
                final log = _logs[index];
                final isFirst = index == 0;
                final isLast = index == _logs.length - 1;

                return Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(
                      top: isFirst ? const Radius.circular(24) : Radius.zero,
                      bottom: isLast ? const Radius.circular(24) : Radius.zero,
                    ),
                  ),
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildTypeDot(log.type),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  RichText(
                                    text: TextSpan(
                                      style: GoogleFonts.inter(
                                        fontSize: 14,
                                        color: Colors.black,
                                        height: 1.4,
                                      ),
                                      children: [
                                        TextSpan(
                                          text: log.adminName,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                        TextSpan(text: ' ${log.action}'),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _formatRelativeDate(log.date),
                                    style: GoogleFonts.inter(
                                      fontSize: 11,
                                      color: Colors.black26,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (!isLast)
                        const Divider(
                          height: 1,
                          color: Color(0xFFF1F3F4),
                          indent: 52,
                        ),
                    ],
                  ),
                );
              },
            ),
    );
  }

  Widget _buildTypeDot(String type) {
    Color color;
    switch (type) {
      case 'system':
        color = const Color(0xFF3498DB);
        break;
      case 'warning':
        color = const Color(0xFFF39C12);
        break;
      default:
        color = const Color(0xFF27AE60);
    }
    return Container(
      margin: const EdgeInsets.only(top: 6),
      width: 8,
      height: 8,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }

  String _formatRelativeDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inMinutes < 60) {
      return '${diff.inMinutes} мин назад';
    } else if (diff.inHours < 24) {
      return '${diff.inHours} ч назад';
    } else if (diff.inDays == 1) {
      return tr(context, ru: 'Вчера', en: 'Yesterday', tg: 'Дирӯз');
    } else {
      return '${diff.inDays} дня';
    }
  }
}

class AdminFinanceScreen extends StatefulWidget {
  const AdminFinanceScreen({super.key});

  @override
  State<AdminFinanceScreen> createState() => _AdminFinanceScreenState();
}

class _AdminFinanceScreenState extends State<AdminFinanceScreen> {
  int _activePeriod = 1; // 0: Р”РµРЅСЊ, 1: РќРµРґРµР»СЏ, 2: РњРµСЃСЏС†

  // User asked to put 0 where numbers are initially
  double _totalRevenue = 0;
  double _averageCheck = 0;
  double _commission = 0;
  String _trend = '+0%';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bgColor,
      appBar: AppBar(
        backgroundColor: context.cardColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.black,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Выручка',
          style: GoogleFonts.inter(
            color: Colors.black,
            fontWeight: FontWeight.w900,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _buildHeaderCard(),
            const SizedBox(height: 20),
            _buildGraphSection(),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _buildSmallStatCard(
                    'Средний чек',
                    '${_averageCheck.toInt()} ₽',
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildSmallStatCard(
                    'Комиссия 15%',
                    '${_commission.toInt()} ₽',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF27AE60), Color(0xFF2ECC71)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF27AE60).withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Всего за период',
            style: GoogleFonts.inter(
              color: Colors.white.withOpacity(0.9),
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${_totalRevenue.toInt()} ₽',
            style: GoogleFonts.inter(
              color: Colors.white,
              fontSize: 36,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(
                Icons.trending_up_rounded,
                color: Colors.white,
                size: 16,
              ),
              const SizedBox(width: 6),
              Text(
                '$_trend к прошлому периоду',
                style: GoogleFonts.inter(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGraphSection() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    const Icon(
                      Icons.stacked_line_chart_rounded,
                      color: Color(0xFF27AE60),
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'График',
                        style: GoogleFonts.inter(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F3F4),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    _buildTab('День', 0),
                    _buildTab('Неделя', 1),
                    _buildTab('Месяц', 2),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 40),
          SizedBox(
            height: 160,
            width: double.infinity,
            child: CustomPaint(painter: LineChartPainter()),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              '0',
              style: GoogleFonts.inter(
                fontSize: 11,
                color: Colors.black26,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTab(String label, int index) {
    bool isActive = _activePeriod == index;
    return GestureDetector(
      onTap: () => setState(() => _activePeriod = index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 5,
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 12,
            fontWeight: isActive ? FontWeight.w800 : FontWeight.w500,
            color: isActive ? Colors.black : Colors.black45,
          ),
        ),
      ),
    );
  }

  Widget _buildSmallStatCard(String label, String value) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 12,
              color: Colors.black45,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w900),
          ),
        ],
      ),
    );
  }
}

class LineChartPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF27AE60)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path();
    path.moveTo(0, size.height * 0.8);
    path.quadraticBezierTo(
      size.width * 0.2,
      size.height * 0.2,
      size.width * 0.4,
      size.height * 0.5,
    );
    path.quadraticBezierTo(
      size.width * 0.6,
      size.height * 0.8,
      size.width * 0.8,
      size.height * 0.3,
    );
    path.lineTo(size.width, size.height * 0.6);

    final areaPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          const Color(0xFF27AE60).withOpacity(0.2),
          const Color(0xFF27AE60).withOpacity(0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final areaPath = Path.from(path);
    areaPath.lineTo(size.width, size.height);
    areaPath.lineTo(0, size.height);
    areaPath.close();

    canvas.drawPath(areaPath, areaPaint);
    canvas.drawPath(path, paint);

    final dotPaint = Paint()..color = const Color(0xFF27AE60);
    canvas.drawCircle(Offset(0, size.height * 0.8), 4, dotPaint);
    canvas.drawCircle(Offset(size.width * 0.4, size.height * 0.5), 4, dotPaint);
    canvas.drawCircle(Offset(size.width * 0.8, size.height * 0.3), 4, dotPaint);
    canvas.drawCircle(Offset(size.width, size.height * 0.6), 4, dotPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ============================================================
// --- Admin New Users Screen ---
// ============================================================

enum NewUserStatus { pending, approved, rejected }

class NewUserEntry {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String role; // 'Клиент' | 'Мастер'
  final String regDate;
  final String regTime;
  NewUserStatus status;

  NewUserEntry({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    required this.regDate,
    required this.regTime,
    this.status = NewUserStatus.pending,
  });
}

class AdminNewUsersScreen extends StatefulWidget {
  const AdminNewUsersScreen({super.key});

  @override
  State<AdminNewUsersScreen> createState() => _AdminNewUsersScreenState();
}

class _AdminNewUsersScreenState extends State<AdminNewUsersScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _roleFilter = 'Все роли';

  @override
  void initState() {
    super.initState();
    _pullRemote();
  }

  Future<void> _pullRemote() async {
    await RemoteUserRegistry.syncIntoLocal(UserStorage.importRemoteUser);
    if (mounted) setState(() {});
  }

  List<NewUserEntry> get _allUsers {
    final pending = PendingUserStorage.getPendingUsers();
    final pendingPhones = pending.map((e) => e.phone).toSet();
    final out = <NewUserEntry>[];
    for (final u in pending) {
      out.add(
        NewUserEntry(
          id: u.phone,
          name: u.name,
          email: '—',
          phone: u.phone,
          role: u.role,
          regDate: u.regDate,
          regTime: '--:--',
          status: NewUserStatus.pending,
        ),
      );
    }
    for (final phone in UserStorage.allRegisteredUserPhones()) {
      if (pendingPhones.contains(phone)) continue;
      final user = UserStorage.getUser(phone);
      if (user == null) continue;
      out.add(
        NewUserEntry(
          id: phone,
          name: user.name,
          email: '—',
          phone: phone,
          role: user.role,
          regDate: user.regDate,
          regTime: '--:--',
          status: NewUserStatus.approved,
        ),
      );
    }
    return out;
  }

  List<NewUserEntry> get _filteredUsers {
    return _allUsers.where((u) {
      final q = _searchQuery.toLowerCase();
      final matchesSearch =
          q.isEmpty ||
          u.name.toLowerCase().contains(q) ||
          u.email.toLowerCase().contains(q) ||
          u.phone.contains(q);
      final matchesRole = _roleFilter == 'Все роли' || u.role == _roleFilter;
      return matchesSearch && matchesRole;
    }).toList();
  }

  Future<void> _approveUser(NewUserEntry u) async {
    await PendingUserStorage.removeUser(u.phone);
    if (!mounted) return;
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${u.name} одобрен(а)'),
        backgroundColor: const Color(0xFF27AE60),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Future<void> _rejectUser(NewUserEntry u) async {
    await PendingUserStorage.removeUser(u.phone);
    await UserStorage.unregister(u.phone);
    if (!mounted) return;
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${u.name} отклонён(а)'),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredUsers;
    final pendingCount = _allUsers
        .where((u) => u.status == NewUserStatus.pending)
        .length;

    return Scaffold(
      backgroundColor: context.bgColor,
      appBar: AppBar(
        backgroundColor: context.cardColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.black,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          context.l10n.newUsersTitle,
          style: GoogleFonts.inter(
            color: Colors.black,
            fontWeight: FontWeight.w900,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Subtitle
            Text(
              context.l10n.newUsersSubtitle,
              style: GoogleFonts.inter(fontSize: 13, color: Colors.grey[600]),
            ),
            const SizedBox(height: 20),

            // Stats Row
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _buildStatChip(
                  Icons.person_add_outlined,
                  _allUsers.length.toString(),
                  'Новых пользователей',
                  'Всего',
                  const Color(0xFF4CAF50),
                  const Color(0xFFE8F5E9),
                ),
                _buildStatChip(
                  Icons.calendar_today_outlined,
                  '0',
                  'Новых пользователей',
                  'За неделю',
                  const Color(0xFF2196F3),
                  const Color(0xFFE3F2FD),
                ),
                _buildStatChip(
                  Icons.date_range_outlined,
                  '0',
                  'Новых пользователей',
                  'За месяц',
                  const Color(0xFF9C27B0),
                  const Color(0xFFF3E5F5),
                ),
                _buildStatChip(
                  Icons.hourglass_empty_rounded,
                  pendingCount.toString(),
                  'Ожидают проверки',
                  'Сейчас',
                  const Color(0xFFFF9800),
                  const Color(0xFFFFF3E0),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Search & Filters
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.03),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Search Bar
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 44,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF5F5F5),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: TextField(
                            controller: _searchController,
                            onChanged: (v) => setState(() => _searchQuery = v),
                            style: GoogleFonts.inter(fontSize: 14),
                            decoration: InputDecoration(
                              hintText: 'Поиск по имени, email или телефону...',
                              hintStyle: GoogleFonts.inter(
                                fontSize: 13,
                                color: Colors.grey[400],
                              ),
                              prefixIcon: Icon(
                                Icons.search,
                                color: Colors.grey[400],
                                size: 20,
                              ),
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 12,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Role filter
                      Container(
                        height: 44,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF5F5F5),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _roleFilter,
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              color: Colors.black87,
                            ),
                            items: ['Все роли', 'Клиент', 'Мастер']
                                .map(
                                  (r) => DropdownMenuItem(
                                    value: r,
                                    child: Text(
                                      r,
                                      style: GoogleFonts.inter(fontSize: 13),
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) => setState(() => _roleFilter = v!),
                            icon: const Icon(
                              Icons.keyboard_arrow_down_rounded,
                              size: 18,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Table
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.03),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Table Header
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 14,
                    ),
                    decoration: const BoxDecoration(
                      color: Color(0xFFF8F9FA),
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(20),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: Text(
                            context.l10n.userLabel,
                            style: GoogleFonts.inter(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Colors.grey[600],
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 3,
                          child: Text(
                            'Роль / Дата',
                            style: GoogleFonts.inter(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Colors.grey[600],
                            ),
                          ),
                        ),
                        SizedBox(
                          width: 70,
                          child: Text(
                            'Действие',
                            style: GoogleFonts.inter(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Colors.grey[600],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Table Rows
                  ...filtered.asMap().entries.map((entry) {
                    final idx = entry.key;
                    final user = entry.value;
                    return Column(
                      children: [
                        if (idx > 0)
                          Divider(height: 1, color: const Color(0xFFF0F0F0)),
                        _buildUserRow(user),
                      ],
                    );
                  }),
                  // Empty state
                  if (filtered.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(40),
                      child: Column(
                        children: [
                          Icon(
                            Icons.person_search,
                            size: 48,
                            color: Colors.grey[300],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Пользователи не найдены',
                            style: GoogleFonts.inter(color: Colors.grey[500]),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildStatChip(
    IconData icon,
    String value,
    String label,
    String sub,
    Color iconColor,
    Color bgColor,
  ) {
    return Container(
      width: 160,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 18),
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: const Color(0xFF1A1C1E),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF1A1C1E),
            ),
          ),
          Text(
            sub,
            style: GoogleFonts.inter(fontSize: 10, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  Widget _buildUserRow(NewUserEntry user) {
    final initials = user.name
        .split(' ')
        .take(2)
        .map((w) => w.isNotEmpty ? w[0] : '')
        .join();
    final avatarColors = [
      const Color(0xFF4CAF50),
      const Color(0xFF2196F3),
      const Color(0xFF9C27B0),
      const Color(0xFFFF9800),
    ];
    final color = avatarColors[user.id.hashCode % avatarColors.length];
    final isApproved = user.status == NewUserStatus.approved;
    final isRejected = user.status == NewUserStatus.rejected;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          // User info
          Expanded(
            flex: 3,
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      initials,
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: color,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.name,
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF1A1C1E),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        user.phone,
                        style: GoogleFonts.inter(
                          fontSize: 10,
                          color: Colors.grey[500],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Role & Date
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.role,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF1A1C1E),
                  ),
                ),
                Text(
                  user.regDate,
                  style: GoogleFonts.inter(
                    fontSize: 10,
                    color: Colors.grey[500],
                  ),
                ),
              ],
            ),
          ),
          // Actions
          SizedBox(
            width: 70,
            child: Row(
              children: [
                _buildActionBtn(
                  isApproved ? Icons.check_circle : Icons.check_circle_outline,
                  isApproved ? const Color(0xFF27AE60) : Colors.grey[300]!,
                  () => _approveUser(user),
                  isApproved || isRejected,
                ),
                const SizedBox(width: 8),
                _buildActionBtn(
                  isRejected ? Icons.cancel : Icons.cancel_outlined,
                  isRejected ? Colors.redAccent : Colors.grey[300]!,
                  () => _rejectUser(user),
                  isApproved || isRejected,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionBtn(
    IconData icon,
    Color color,
    VoidCallback onTap,
    bool disabled,
  ) {
    return InkWell(
      onTap: disabled ? null : onTap,
      child: Icon(icon, color: color, size: 28),
    );
  }
}

class SmoothLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF27AE60)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          const Color(0xFF27AE60).withOpacity(0.1),
          const Color(0xFF27AE60).withOpacity(0.0),
        ],
      ).createShader(Rect.fromLTRB(0, 0, size.width, size.height));

    final path = Path();
    final points = [
      Offset(0, size.height * 0.7),
      Offset(size.width * 0.25, size.height * 0.4),
      Offset(size.width * 0.45, size.height * 0.55),
      Offset(size.width * 0.75, size.height * 0.2),
      Offset(size.width, size.height * 0.5),
    ];

    path.moveTo(points[0].dx, points[0].dy);

    for (var i = 0; i < points.length - 1; i++) {
      final p0 = points[i];
      final p1 = points[i + 1];
      final controlPoint1 = Offset(p0.dx + (p1.dx - p0.dx) / 2, p0.dy);
      final controlPoint2 = Offset(p0.dx + (p1.dx - p0.dx) / 2, p1.dy);
      path.cubicTo(
        controlPoint1.dx,
        controlPoint1.dy,
        controlPoint2.dx,
        controlPoint2.dy,
        p1.dx,
        p1.dy,
      );
    }

    // Draw Fill
    final fillPath = Path.from(path);
    fillPath.lineTo(size.width, size.height);
    fillPath.lineTo(0, size.height);
    fillPath.close();
    canvas.drawPath(fillPath, fillPaint);

    // Draw Line
    canvas.drawPath(path, paint);

    // Draw Dots
    final dotPaint = Paint()..color = const Color(0xFF27AE60);
    for (var p in points) {
      canvas.drawCircle(p, 5, dotPaint);
      canvas.drawCircle(p, 3, Paint()..color = Colors.white);
      canvas.drawCircle(p, 2, dotPaint);
    }

    // Draw 0 Label
    final textPainter = TextPainter(
      text: TextSpan(
        text: '0',
        style: GoogleFonts.inter(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.black26,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(canvas, Offset(0, size.height - 20));
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

// ============================================================
// --- Admin Rating Screen ---
// ============================================================

class AdminRatingScreen extends StatelessWidget {
  const AdminRatingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bgColor,
      appBar: AppBar(
        backgroundColor: context.cardColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.black,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Рейтинг платформы',
          style: GoogleFonts.inter(
            color: Colors.black,
            fontWeight: FontWeight.w900,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // Top Rating Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(40),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.02),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Text(
                    '0.0',
                    style: GoogleFonts.inter(
                      fontSize: 84,
                      fontWeight: FontWeight.w900,
                      color: const Color(0xFF1A1C1E),
                      letterSpacing: -2,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      5,
                      (index) => const Icon(
                        Icons.star_rounded,
                        color: Color(0xFFF1F3F4),
                        size: 40,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'На основе 0 отзывов',
                    style: GoogleFonts.inter(
                      fontSize: 15,
                      color: Colors.black45,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Distribution Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(40),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.02),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                children: [
                  _buildRatingRow('5', 0.0),
                  const SizedBox(height: 20),
                  _buildRatingRow('4', 0.0),
                  const SizedBox(height: 20),
                  _buildRatingRow('3', 0.0),
                  const SizedBox(height: 20),
                  _buildRatingRow('2', 0.0),
                  const SizedBox(height: 20),
                  _buildRatingRow('1', 0.0),
                ],
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildRatingRow(String label, double percent) {
    return Row(
      children: [
        SizedBox(
          width: 20,
          child: Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF1A1C1E),
            ),
          ),
        ),
        const SizedBox(width: 8),
        const Icon(Icons.star_rounded, color: Colors.orange, size: 20),
        const SizedBox(width: 16),
        Expanded(
          child: Container(
            height: 8,
            decoration: BoxDecoration(
              color: const Color(0xFFF1F3F4),
              borderRadius: BorderRadius.circular(4),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: percent,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.orange,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        SizedBox(
          width: 40,
          child: Text(
            '${(percent * 100).toInt()}%',
            textAlign: TextAlign.end,
            style: GoogleFonts.inter(
              fontSize: 14,
              color: Colors.black26,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}
