import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/services.dart';
import 'dart:html' as html;
import 'data/app_data.dart';

final ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.light);
final ValueNotifier<bool> masterApplicationSent = ValueNotifier(false);

extension ThemeColors on BuildContext {
  Color get bgColor => Theme.of(this).scaffoldBackgroundColor;
  Color get scaffoldBackgroundColor => Theme.of(this).scaffoldBackgroundColor;
  Color get primaryColor => Theme.of(this).colorScheme.primary;
  Color get cardColor => Theme.of(this).cardColor;
  Color get textColor => Theme.of(this).textTheme.bodyLarge?.color ?? Colors.black;
  Color get textSecondary => Theme.of(this).textTheme.bodyMedium?.color ?? Colors.grey;
  Color get hintColor => Theme.of(this).hintColor;
  Color get dividerColor => Theme.of(this).dividerColor;
  Color get surfaceColor => Theme.of(this).colorScheme.surfaceContainerHighest;
}

void main() {
  // Восстановить сессию из localStorage при старте
  final savedPhone = html.window.localStorage['session_phone'] ?? '';
  final savedPin   = html.window.localStorage['session_pin']   ?? '';
  if (savedPhone.isNotEmpty && savedPin.isNotEmpty) {
    GlobalState.userPhone = savedPhone;
    GlobalState.userPin   = savedPin;
    GlobalState.isLoggedIn = true;
  }
  runApp(const MasterChasApp());
}

class MasterChasApp extends StatelessWidget {
  const MasterChasApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (_, ThemeMode currentMode, __) {
        return MaterialApp(
          title: 'Мастер ТЧ',
          debugShowCheckedModeBanner: false,
          themeMode: currentMode,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF4CAF50), brightness: Brightness.light),
            scaffoldBackgroundColor: context.bgColor,
            cardColor: context.cardColor,
            dividerColor: context.dividerColor,
            useMaterial3: true,
            textTheme: GoogleFonts.interTextTheme().copyWith(
              bodyLarge: TextStyle(color: context.textColor),
              bodyMedium: TextStyle(color: context.textSecondary),
            ),
          ),
          darkTheme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF4CAF50), brightness: Brightness.dark).copyWith(
              surfaceContainerHighest: const Color(0xFF2C2C2C),
            ),
            scaffoldBackgroundColor: const Color(0xFF121212),
            cardColor: const Color(0xFF1E1E1E),
            dividerColor: const Color(0xFF333333),
            useMaterial3: true,
            textTheme: GoogleFonts.interTextTheme().copyWith(
              bodyLarge: TextStyle(color: context.cardColor),
              bodyMedium: const TextStyle(color: Color(0xFFAAAAAA)),
            ),
          ),
          home: GlobalState.isLoggedIn ? const DashboardScreen() : const OnboardingScreen(),
        );
      },
    );
  }
}

// --- Data Models & State ---
class GlobalState {
  static String userPhone = "";
  static String userPin = "";
  static bool isLoggedIn = false;
  static final ValueNotifier<Set<String>> favoritesNotifier = ValueNotifier({});
  static final ValueNotifier<List<Order>> ordersNotifier = ValueNotifier([]);

  /// Получить имя для отображения (динамически)
  static String get displayName {
    if (userPhone.isEmpty) return "Пользователь";
    // Сначала ищем среди мастеров
    final master = UserStorage.findMasterByPhone(userPhone);
    if (master != null) return master.name.split(' ')[0]; // Только имя (без фамилии)
    // Потом среди обычных пользователей
    final user = UserStorage.getUser(userPhone);
    if (user != null) return user.name;
    return "Пользователь";
  }

  /// Получить инициалы
  static String get initials {
    if (userPhone.isEmpty) return "П";
    final master = UserStorage.findMasterByPhone(userPhone);
    if (master != null) {
      final names = master.name.split(' ');
      return names.length > 1 ? "${names[0][0]}${names[1][0]}" : names[0][0];
    }
    final user = UserStorage.getUser(userPhone);
    if (user != null) return user.name[0];
    return "П";
  }

  /// Сохранить сессию в localStorage
  static void saveSession() {
    html.window.localStorage['session_phone'] = userPhone;
    html.window.localStorage['session_pin']   = userPin;
    isLoggedIn = true;
  }

  /// Очистить сессию (выход)
  static void clearSession() {
    html.window.localStorage.remove('session_phone');
    html.window.localStorage.remove('session_pin');
    userPhone = '';
    userPin = '';
    isLoggedIn = false;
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

  Order({required this.id, required this.serviceName, required this.date, required this.price, required this.status});
}

class PaymentRecord {
  final String id;
  final String title;
  final int amount;
  final String date;
  final IconData icon;

  PaymentRecord({required this.id, required this.title, required this.amount, required this.date, required this.icon});
}


class Product {
  final String id;
  final String name;
  final int price;
  final String imageUrl;

  Product({required this.id, required this.name, required this.price, required this.imageUrl});
}

class CartItem {
  final Product product;
  int quantity;

  CartItem({required this.product, this.quantity = 1});
}



// --- Services Data Models ---
class ServiceCategory {
  final String name;
  final String iconName;
  final IconData icon;
  final Color bgColor;
  final Color iconColor;
  final List<PriceServiceItem> services;

  ServiceCategory({
    required this.name,
    required this.iconName,
    required this.icon,
    required this.bgColor,
    required this.iconColor,
    required this.services,
  });
}

class PriceServiceItem {
  final String name;
  final String unit;
  final int priceMin;
  final int priceAvg;
  final int priceMax;

  PriceServiceItem({
    required this.name,
    required this.unit,
    required this.priceMin,
    required this.priceAvg,
    required this.priceMax,
  });
}

class AppData {
  static List<ServiceCategory> categories = [
    ServiceCategory(
      name: 'Электрика',
      iconName: 'Zap',
      icon: Icons.bolt_rounded,
      bgColor: const Color(0xFFFFF4E5),
      iconColor: const Color(0xFFFF9800),
      services: [
        PriceServiceItem(name: 'Установка розетки', unit: 'шт', priceMin: 30, priceAvg: 55, priceMax: 80),
        PriceServiceItem(name: 'Замена выключателя', unit: 'шт', priceMin: 25, priceAvg: 43, priceMax: 60),
        PriceServiceItem(name: 'Установка люстры', unit: 'шт', priceMin: 50, priceAvg: 125, priceMax: 200),
        PriceServiceItem(name: 'Прокладка проводки', unit: 'м', priceMin: 20, priceAvg: 40, priceMax: 60),
        PriceServiceItem(name: 'Монтаж электрощита', unit: 'шт', priceMin: 200, priceAvg: 500, priceMax: 800),
        PriceServiceItem(name: 'Установка автомата', unit: 'шт', priceMin: 40, priceAvg: 80, priceMax: 120),
        PriceServiceItem(name: 'Диагностика электрики', unit: 'шт', priceMin: 50, priceAvg: 100, priceMax: 150),
        PriceServiceItem(name: 'Установка счетчика', unit: 'шт', priceMin: 100, priceAvg: 200, priceMax: 300),
      ],
    ),
    ServiceCategory(
      name: 'Сантехника',
      iconName: 'Droplets',
      icon: Icons.water_drop_rounded,
      bgColor: const Color(0xFFE5F1FF),
      iconColor: const Color(0xFF2196F3),
      services: [
        PriceServiceItem(name: 'Замена смесителя', unit: 'шт', priceMin: 80, priceAvg: 140, priceMax: 200),
        PriceServiceItem(name: 'Установка унитаза', unit: 'шт', priceMin: 150, priceAvg: 275, priceMax: 400),
        PriceServiceItem(name: 'Прочистка канализации', unit: 'шт', priceMin: 100, priceAvg: 200, priceMax: 300),
        PriceServiceItem(name: 'Установка раковины', unit: 'шт', priceMin: 100, priceAvg: 175, priceMax: 250),
        PriceServiceItem(name: 'Замена труб', unit: 'м', priceMin: 50, priceAvg: 100, priceMax: 150),
        PriceServiceItem(name: 'Установка бойлера', unit: 'шт', priceMin: 200, priceAvg: 350, priceMax: 500),
        PriceServiceItem(name: 'Ремонт душевой кабины', unit: 'шт', priceMin: 100, priceAvg: 225, priceMax: 350),
        PriceServiceItem(name: 'Установка счетчика воды', unit: 'шт', priceMin: 80, priceAvg: 140, priceMax: 200),
      ],
    ),
    ServiceCategory(
      name: 'Отделка',
      iconName: 'Paintbrush',
      icon: Icons.brush_rounded,
      bgColor: const Color(0xFFE8F5E9),
      iconColor: const Color(0xFF4CAF50),
      services: [
        PriceServiceItem(name: 'Шпаклевка стен', unit: 'м2', priceMin: 20, priceAvg: 40, priceMax: 60),
        PriceServiceItem(name: 'Штукатурка стен', unit: 'м2', priceMin: 25, priceAvg: 48, priceMax: 70),
        PriceServiceItem(name: 'Поклейка обоев', unit: 'м2', priceMin: 20, priceAvg: 40, priceMax: 60),
        PriceServiceItem(name: 'Укладка плитки', unit: 'м2', priceMin: 50, priceAvg: 90, priceMax: 130),
        PriceServiceItem(name: 'Установка гипсокартона', unit: 'м2', priceMin: 40, priceAvg: 75, priceMax: 110),
        PriceServiceItem(name: 'Откосы и проемы', unit: 'м', priceMin: 30, priceAvg: 55, priceMax: 80),
      ],
    ),
    ServiceCategory(
      name: 'Мебель и двери',
      iconName: 'Sofa',
      icon: Icons.chair_rounded,
      bgColor: const Color(0xFFFFF3E0),
      iconColor: const Color(0xFFFF9800),
      services: [
        PriceServiceItem(name: 'Сборка шкафа', unit: 'шт', priceMin: 120, priceAvg: 210, priceMax: 300),
        PriceServiceItem(name: 'Сборка кухни', unit: 'шт', priceMin: 300, priceAvg: 650, priceMax: 1000),
        PriceServiceItem(name: 'Установка межкомнатной двери', unit: 'шт', priceMin: 150, priceAvg: 275, priceMax: 400),
        PriceServiceItem(name: 'Установка замка', unit: 'шт', priceMin: 80, priceAvg: 140, priceMax: 200),
        PriceServiceItem(name: 'Регулировка дверей', unit: 'шт', priceMin: 50, priceAvg: 90, priceMax: 130),
        PriceServiceItem(name: 'Навеска полок', unit: 'шт', priceMin: 30, priceAvg: 65, priceMax: 100),
      ],
    ),
    ServiceCategory(
      name: 'Умный дом',
      iconName: 'Cpu',
      icon: Icons.memory_rounded,
      bgColor: const Color(0xFFF3E5F5),
      iconColor: const Color(0xFF9C27B0),
      services: [
        PriceServiceItem(name: 'Установка видеодомофона', unit: 'шт', priceMin: 200, priceAvg: 400, priceMax: 600),
        PriceServiceItem(name: 'Установка умного замка', unit: 'шт', priceMin: 150, priceAvg: 325, priceMax: 500),
        PriceServiceItem(name: 'Установка датчиков движения', unit: 'шт', priceMin: 50, priceAvg: 90, priceMax: 130),
        PriceServiceItem(name: 'Установка умного освещения', unit: 'шт', priceMin: 80, priceAvg: 165, priceMax: 250),
        PriceServiceItem(name: 'Настройка умного дома', unit: 'шт', priceMin: 200, priceAvg: 500, priceMax: 800),
      ],
    ),
    ServiceCategory(
      name: 'Видеонаблюдение',
      iconName: 'Camera',
      icon: Icons.videocam_rounded,
      bgColor: const Color(0xFFE8EAF6),
      iconColor: const Color(0xFF3F51B5),
      services: [
        PriceServiceItem(name: 'Установка камеры', unit: 'шт', priceMin: 120, priceAvg: 210, priceMax: 300),
        PriceServiceItem(name: 'Монтаж видеорегистратора', unit: 'шт', priceMin: 200, priceAvg: 350, priceMax: 500),
        PriceServiceItem(name: 'Прокладка кабеля для камер', unit: 'м', priceMin: 10, priceAvg: 20, priceMax: 30),
        PriceServiceItem(name: 'Настройка удаленного доступа', unit: 'шт', priceMin: 80, priceAvg: 140, priceMax: 200),
        PriceServiceItem(name: 'Обслуживание CCTV', unit: 'шт', priceMin: 100, priceAvg: 200, priceMax: 300),
      ],
    ),
    ServiceCategory(
      name: 'Уборка',
      iconName: 'Sparkles',
      icon: Icons.cleaning_services_rounded,
      bgColor: const Color(0xFFE0F2F1),
      iconColor: const Color(0xFF009688),
      services: [
        PriceServiceItem(name: 'Генеральная уборка', unit: 'м2', priceMin: 15, priceAvg: 23, priceMax: 30),
        PriceServiceItem(name: 'Уборка после ремонта', unit: 'м2', priceMin: 20, priceAvg: 30, priceMax: 40),
        PriceServiceItem(name: 'Мытье окон', unit: 'шт', priceMin: 30, priceAvg: 55, priceMax: 80),
        PriceServiceItem(name: 'Химчистка мебели', unit: 'шт', priceMin: 80, priceAvg: 140, priceMax: 200),
        PriceServiceItem(name: 'Уборка офиса', unit: 'м2', priceMin: 10, priceAvg: 18, priceMax: 25),
        PriceServiceItem(name: 'Уборка кухни', unit: 'шт', priceMin: 80, priceAvg: 140, priceMax: 200),
      ],
    ),
    ServiceCategory(
      name: 'Кондиционеры',
      iconName: 'Wind',
      icon: Icons.ac_unit_rounded,
      bgColor: const Color(0xFFE1F5FE),
      iconColor: const Color(0xFF03A9F4),
      services: [
        PriceServiceItem(name: 'Установка кондиционера', unit: 'шт', priceMin: 300, priceAvg: 550, priceMax: 800),
        PriceServiceItem(name: 'Чистка кондиционера', unit: 'шт', priceMin: 100, priceAvg: 175, priceMax: 250),
        PriceServiceItem(name: 'Заправка фреоном', unit: 'шт', priceMin: 150, priceAvg: 250, priceMax: 350),
        PriceServiceItem(name: 'Ремонт кондиционера', unit: 'шт', priceMin: 150, priceAvg: 350, priceMax: 550),
        PriceServiceItem(name: 'Демонтаж кондиционера', unit: 'шт', priceMin: 120, priceAvg: 210, priceMax: 300),
      ],
    ),
    ServiceCategory(
      name: 'Отопление',
      iconName: 'Flame',
      icon: Icons.local_fire_department_rounded,
      bgColor: const Color(0xFFFBE9E7),
      iconColor: const Color(0xFFFF5722),
      services: [
        PriceServiceItem(name: 'Установка радиатора', unit: 'шт', priceMin: 150, priceAvg: 275, priceMax: 400),
        PriceServiceItem(name: 'Замена радиатора', unit: 'шт', priceMin: 200, priceAvg: 350, priceMax: 500),
        PriceServiceItem(name: 'Промывка системы отопления', unit: 'шт', priceMin: 300, priceAvg: 550, priceMax: 800),
        PriceServiceItem(name: 'Установка котла', unit: 'шт', priceMin: 500, priceAvg: 1250, priceMax: 2000),
        PriceServiceItem(name: 'Ремонт котла', unit: 'шт', priceMin: 200, priceAvg: 500, priceMax: 800),
        PriceServiceItem(name: 'Монтаж теплого пола', unit: 'м2', priceMin: 300, priceAvg: 650, priceMax: 1000),
      ],
    ),
    ServiceCategory(
      name: 'Малярные работы',
      iconName: 'PaintBucket',
      icon: Icons.format_paint_rounded,
      bgColor: const Color(0xFFFCE4EC),
      iconColor: const Color(0xFFE91E63),
      services: [
        PriceServiceItem(name: 'Покраска стен', unit: 'м2', priceMin: 25, priceAvg: 43, priceMax: 60),
        PriceServiceItem(name: 'Покраска потолка', unit: 'м2', priceMin: 30, priceAvg: 50, priceMax: 70),
        PriceServiceItem(name: 'Покраска фасада', unit: 'м2', priceMin: 35, priceAvg: 58, priceMax: 80),
        PriceServiceItem(name: 'Покраска труб и батарей', unit: 'м', priceMin: 20, priceAvg: 35, priceMax: 50),
        PriceServiceItem(name: 'Декоративная покраска', unit: 'м2', priceMin: 50, priceAvg: 100, priceMax: 150),
      ],
    ),
    ServiceCategory(
      name: 'Полы и ламинат',
      iconName: 'Layers',
      icon: Icons.layers_rounded,
      bgColor: const Color(0xFFEFEBE9),
      iconColor: const Color(0xFF795548),
      services: [
        PriceServiceItem(name: 'Укладка ламината', unit: 'м2', priceMin: 45, priceAvg: 73, priceMax: 100),
        PriceServiceItem(name: 'Укладка линолеума', unit: 'м2', priceMin: 25, priceAvg: 43, priceMax: 60),
        PriceServiceItem(name: 'Стяжка пола', unit: 'м2', priceMin: 30, priceAvg: 55, priceMax: 80),
        PriceServiceItem(name: 'Укладка паркета', unit: 'м2', priceMin: 60, priceAvg: 105, priceMax: 150),
        PriceServiceItem(name: 'Ремонт пола', unit: 'м2', priceMin: 30, priceAvg: 60, priceMax: 90),
        PriceServiceItem(name: 'Наливной пол', unit: 'м2', priceMin: 40, priceAvg: 70, priceMax: 100),
      ],
    ),
    ServiceCategory(
      name: 'Другие услуги',
      iconName: 'MoreHorizontal',
      icon: Icons.more_horiz_rounded,
      bgColor: const Color(0xFFECEFF1),
      iconColor: const Color(0xFF607D8B),
      services: [
        PriceServiceItem(name: 'Мелкий ремонт', unit: 'шт', priceMin: 50, priceAvg: 125, priceMax: 200),
        PriceServiceItem(name: 'Навеска карниза', unit: 'шт', priceMin: 40, priceAvg: 80, priceMax: 120),
        PriceServiceItem(name: 'Установка зеркала', unit: 'шт', priceMin: 30, priceAvg: 65, priceMax: 100),
        PriceServiceItem(name: 'Навеска телевизора', unit: 'шт', priceMin: 50, priceAvg: 100, priceMax: 150),
        PriceServiceItem(name: 'Сборка и установка аксессуаров', unit: 'шт', priceMin: 40, priceAvg: 95, priceMax: 150),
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
  orderCount: 24,
  favoriteCount: 5,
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
            pageBuilder: (context, animation, secondaryAnimation) => const LoginScreen(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(opacity: animation, child: child);
            },
            transitionDuration: const Duration(milliseconds: 400),
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.cardColor,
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
                    child: AnimatedScale(
                      scale: _isHovered ? 1.1 : 1.0,
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeOutCubic,
                      child: Container(
                        width: 140,
                        height: 140,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(45),
                          gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF66BB6A), Color(0xFF43A047)]),
                          boxShadow: [BoxShadow(color: const Color(0xFF4CAF50).withOpacity(0.3), blurRadius: 30, offset: const Offset(0, 15))],
                        ),
                        child: Center(child: Icon(Icons.build_outlined, size: 70, color: context.cardColor)),
                      ),
                    ).animate().fadeIn(duration: 600.ms).scale(delay: 100.ms, duration: 400.ms, curve: Curves.easeOutBack),
                  ),
                  const SizedBox(height: 48),
                  Text('Мастер ТЧ', style: GoogleFonts.inter(fontSize: 40, fontWeight: FontWeight.w800, color: context.textColor, letterSpacing: -1)).animate().fadeIn(delay: 200.ms, duration: 400.ms).slideY(begin: 0.2, end: 0),
                  const SizedBox(height: 12),
                  Text('Найди мастера за минуту', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w500, color: context.textSecondary)).animate().fadeIn(delay: 400.ms, duration: 400.ms),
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

  void _handleContinue() async {
    if (_phoneController.text.length != 9) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Номер должен состоять из 9 цифр'), backgroundColor: Colors.red));
      return;
    }
    String phone = _phoneController.text;
    GlobalState.userPhone = phone;
    
    // Проверяем, есть ли такой мастер или зарегистрированный пользователь
    bool exists = UserStorage.isRegistered(phone) || UserStorage.findMasterByPhone(phone) != null;
    
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 500));
    if (mounted) {
      Navigator.of(context).push(PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => PinCodeScreen(isLogin: exists), 
        transitionsBuilder: (context, animation, secondaryAnimation, child) => SlideTransition(
          position: animation.drive(Tween(begin: const Offset(1, 0), end: Offset.zero).chain(CurveTween(curve: Curves.easeOutCubic))), 
          child: child
        ), 
        transitionDuration: const Duration(milliseconds: 400)
      ));
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.cardColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              Row(children: [Container(width: 40, height: 40, decoration: BoxDecoration(color: Color(0xFF4CAF50), borderRadius: BorderRadius.circular(12)), child: Icon(Icons.build_outlined, size: 20, color: context.cardColor)), SizedBox(width: 12), Text('Мастер ТЧ', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w700, color: context.textColor))]),
              const SizedBox(height: 60),
              Text('Добро пожаловать', style: GoogleFonts.inter(fontSize: 32, fontWeight: FontWeight.w800, color: context.textColor)),
              const SizedBox(height: 12),
              Text('Введите номер телефона — мы отправим код подтверждения', style: GoogleFonts.inter(fontSize: 16, color: context.textSecondary, height: 1.5)),
              const SizedBox(height: 48),
              Text('НОМЕР ТЕЛЕФОНА', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w700, color: context.textSecondary, letterSpacing: 1.2)),
              const SizedBox(height: 12),
              Container(
                height: 64, 
                decoration: BoxDecoration(border: Border.all(color: context.dividerColor, width: 2), borderRadius: BorderRadius.circular(16)), 
                padding: EdgeInsets.symmetric(horizontal: 16), 
                child: Row(
                  children: [
                    Icon(Icons.phone_outlined, color: context.textSecondary), 
                    SizedBox(width: 12), 
                    Text('+992', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w700, color: context.textColor)), 
                    SizedBox(width: 8), 
                    Expanded(
                      child: TextField(
                        controller: _phoneController, 
                        keyboardType: TextInputType.number, 
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(9),
                        ],
                        style: GoogleFonts.inter(fontSize: 18, color: context.textColor), 
                        decoration: InputDecoration(
                          hintText: '000000000', 
                          hintStyle: TextStyle(color: context.textSecondary), 
                          border: InputBorder.none, 
                          contentPadding: EdgeInsets.zero
                        )
                      )
                    )
                  ]
                )
              ),
              const SizedBox(height: 32),
              MouseRegion(onEnter: (_) => setState(() => _isButtonHovered = true), onExit: (_) => setState(() => _isButtonHovered = false), child: AnimatedScale(scale: _isButtonHovered ? 1.02 : 1.0, duration: Duration(milliseconds: 200), child: Container(width: double.infinity, height: 64, decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), gradient: LinearGradient(colors: [Color(0xFF66BB6A), Color(0xFF43A047)]), boxShadow: [BoxShadow(color: Color(0xFF4CAF50).withOpacity(0.3), blurRadius: 20, offset: Offset(0, 10))]), child: ElevatedButton(onPressed: _isLoading ? null : _handleContinue, style: ElevatedButton.styleFrom(backgroundColor: Colors.transparent, shadowColor: Colors.transparent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))), child: _isLoading ? CircularProgressIndicator(color: context.cardColor) : Text('Продолжить', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w700, color: context.cardColor)))))),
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
  final List<TextEditingController> _controllers = List.generate(4, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(4, (_) => FocusNode());
  int _focusedIndex = 0;
  bool _isButtonHovered = false;

  void _handlePinComplete() {
    String pin = _controllers.map((c) => c.text).join();
    if (pin.length == 4) {
      if (widget.isLogin) {
        // Логика входа
        bool success = false;
        String phone = GlobalState.userPhone;
        
        // Проверяем как пользователя, так и мастера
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
          print('AI_SYNC_USER: phone=${GlobalState.userPhone}, pin=$pin, status=login');
          GlobalState.saveSession();
          Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (context) => const DashboardScreen()), (route) => false);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Неверный пин-код!'), backgroundColor: Colors.red));
          for (var c in _controllers) { c.clear(); }
          _focusNodes[0].requestFocus();
          setState(() => _focusedIndex = 0);
        }
      } else {
        // Логика регистрации (создание пин-кода)
        if (!_isConfirming) {
          setState(() { 
            _firstPin = pin; 
            _isConfirming = true; 
            for (var c in _controllers) { c.clear(); } 
            _focusedIndex = 0; 
            _focusNodes[0].requestFocus(); 
          });
        } else {
          if (pin == _firstPin) {
            // Сохраняем нового пользователя и сессию
            UserStorage.register(GlobalState.userPhone, pin);
            GlobalState.userPin = pin;
            print('AI_SYNC_USER: phone=${GlobalState.userPhone}, pin=$pin, status=register');
            GlobalState.saveSession();
            Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (context) => const DashboardScreen()), (route) => false);
          } else {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Пин-коды не совпадают!'), backgroundColor: Colors.red));
            setState(() { for (var c in _controllers) { c.clear(); } _focusedIndex = 0; _focusNodes[0].requestFocus(); });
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
        leading: IconButton(icon: Icon(Icons.arrow_back_ios_new, color: context.textColor, size: 20), onPressed: () => Navigator.of(context).pop()), 
        title: Text(widget.isLogin ? 'Вход по пин-коду' : 'Создание пин-кода', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w700, color: context.textColor))
      ), 
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24), 
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center, 
            children: [
              SizedBox(height: 60), 
              Text(widget.isLogin ? 'Введите ваш пин-код' : (_isConfirming ? 'Подтвердите пин-код' : 'Введите пин-код'), textAlign: TextAlign.center, style: GoogleFonts.inter(fontSize: 28, fontWeight: FontWeight.w800, color: context.textColor)).animate(key: ValueKey(_isConfirming)).fadeIn(duration: 200.ms), 
              SizedBox(height: 16), 
              Text(widget.isLogin ? 'Используйте пин-код для входа в систему' : 'Создайте свой пин-код для безопасности', textAlign: TextAlign.center, style: GoogleFonts.inter(fontSize: 16, color: context.textSecondary, fontWeight: FontWeight.w500)).animate().fadeIn(delay: 100.ms), 
              SizedBox(height: 60), 
              Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(4, (index) => Padding(padding: EdgeInsets.symmetric(horizontal: 10), child: _buildCodeField(index)))), 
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
                    decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), gradient: LinearGradient(colors: [Color(0xFF66BB6A), Color(0xFF43A047)]), boxShadow: [BoxShadow(color: Color(0xFF4CAF50).withOpacity(0.3), blurRadius: 20, offset: Offset(0, 10))]), 
                    child: ElevatedButton(onPressed: _handlePinComplete, style: ElevatedButton.styleFrom(backgroundColor: Colors.transparent, shadowColor: Colors.transparent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))), child: Text(widget.isLogin ? 'Войти' : (_isConfirming ? 'Подтвердить' : 'Продолжить'), style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w700, color: context.cardColor)))
                  )
                )
              )
            ]
          )
        )
      )
    );
  }

  Widget _buildCodeField(int index) {
    bool isFocused = _focusedIndex == index;
    return Container(
      width: 60, height: 60, 
      decoration: BoxDecoration(color: context.cardColor, borderRadius: BorderRadius.circular(16), border: Border.all(color: isFocused ? Color(0xFF4CAF50) : context.dividerColor, width: 2)), 
      child: Center(
        child: TextField(
          controller: _controllers[index], 
          focusNode: _focusNodes[index], 
          textAlign: TextAlign.center, 
          keyboardType: TextInputType.number, 
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          obscureText: true, 
          maxLength: 1, 
          style: GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.bold, color: context.textColor), 
          decoration: InputDecoration(border: InputBorder.none, counterText: ""), 
          onTap: () => setState(() => _focusedIndex = index), 
          onChanged: (value) { 
            if (value.isNotEmpty && index < 3) { 
              _focusNodes[index + 1].requestFocus(); 
              setState(() => _focusedIndex = index + 1); 
            } else if (value.isEmpty && index > 0) { 
              _focusNodes[index - 1].requestFocus(); 
              setState(() => _focusedIndex = index - 1); 
            } 
          }
        )
      )
    );
  }
}

// --- Dashboard Screen ---
final GlobalKey<_DashboardScreenState> dashboardKey = GlobalKey<_DashboardScreenState>();

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;

  void setIndex(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  final List<Widget> _pages = [
    const HomeScreen(),
    const ServicesScreen(),
    const ChatsScreen(),
    const ProfileScreen(),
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
          _buildNavItem(Icons.home_outlined, 'Главная', 0),
          _buildNavItem(Icons.grid_view_rounded, 'Услуги', 1),
          const SizedBox(width: 60),
          _buildNavItem(Icons.chat_bubble_outline_rounded, 'Чаты', 2),
          _buildNavItem(Icons.person_outline_rounded, 'Профиль', 3),
        ],
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, int index) {
    bool isSelected = _selectedIndex == index;
    return InkWell(
      onTap: () => setState(() => _selectedIndex = index),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: isSelected ? const Color(0xFF28a745) : context.textSecondary,
              size: 26,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 12,
                color: isSelected ? const Color(0xFF28a745) : context.textSecondary,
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
        onPressed: () => _showActionSheet(context),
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
          padding: const EdgeInsets.only(top: 12, left: 24, right: 24, bottom: 40),
          decoration: BoxDecoration(color: context.cardColor, borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 40, height: 4, decoration: BoxDecoration(color: context.dividerColor, borderRadius: BorderRadius.circular(2))),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Что вы хотите сделать?', style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.w800, color: context.textColor)),
                  IconButton(onPressed: () => Navigator.pop(context), icon: Container(width: 32, height: 32, decoration: BoxDecoration(color: context.surfaceColor, shape: BoxShape.circle), child: Icon(Icons.close_rounded, size: 18, color: context.textSecondary))),
                ],
              ),
              const SizedBox(height: 32),
              _buildActionItem(context, Icons.build_rounded, 'Вызвать мастера', 'Найти специалиста рядом', const Color(0xFFE8F5E9), const Color(0xFF4CAF50), () {
                Navigator.pop(context);
                Navigator.of(context).push(MaterialPageRoute(builder: (context) => const MastersNearbyScreen()));
              }),
              const SizedBox(height: 20),
              _buildActionItem(context, Icons.person_add_rounded, 'Стать мастером', 'Подайте заявку и принимайте заказы', const Color(0xFFFFF4E5), const Color(0xFFFF9800), () {
                Navigator.pop(context);
                Navigator.of(context).push(MaterialPageRoute(builder: (context) => const BecomeMasterScreen()));
              }),
              const SizedBox(height: 20),
              _buildActionItem(context, Icons.shopping_bag_rounded, 'Магазин инструментов', 'Всё для ремонта в одном месте', const Color(0xFFE5F1FF), const Color(0xFF2196F3), () {
                Navigator.pop(context);
                Navigator.of(context).push(MaterialPageRoute(builder: (context) => const ShopScreen()));
              }),
              const SizedBox(height: 20),
              _buildActionItem(context, Icons.add_comment_rounded, 'Новый чат', 'Написать мастеру или поддержке', const Color(0xFFFFF0F5), const Color(0xFFE91E63), null),
            ],
          ),
        ).animate().slideY(begin: 1.0, end: 0, duration: 300.ms, curve: Curves.easeOutCubic);
      },
    );
  }

  Widget _buildActionItem(BuildContext context, IconData icon, String title, String subtitle, Color bgColor, Color iconColor, VoidCallback? onTap) {
    return InkWell(
      onTap: onTap ?? () => Navigator.pop(context),
      child: Row(
        children: [
          Container(width: 56, height: 56, decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(20)), child: Icon(icon, color: iconColor, size: 28)),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700, color: context.textColor)),
                const SizedBox(height: 4),
                Text(subtitle, style: GoogleFonts.inter(fontSize: 13, color: context.textSecondary)),
              ],
            ),
          ),
          Icon(Icons.arrow_forward_ios_rounded, size: 14, color: context.textSecondary),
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

  const _MasterData({
    required this.id,
    required this.name,
    required this.specialty,
    required this.rating,
    required this.description,
    required this.distance,
    required this.priceFrom,
  });

  String get initials {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}';
    return parts[0][0];
  }

  Color get avatarColor {
    const colors = [
      Color(0xFF4CAF50), Color(0xFF2196F3), Color(0xFF9C27B0),
      Color(0xFFFF9800), Color(0xFFE91E63), Color(0xFF009688),
      Color(0xFF3F51B5), Color(0xFFFF5722),
    ];
    return colors[name.hashCode.abs() % colors.length];
  }
}

const List<_MasterData> _allMasters = [
  _MasterData(id: 'm1', name: 'Фирдавс Каримов', specialty: 'Электрика', rating: 4.9, description: 'Электрик с большим опытом. Быстрый выезд по Душанбе, аккуратный монтаж и диагностика.', distance: '1.4', priceFrom: 60),
  _MasterData(id: 'm2', name: 'Рустам Саидов', specialty: 'Сантехника', rating: 4.8, description: 'Сантехник по квартирам и домам. Установка бойлеров, устранение протечек, замена труб.', distance: '0.8', priceFrom: 80),
  _MasterData(id: 'm3', name: 'Далер Назаров', specialty: 'Отделка', rating: 4.7, description: 'Мастер по отделке: шпаклевка, штукатурка, укладка плитки, откосы и финишные работы.', distance: '1.9', priceFrom: 70),
  _MasterData(id: 'm4', name: 'Сомон Юсупов', specialty: 'Мебель и двери', rating: 4.8, description: 'Сборка мебели, установка дверей и замков. Работаю быстро и аккуратно.', distance: '2.2', priceFrom: 50),
  _MasterData(id: 'm5', name: 'Бахром Ашуров', specialty: 'Видеонаблюдение', rating: 4.9, description: 'Специалист по видеонаблюдению и домофонам. Настройка удалённого доступа и монтаж CCTV.', distance: '3.1', priceFrom: 100),
  _MasterData(id: 'm6', name: 'Фаррух Исмоилов', specialty: 'Кондиционеры', rating: 4.8, description: 'Установка и обслуживание кондиционеров. Чистка, заправка, ремонт, демонтаж.', distance: '1.6', priceFrom: 120),
  _MasterData(id: 'm7', name: 'Абдулло Мирзоев', specialty: 'Уборка', rating: 4.6, description: 'Клининговый мастер: генеральная уборка, окна, уборка после ремонта и химчистка мебели.', distance: '0.9', priceFrom: 15),
  _MasterData(id: 'm8', name: 'Шамсиддин Олимов', specialty: 'Отделка', rating: 4.7, description: 'Маляр и мастер по покраске стен, потолков и фасадов. Делаю ровно и чисто.', distance: '2.0', priceFrom: 40),
  _MasterData(id: 'm9', name: 'Джамшед Рахматуллоев', specialty: 'Полы и ламинат', rating: 4.7, description: 'Специалист по полам и ламинату. Стяжка, наливной пол, линолеум, паркет.', distance: '1.3', priceFrom: 45),
  _MasterData(id: 'm10', name: 'Сироджиддин Хакимов', specialty: 'Электрика', rating: 4.9, description: 'Срочный мастер 24/7: аварийная сантехника, электрика, мелкий ремонт и выезд ночью.', distance: '0.6', priceFrom: 100),
  _MasterData(id: 'm11', name: 'Камол Набиев', specialty: 'Кондиционеры', rating: 4.6, description: 'Мастер по бытовой технике. Подключение стиральных машин, плит, вытяжек и холодильников.', distance: '1.7', priceFrom: 70),
  _MasterData(id: 'm12', name: 'Зафар Бобоев', specialty: 'Мебель и двери', rating: 4.5, description: 'Универсальный мастер по дому: карнизы, зеркала, ТВ, мелкий монтаж и доработки.', distance: '2.5', priceFrom: 40),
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
    _selectedFilter = widget.initialFilter ?? 'Все';
  }

  static const List<String> _filters = [
    'Все', 'Электрика', 'Сантехника', 'Отделка',
    'Мебель и двери', 'Видеонаблюдение', 'Кондиционеры', 'Уборка', 'Полы и ламинат',
  ];

  List<_MasterData> get _filtered {
    if (_selectedFilter == 'Все') return _allMasters;
    return _allMasters.where((m) => m.specialty == _selectedFilter).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Мастера рядом', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.black87)),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune_rounded, color: Colors.black87, size: 24),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          // Category filter chips
          Container(
            color: Colors.white,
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
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: isSelected ? const Color(0xFF4CAF50) : Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isSelected ? const Color(0xFF4CAF50) : Colors.grey[300]!,
                          ),
                        ),
                        child: Text(
                          f,
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: isSelected ? Colors.white : Colors.black54,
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
                        Icon(Icons.person_search_rounded, size: 72, color: Colors.grey[300]),
                        const SizedBox(height: 16),
                        Text('Мастеров не найдено', style: GoogleFonts.inter(fontSize: 16, color: Colors.grey)),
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
        onTap: () => Navigator.of(context).push(MaterialPageRoute(
          builder: (context) => MasterDetailScreen(master: master),
        )),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: _hovered ? const Color(0xFFF1FBF3) : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: _hovered ? const Color(0xFF4CAF50) : Colors.transparent, width: 1.5),
            boxShadow: [BoxShadow(
              color: _hovered ? const Color(0xFF4CAF50).withOpacity(0.12) : Colors.black.withOpacity(0.04),
              blurRadius: _hovered ? 20 : 10,
              offset: const Offset(0, 4),
            )],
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
              border: Border.all(color: master.avatarColor.withOpacity(0.3)),
            ),
            child: Center(
              child: Text(
                master.initials,
                style: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.w800, color: master.avatarColor),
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
                      child: Text(master.name, style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.black87), maxLines: 1, overflow: TextOverflow.ellipsis),
                    ),
                    Row(
                      children: [
                        const Icon(Icons.star_rounded, color: Colors.orange, size: 16),
                        const SizedBox(width: 3),
                        Text(master.rating.toString(), style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.orange)),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(master.specialty, style: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF4CAF50), fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                Text(master.description, style: GoogleFonts.inter(fontSize: 12, color: Colors.grey[600], height: 1.4), maxLines: 2, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Icon(Icons.location_on_outlined, size: 14, color: Colors.grey[400]),
                    const SizedBox(width: 3),
                    Text('${master.distance} км', style: GoogleFonts.inter(fontSize: 12, color: Colors.grey[500])),
                    const SizedBox(width: 12),
                    Text('от ${master.priceFrom} ₽', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.black87)),
                    const Spacer(),
                    ElevatedButton(
                      onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                        builder: (context) => MasterDetailScreen(master: master),
                      )),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF4CAF50),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text('Подробнее', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w700)),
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
class MasterDetailScreen extends StatelessWidget {
  final _MasterData master;
  const MasterDetailScreen({super.key, required this.master});

  static Map<String, List<List<String>>> get _servicesBySpecialty => {
    'Электрика': [['Замена розетки','60 с'],['Установка люстры','80 с'],['Прокладка проводки','от 30 с/м'],['Установка щитка','120 с'],['Диагностика','50 с']],
    'Сантехника': [['Замена смесителя','80 с'],['Установка унитаза','100 с'],['Ремонт бойлера','120 с'],['Замена труб','от 40 с/м'],['Устранение засора','60 с']],
    'Отделка': [['Штукатурка стен','от 70 с/м²'],['Укладка плитки','от 80 с/м²'],['Шпаклёвка','от 50 с/м²'],['Покраска стен','от 40 с/м²'],['Откосы','120 с/шт']],
    'Мебель и двери': [['Сборка шкафа','100 с'],['Установка двери','150 с'],['Установка замка','50 с'],['Сборка кровати','80 с'],['Сборка кухни','200 с']],
    'Видеонаблюдение': [['Установка камеры','150 с'],['Настройка DVR','100 с'],['Прокладка кабеля','от 20 с/м'],['Монтаж домофона','200 с'],['Удалённый доступ','80 с']],
    'Кондиционеры': [['Установка кондиционера','250 с'],['Чистка фильтров','80 с'],['Заправка фреоном','120 с'],['Демонтаж','100 с'],['Ремонт','от 150 с']],
    'Уборка': [['Генеральная уборка','150 с'],['Уборка после ремонта','200 с'],['Мытьё окон','50 с'],['Химчистка мебели','120 с'],['Ежедневная уборка','80 с']],
    'Полы и ламинат': [['Укладка ламината','от 45 с/м²'],['Стяжка пола','от 60 с/м²'],['Наливной пол','от 80 с/м²'],['Линолеум','от 35 с/м²'],['Паркет','от 100 с/м²']],
  };

  List<List<String>> get _services => _servicesBySpecialty[master.specialty] ?? [['Консультация','Бесплатно'],['Выезд на объект','500 ₽'],['Составление сметы','1 000 ₽']];

  @override
  Widget build(BuildContext context) {
    final color = master.avatarColor;
    final services = _services;
    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 260,
            pinned: true,
            backgroundColor: Colors.white,
            leading: IconButton(
              icon: Container(width: 36, height: 36, decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8)]), child: const Icon(Icons.arrow_back_ios_new, size: 16, color: Colors.black87)),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Container(width: 36, height: 36, decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8)]), child: const Icon(Icons.favorite_border_rounded, size: 18, color: Colors.black87)),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                color: color.withOpacity(0.08),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 60),
                      Container(
                        width: 120, height: 120,
                        decoration: BoxDecoration(color: color.withOpacity(0.18), shape: BoxShape.circle, border: Border.all(color: color.withOpacity(0.4), width: 3)),
                        child: Center(child: Text(master.initials, style: GoogleFonts.inter(fontSize: 46, fontWeight: FontWeight.w900, color: color))),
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
                      Expanded(child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(master.name, style: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.w800, color: Colors.black87)),
                          const SizedBox(height: 2),
                          Text(master.specialty, style: GoogleFonts.inter(fontSize: 14, color: const Color(0xFF4CAF50), fontWeight: FontWeight.w600)),
                        ],
                      )),
                      Row(children: [
                        const Icon(Icons.star_rounded, color: Colors.orange, size: 18),
                        const SizedBox(width: 4),
                        Text(master.rating.toString(), style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w800, color: Colors.orange)),
                        const SizedBox(width: 4),
                        Text('(128)', style: GoogleFonts.inter(fontSize: 13, color: Colors.grey)),
                      ]),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(child: _detailInfoChip(Icons.verified_outlined, 'Проверен', const Color(0xFF4CAF50))),
                      const SizedBox(width: 12),
                      Expanded(child: _detailInfoChip(Icons.access_time_rounded, '10 лет', const Color(0xFF4CAF50))),
                      const SizedBox(width: 12),
                      Expanded(child: _detailInfoChip(Icons.location_on_outlined, '${master.distance} км', const Color(0xFF4CAF50))),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text('О мастере', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.black87)),
                  const SizedBox(height: 8),
                  Text(master.description.replaceAll('…', '').trim() + '. Работаю аккуратно и в срок.', style: GoogleFonts.inter(fontSize: 14, color: const Color(0xFF4CAF50), height: 1.5)),
                  const SizedBox(height: 24),
                  Text('Услуги', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.black87)),
                  const SizedBox(height: 12),
                  Container(
                    decoration: BoxDecoration(color: const Color(0xFFF8F8F8), borderRadius: BorderRadius.circular(16)),
                    child: Column(
                      children: services.asMap().entries.map((e) {
                        final idx = e.key; final s = e.value;
                        return Column(children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                              Text(s[0], style: GoogleFonts.inter(fontSize: 14, color: Colors.black87)),
                              Text(s[1], style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700, color: const Color(0xFF4CAF50))),
                            ]),
                          ),
                          if (idx < services.length - 1) const Divider(height: 1, indent: 16, endIndent: 16),
                        ]);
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
        decoration: BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 12, offset: const Offset(0, -4))]),
        child: SizedBox(
          height: 52,
          child: ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => BookingScreen(master: master)),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4CAF50), foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), elevation: 0),
            child: Text('Записаться', style: GoogleFonts.inter(fontSize: 17, fontWeight: FontWeight.w700)),
          ),
        ),
      ),
    );
  }

  Widget _detailInfoChip(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(color: color.withOpacity(0.07), borderRadius: BorderRadius.circular(14), border: Border.all(color: color.withOpacity(0.15))),
      child: Column(children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(height: 6),
        Text(label, style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: color)),
      ]),
    );
  }
}

// --- Home Screen ---
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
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

  Widget _buildStatCard(String label, String value, IconData icon, Color color, {VoidCallback? onTap}) {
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
      child: SingleChildScrollView(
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
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start, 
          children: [
            Row(children: [
              Icon(Icons.location_on, size: 14, color: Colors.grey[400]), 
              SizedBox(width: 4), 
              Text('Душанбе', style: GoogleFonts.inter(fontSize: 12, color: Colors.grey[500], fontWeight: FontWeight.w500))
            ]), 
            SizedBox(height: 4), 
            SizedBox(height: 4), 
            Text('Привет, ${GlobalState.displayName}! 👋', style: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.w800, color: context.textColor))
          ]
        ),
        Container(
          width: 44, 
          height: 44, 
          decoration: BoxDecoration(color: const Color(0xFFF1F3F4), shape: BoxShape.circle), 
          child: Stack(
            alignment: Alignment.center, 
            children: [
              Icon(Icons.notifications_none_rounded, color: Colors.black87, size: 24), 
              Positioned(
                top: 10, right: 10, 
                child: Container(width: 8, height: 8, decoration: BoxDecoration(color: const Color(0xFF4CAF50), shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 1.5)))
              )
            ]
          )
        )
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
            height: 64,
            decoration: BoxDecoration(
              color: context.cardColor,
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                )
              ],
              border: Border.all(color: context.dividerColor.withOpacity(0.5)),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                const Icon(Icons.search_rounded, color: Color(0xFF4CAF50), size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    onSubmitted: (value) {
                      dashboardKey.currentState?.setIndex(1);
                    },
                    decoration: InputDecoration(
                      hintText: 'Найти мастера или услугу',
                      hintStyle: GoogleFonts.inter(color: context.textSecondary.withOpacity(0.5), fontSize: 16),
                      border: InputBorder.none,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: const Color(0xFF4CAF50).withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                  child: const Icon(Icons.tune_rounded, color: Color(0xFF4CAF50), size: 20),
                ),
              ],
            ),
          ),
        );
      }
    ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.1, end: 0);
  }

  Widget _buildQuickInfo() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal, 
      child: Row(children: [
        _buildInfoChip(Icons.verified_user_outlined, 'Гарантия', 'на работы'), 
        const SizedBox(width: 12), 
        _buildInfoChip(Icons.people_outline_rounded, 'Проверено', '184 мастера'), 
        const SizedBox(width: 12), 
        _buildInfoChip(Icons.access_time_rounded, 'За 30 мин', 'приедет')
      ])
    ).animate().fadeIn(delay: 200.ms);
  }

  Widget _buildInfoChip(IconData icon, String title, String subtitle) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12), 
      decoration: BoxDecoration(color: const Color(0xFFF1F3F4), borderRadius: BorderRadius.circular(16)), 
      child: Row(children: [
        Icon(icon, size: 18, color: const Color(0xFF4CAF50)), 
        SizedBox(width: 10), 
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.black87)), 
          Text(subtitle, style: GoogleFonts.inter(fontSize: 9, color: Colors.grey[600]))
        ])
      ])
    );
  }

  Widget _buildCategories() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text('Категории', style: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.w900, color: context.textColor, letterSpacing: -0.5)), 
        GestureDetector(
          onTap: () {
            dashboardKey.currentState?.setIndex(1);
          },
          behavior: HitTestBehavior.opaque,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              children: [
                Text('Все', style: GoogleFonts.inter(fontSize: 15, color: const Color(0xFF4CAF50), fontWeight: FontWeight.w700)),
                const SizedBox(width: 4),
                const Icon(Icons.arrow_forward_ios_rounded, size: 12, color: Color(0xFF4CAF50)),
              ],
            ),
          ),
        )
      ]), 
      const SizedBox(height: 20), 
      SingleChildScrollView(
        scrollDirection: Axis.horizontal, 
        child: Row(
          children: AppData.categories.map((category) {
            return Padding(
              padding: const EdgeInsets.only(right: 16),
              child: _buildCategoryItem(
                category.icon, 
                category.name, 
                category.bgColor, 
                category.iconColor,
                () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => CategoryDetailScreen(category: category)),
                  );
                },
              ),
            );
          }).toList(),
        ),
      )
    ]).animate().fadeIn(delay: 300.ms);
  }

  Widget _buildCategoryItem(IconData icon, String label, Color bgColor, Color iconColor, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Column(
        children: [
          Container(
            width: 64, height: 64, 
            decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(20)), 
            child: Icon(icon, color: iconColor, size: 28)
          ), 
          const SizedBox(height: 10), 
          Text(label, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: context.textColor))
        ]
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
              color: const Color(0xFF28a745).withOpacity(0.15),
              blurRadius: 30,
              offset: const Offset(0, 15),
            )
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
                errorBuilder: (context, error, stackTrace) => Container(color: const Color(0xFF28a745)),
              ),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      const Color(0xFF28a745).withOpacity(0.95),
                      const Color(0xFF28a745).withOpacity(0.6),
                      Colors.transparent,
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
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.white.withOpacity(0.3)),
                      ),
                      child: Text(
                        'СКИДКА 20%',
                        style: GoogleFonts.inter(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w900),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Первый заказ —\nсо скидкой!',
                      style: GoogleFonts.inter(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900, height: 1.1),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Text(
                          'Промокод:',
                          style: GoogleFonts.inter(color: Colors.white.withOpacity(0.9), fontSize: 13, fontWeight: FontWeight.w500),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)),
                          child: Text(
                            'MASTER20',
                            style: GoogleFonts.inter(color: const Color(0xFF28a745), fontSize: 13, fontWeight: FontWeight.w800),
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
    ).animate().fadeIn(duration: 800.ms).slideY(begin: 0.2, end: 0, curve: Curves.easeOutBack);
  }

  Widget _buildHowItWorks() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Как это работает', style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.w800, color: context.textColor)), SizedBox(height: 20), Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [_buildStepCard('1', 'Выберите', 'услугу'), _buildStepCard('2', 'Закажите', 'онлайн'), _buildStepCard('3', 'Оплатите', 'после работ')])]).animate().fadeIn(delay: 500.ms);
  }

  Widget _buildStepCard(String number, String title, String subtitle) {
    return Container(
      width: (MediaQuery.of(context).size.width - 72) / 3, 
      padding: EdgeInsets.symmetric(vertical: 24), 
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: Offset(0, 4))]), 
      child: Column(children: [
        Container(width: 40, height: 40, decoration: BoxDecoration(color: const Color(0xFF28a745), shape: BoxShape.circle), child: Center(child: Text(number, style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 18)))), 
        SizedBox(height: 14), 
        Text(title, style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w800, color: Colors.black87)), 
        Text(subtitle, style: GoogleFonts.inter(fontSize: 12, color: Colors.grey[500], fontWeight: FontWeight.w500))
      ])
    );
  }

  Widget _buildPopularMasters() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start, 
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween, 
          children: [
            Text('Популярные мастера', style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.w800, color: context.textColor)), 
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const MastersNearbyScreen()),
                );
              },
              child: Text('Все >', style: GoogleFonts.inter(fontSize: 14, color: Color(0xFF4CAF50), fontWeight: FontWeight.w600)),
            )
          ]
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
            ]
          )
        )
      ]
    ).animate().fadeIn(delay: 600.ms);
  }

  Widget _buildMasterCard(_MasterData master) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => MasterDetailScreen(master: master)),
        );
      },
      child: Container(
        width: 200, 
        decoration: BoxDecoration(color: context.cardColor, borderRadius: BorderRadius.circular(24), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: Offset(0, 4))]), 
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start, 
          children: [
            Stack(
              children: [
                Container(
                  height: 140,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: master.avatarColor.withOpacity(0.1),
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                  ),
                  child: Center(
                    child: Text(
                      master.initials,
                      style: GoogleFonts.inter(
                        fontSize: 48,
                        fontWeight: FontWeight.w900,
                        color: master.avatarColor,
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
                          final current = Set<String>.from(GlobalState.favoritesNotifier.value);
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
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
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
                      Expanded(child: Text(master.name, style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis)), 
                      const SizedBox(width: 4), 
                      Row(children: [Icon(Icons.star_rounded, size: 16, color: Colors.orange), Text(master.rating.toString(), style: TextStyle(fontWeight: FontWeight.bold))])
                    ]
                  ), 
                  Text(master.specialty, style: GoogleFonts.inter(fontSize: 13, color: context.textSecondary)), 
                  SizedBox(height: 12), 
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween, 
                    children: [
                      Text('от ${master.priceFrom} ₽', style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w800, color: Color(0xFF4CAF50))), 
                      Text('Вызвать', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF4CAF50)))
                    ]
                  )
                ]
              )
            )
          ]
        )
      ),
    );
  }

  Widget _buildReviews() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start, 
      children: [
        Text('Отзывы клиентов', style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.w800, color: context.textColor)), 
        const SizedBox(height: 20), 
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildReviewCard('Анна К.', 'Электрик приехал за 25 минут, всё сделал быстро и аккуратно. Рекомендую!', 5),
              const SizedBox(width: 16),
              _buildReviewCard('Джамшед Р.', 'Отличный мастер по сантехнике. Устранил протечку и заменил кран за час.', 5),
              const SizedBox(width: 16),
              _buildReviewCard('Мадина С.', 'Очень довольна уборкой. Всё блестит, мастер пришел вовремя и был вежлив.', 4),
              const SizedBox(width: 16),
              _buildReviewCard('Алишер Х.', 'Заказывал сборку мебели. Собрали огромный шкаф за пару часов. Качество супер!', 5),
            ],
          ),
        )
      ]
    ).animate().fadeIn(delay: 700.ms);
  }

  Widget _buildReviewCard(String name, String text, int rating) {
    return Container(
      width: 280,
      padding: const EdgeInsets.all(20), 
      decoration: BoxDecoration(
        color: context.cardColor, 
        borderRadius: BorderRadius.circular(24), 
        border: Border.all(color: context.dividerColor.withOpacity(0.5))
      ), 
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start, 
        children: [
          Row(
            children: [
              Container(
                width: 32, height: 32, 
                decoration: BoxDecoration(color: const Color(0xFF4CAF50).withOpacity(0.1), borderRadius: BorderRadius.circular(8)), 
                child: Center(child: Text(name[0], style: const TextStyle(color: Color(0xFF4CAF50), fontWeight: FontWeight.bold)))
              ), 
              const SizedBox(width: 12), 
              Column(
                crossAxisAlignment: CrossAxisAlignment.start, 
                children: [
                  Text(name, style: GoogleFonts.inter(fontWeight: FontWeight.bold)), 
                  Row(children: List.generate(rating, (_) => const Icon(Icons.star_rounded, size: 14, color: Colors.orange)))
                ]
              )
            ]
          ), 
          const SizedBox(height: 16), 
          Text(text, style: GoogleFonts.inter(fontSize: 14, color: context.textColor.withOpacity(0.8), height: 1.4))
        ]
      )
    );
  }

  Widget _buildToolStore() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('Магазин инструментов', style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.w800, color: context.textColor)), Text('Все >', style: GoogleFonts.inter(fontSize: 14, color: Color(0xFF4CAF50), fontWeight: FontWeight.w600))]),
      const SizedBox(height: 20),
      GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 2,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: 0.85,
        children: [
          _buildToolCard(Product(id: '1', name: 'Шуруповёрт BERALI', price: 5990, imageUrl: 'https://ir.ozone.ru/s3/multimedia-1-d/wc1000/10025324581.jpg')),
          _buildToolCard(Product(id: '2', name: 'Молоток столярный', price: 590, imageUrl: 'https://ir.ozone.ru/s3/multimedia-1-v/wc1000/7579604191.jpg')),
          _buildToolCard(Product(id: '3', name: 'Ящик для инструментов', price: 2580, imageUrl: 'https://ir.ozone.ru/s3/multimedia-1-d/wc1000/9381265213.jpg')),
          _buildToolCard(Product(id: '4', name: 'Ключ разводной', price: 790, imageUrl: 'https://ir.ozone.ru/s3/multimedia-1-k/wc1000/8014044728.jpg')),
        ],
      ),
    ]).animate().fadeIn(delay: 800.ms);
  }

  Widget _buildToolCard(Product product) {
    return Container(
      decoration: BoxDecoration(color: context.cardColor, borderRadius: BorderRadius.circular(24), border: Border.all(color: context.dividerColor)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Padding(padding: const EdgeInsets.all(12), child: Center(child: ClipRRect(borderRadius: BorderRadius.circular(16), child: Image.network(product.imageUrl, fit: BoxFit.contain))))),
          Padding(
            padding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product.name, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: context.textColor), maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('${product.price} ₽', style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w800, color: context.textColor)),
                    InkWell(
                      onTap: () => cartManager.addItem(product),
                      child: Container(width: 32, height: 32, decoration: BoxDecoration(color: Color(0xFF4CAF50), shape: BoxShape.circle), child: Icon(Icons.add, size: 20, color: context.cardColor)),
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
      decoration: BoxDecoration(color: const Color(0xFFE8F5E9), borderRadius: BorderRadius.circular(24)),
      child: Row(
        children: [
          Container(width: 48, height: 48, decoration: BoxDecoration(color: context.cardColor, borderRadius: BorderRadius.circular(16)), child: Icon(Icons.phone_in_talk_outlined, color: Color(0xFF4CAF50))),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Нужна помощь?', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: context.textColor)),
                Text('Поддержка работает 24/7', style: GoogleFonts.inter(fontSize: 13, color: context.textSecondary)),
              ],
            ),
          ),
          ElevatedButton(onPressed: () {}, style: ElevatedButton.styleFrom(backgroundColor: context.cardColor, foregroundColor: Color(0xFF4CAF50), elevation: 0, padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))), child: Text('Позвонить', style: TextStyle(fontWeight: FontWeight.bold))),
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
          Center(child: Text('Услуги', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w700, color: context.textColor))),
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
                      Text('Категории услуг', style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.w800, color: context.textColor)),
                      const SizedBox(height: 20),
                      _buildCategoryGrid(),
                      const SizedBox(height: 32),
                      Text('Почему нам доверяют', style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.w800, color: context.textColor)),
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
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15, offset: const Offset(0, 5))],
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
                hintText: 'Поиск услуги или категории',
                hintStyle: GoogleFonts.inter(color: context.textSecondary.withOpacity(0.6), fontSize: 16),
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          if (_searchQuery.isNotEmpty)
            IconButton(
              icon: Icon(Icons.close_rounded, color: context.textSecondary, size: 20),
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
      if (category.name.toLowerCase().contains(query)) {
        results.add(category);
      }
      // Check services in category
      for (var service in category.services) {
        if (service.name.toLowerCase().contains(query)) {
          results.add({'service': service, 'category': category});
        }
      }
    }

    if (results.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off_rounded, size: 80, color: context.textSecondary.withOpacity(0.2)),
            const SizedBox(height: 24),
            Text('Ничего не найдено', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, color: context.textSecondary)),
            const SizedBox(height: 8),
            Text('Попробуйте другой запрос', style: GoogleFonts.inter(fontSize: 14, color: context.textSecondary.withOpacity(0.6))),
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
          return _buildServiceSearchResult(result['service'], result['category']);
        }
      },
    );
  }

  Widget _buildCategorySearchResult(ServiceCategory category) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (context) => CategoryDetailScreen(category: category))),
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
                decoration: BoxDecoration(color: category.bgColor, borderRadius: BorderRadius.circular(14)),
                child: Icon(category.icon, color: category.iconColor, size: 22),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(category.name, style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: context.textColor)),
                    Text('Категория · ${category.services.length} услуг', style: GoogleFonts.inter(fontSize: 13, color: context.textSecondary)),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios_rounded, size: 14, color: context.textSecondary.withOpacity(0.3)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildServiceSearchResult(PriceServiceItem service, ServiceCategory category) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (context) => CategoryDetailScreen(category: category))),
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
                decoration: BoxDecoration(color: category.bgColor.withOpacity(0.5), borderRadius: BorderRadius.circular(14)),
                child: Icon(category.icon, color: category.iconColor.withOpacity(0.7), size: 20),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(service.name, style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: context.textColor)),
                    Text('Услуга в "${category.name}"', style: GoogleFonts.inter(fontSize: 13, color: context.textSecondary)),
                  ],
                ),
              ),
              Text('от ${service.priceMin} ₽', style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700, color: const Color(0xFF28a745))),
              const SizedBox(width: 12),
              Icon(Icons.arrow_forward_ios_rounded, size: 14, color: context.textSecondary.withOpacity(0.3)),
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
          Text('Любая работа по дому', style: GoogleFonts.inter(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          Text(
            'Выберите категорию — мы подберём проверенного мастера с гарантией качества.',
            style: GoogleFonts.inter(color: Colors.white.withOpacity(0.9), fontSize: 15, height: 1.4),
          ),
          const SizedBox(height: 24),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildBannerTag('⚡ Быстро'),
                const SizedBox(width: 10),
                _buildBannerTag('✓ Надёжно'),
                const SizedBox(width: 10),
                _buildBannerTag('💰 Честные цены'),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 200.ms).scale(begin: const Offset(0.95, 0.95), end: const Offset(1, 1));
  }

  Widget _buildBannerTag(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(14)),
      child: Text(label, style: GoogleFonts.inter(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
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
            pageBuilder: (context, animation, secondaryAnimation) => CategoryDetailScreen(category: category),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return SlideTransition(
                position: animation.drive(Tween(begin: const Offset(1, 0), end: Offset.zero).chain(CurveTween(curve: Curves.easeOutCubic))),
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
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(color: category.bgColor, borderRadius: BorderRadius.circular(18)),
              child: Icon(category.icon, color: category.iconColor, size: 28),
            ),
            const Spacer(),
            Text(category.name, style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, color: context.textColor), maxLines: 1, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('${category.services.length} услуг', style: GoogleFonts.inter(fontSize: 13, color: context.textSecondary)),
                Icon(Icons.arrow_forward_ios_rounded, size: 14, color: context.textSecondary.withOpacity(0.5)),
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
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        children: [
          _buildTrustItem('Гарантия на все работы', 'Бесплатное переделывание при браке'),
          _buildTrustDivider(),
          _buildTrustItem('Проверенные мастера', 'Документы и опыт подтверждены'),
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
                Text(title, style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: context.textColor)),
                const SizedBox(height: 4),
                Text(subtitle, style: GoogleFonts.inter(fontSize: 14, color: context.textSecondary)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTrustDivider() => Divider(height: 1, color: context.dividerColor, indent: 64, endIndent: 24);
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
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        Navigator.of(context).push(MaterialPageRoute(
          builder: (context) => MastersNearbyScreen(initialFilter: widget.categoryName),
        ));
      },
      child: MouseRegion(
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            color: _isHovered ? context.dividerColor.withOpacity(0.08) : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  transform: Matrix4.identity()..scale(_isHovered ? 1.2 : 1.0),
                  child: const Icon(Icons.check_rounded, color: Color(0xFF28a745), size: 20),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.service.name, style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: context.textColor)),
                      const SizedBox(height: 4),
                      Text('Выезд бесплатно', style: GoogleFonts.inter(fontSize: 13, color: context.textSecondary)),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('от ${widget.service.priceMin} ₽', style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w800, color: const Color(0xFF28a745))),
                    if (widget.service.unit != 'шт') Text('за ${widget.service.unit}', style: GoogleFonts.inter(fontSize: 11, color: context.textSecondary)),
                  ],
                ),
                const SizedBox(width: 12),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  transform: Matrix4.translationValues(_isHovered ? 5 : 0, 0, 0),
                  child: Icon(Icons.arrow_forward_ios_rounded, size: 14, color: _isHovered ? const Color(0xFF28a745) : context.textSecondary.withOpacity(0.3)),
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

  const CategoryDetailScreen({
    super.key,
    required this.category,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bgColor,
      appBar: AppBar(
        backgroundColor: context.cardColor,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: context.textColor, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(category.name, style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w700, color: context.textColor)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeaderCard(context),
            const SizedBox(height: 32),
            Text('Выберите услугу', style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.w800, color: context.textColor)),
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
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(color: category.bgColor, borderRadius: BorderRadius.circular(20)),
            child: Icon(category.icon, color: category.iconColor, size: 32),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(category.name, style: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.w800, color: context.textColor), maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 4),
                Text('${category.services.length} популярных услуг', style: GoogleFonts.inter(fontSize: 14, color: context.textSecondary)),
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
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        children: category.services.asMap().entries.map((entry) {
          int idx = entry.key;
          var service = entry.value;
          return Column(
            children: [
              _ServiceItemWidget(service: service, categoryName: category.name),
              if (idx < category.services.length - 1) Divider(height: 1, color: context.dividerColor.withOpacity(0.5), indent: 64, endIndent: 20),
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
          Text('Не нашли нужную услугу?', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w800, color: context.textColor)),
          const SizedBox(height: 8),
          Text(
            'Опишите задачу — мастер сам предложит цену.',
            style: GoogleFonts.inter(fontSize: 14, color: context.textSecondary, height: 1.4),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF28a745),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              elevation: 0,
            ),
            child: Text('Описать задачу', style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 400.ms);
  }
}

// --- Chats Screen ---
class ChatsScreen extends StatelessWidget {
  const ChatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          const SizedBox(height: 16),
          Center(child: Text('Чаты', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w700, color: context.textColor))),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              height: 56,
              decoration: BoxDecoration(color: const Color(0xFFF1F3F4), borderRadius: BorderRadius.circular(16)),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Icon(Icons.search_rounded, color: context.textSecondary),
                  const SizedBox(width: 12),
                  Text('Поиск', style: GoogleFonts.inter(color: context.textSecondary, fontSize: 16)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: context.dividerColor.withOpacity(0.05),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.chat_bubble_outline_rounded, size: 64, color: context.hintColor.withOpacity(0.5)),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'У вас пока нет чатов',
                    style: GoogleFonts.inter(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: context.textColor,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 40),
                    child: Text(
                      'Выберите мастера и начните общение, чтобы обсудить детали заказа.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: context.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChatItem(BuildContext context, String name, String message, String time, String badge, bool isOnline, String imageUrl, List<ChatMessage> messages) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: InkWell(
        onTap: () => Navigator.of(context).push(MaterialPageRoute(
          builder: (context) => ChatDetailScreen(
            name: name,
            imageUrl: imageUrl,
            isOnline: isOnline,
            initialMessages: messages,
          ),
        )),
        child: Row(
          children: [
            Stack(
              children: [
                ClipRRect(borderRadius: BorderRadius.circular(24), child: Image.network(imageUrl, width: 56, height: 56, fit: BoxFit.cover)),
                if (isOnline)
                  Positioned(bottom: 0, right: 0, child: Container(width: 14, height: 14, decoration: BoxDecoration(color: Color(0xFF4CAF50), shape: BoxShape.circle, border: Border.all(color: context.cardColor, width: 2)))),
              ],
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: context.textColor)),
                  const SizedBox(height: 4),
                  Text(message, style: GoogleFonts.inter(fontSize: 14, color: context.textSecondary), maxLines: 1, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(time, style: GoogleFonts.inter(fontSize: 12, color: context.textSecondary)),
                const SizedBox(height: 6),
                if (badge.isNotEmpty)
                  Container(padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: Color(0xFF4CAF50), shape: BoxShape.circle), child: Text(badge, style: TextStyle(color: context.cardColor, fontSize: 10, fontWeight: FontWeight.bold))),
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
  final String name;
  final String imageUrl;
  final bool isOnline;
  final List<ChatMessage> initialMessages;

  const ChatDetailScreen({
    super.key,
    required this.name,
    required this.imageUrl,
    required this.isOnline,
    required this.initialMessages,
  });

  @override
  State<ChatDetailScreen> createState() => _ChatDetailScreenState();
}

class _ChatDetailScreenState extends State<ChatDetailScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  late List<ChatMessage> _messages;

  @override
  void initState() {
    super.initState();
    _messages = List.from(widget.initialMessages);
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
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
    final timeStr = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    setState(() {
      _messages.add(ChatMessage(text: text, time: timeStr, isMine: true));
    });
    _messageController.clear();

    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: AppBar(
        backgroundColor: context.cardColor,
        elevation: 0,
        leadingWidth: 40,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: context.textColor, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Row(
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: Image.network(widget.imageUrl, width: 44, height: 44, fit: BoxFit.cover),
                ),
                if (widget.isOnline)
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: const Color(0xFF4CAF50),
                        shape: BoxShape.circle,
                        border: Border.all(color: context.cardColor, width: 2),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.name, style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: context.textColor)),
                if (widget.isOnline)
                  Text('в сети', style: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF4CAF50), fontWeight: FontWeight.w500)),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.phone_rounded, color: Color(0xFF4CAF50), size: 26),
            onPressed: () {},
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              itemCount: _messages.length + 1,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text('Сегодня', style: GoogleFonts.inter(fontSize: 13, color: context.textSecondary.withOpacity(0.7))),
                      ),
                    ),
                  );
                }
                final msg = _messages[index - 1];
                return _buildMessageBubble(msg);
              },
            ),
          ),
          _buildInputBar(),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage msg) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment: msg.isMine ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Flexible(
            child: Container(
              constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.72),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: msg.isMine ? const Color(0xFF4CAF50) : context.cardColor,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(20),
                  topRight: const Radius.circular(20),
                  bottomLeft: msg.isMine ? const Radius.circular(20) : const Radius.circular(4),
                  bottomRight: msg.isMine ? const Radius.circular(4) : const Radius.circular(20),
                ),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 6, offset: const Offset(0, 2)),
                ],
              ),
              child: Column(
                crossAxisAlignment: msg.isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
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
                      color: msg.isMine ? Colors.white.withOpacity(0.75) : context.textSecondary,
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
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 10, offset: const Offset(0, -3))],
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
              child: const Icon(Icons.add_rounded, color: Color(0xFF555555), size: 24),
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
                        style: GoogleFonts.inter(fontSize: 15, color: context.textColor),
                        decoration: InputDecoration(
                          hintText: 'Сообщение',
                          hintStyle: GoogleFonts.inter(fontSize: 15, color: context.textSecondary.withOpacity(0.6)),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.zero,
                          isCollapsed: true,
                        ),
                        textCapitalization: TextCapitalization.sentences,
                        onSubmitted: (_) => _sendMessage(),
                      ),
                    ),
                    const Icon(Icons.sentiment_satisfied_alt_rounded, color: Color(0xFF888888), size: 22),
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
                child: const Icon(Icons.send_rounded, color: Colors.white, size: 22),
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
          _buildProfileHeader(context, currentUser),
          const SizedBox(height: 55),
          Text(GlobalState.displayName, style: GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.bold, color: context.textColor)),
          const SizedBox(height: 4),
          Text('+992 ${GlobalState.userPhone}', style: GoogleFonts.inter(fontSize: 14, color: context.textSecondary, fontWeight: FontWeight.w500)),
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
                        'Заказы', 
                        '${orders.length}', 
                        Icons.assignment_outlined, 
                        const Color(0xFF2196F3),
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const OrdersScreen())),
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
                        'Избранное', 
                        '${favorites.length}', 
                        Icons.favorite_border, 
                        const Color(0xFFE91E63),
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const FavoritesScreen())),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    'Потрачено', 
                    '1,250 c.', 
                    Icons.account_balance_wallet_outlined, 
                    const Color(0xFF4CAF50),
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const PaymentsScreen())),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _buildMasterCabinetCard(),
          const SizedBox(height: 24),
          _buildProfileGrid(currentUser),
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
                    gradient: const LinearGradient(colors: [Color(0xFFFFF8E1), Color(0xFFFFF3CD)]),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: const Color(0xFFFFD54F), width: 1.5),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 48, height: 48,
                        decoration: BoxDecoration(color: const Color(0xFFFF9800).withOpacity(0.15), shape: BoxShape.circle),
                        child: const Icon(Icons.hourglass_top_rounded, color: Color(0xFFFF9800), size: 26),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Ваш запрос в процессе', style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w800, color: const Color(0xFF795548))),
                            const SizedBox(height: 4),
                            Text('Мы рассматриваем вашу заявку на становление мастером. Ответ придёт в течение 24 часов.', style: GoogleFonts.inter(fontSize: 12, color: const Color(0xFF795548), height: 1.4)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ).animate().fadeIn(duration: 400.ms).slideY(begin: -0.1, end: 0),
              );
            },
          ),
          _buildSettingsList(context),
          const SizedBox(height: 32),
          _buildLogoutButton(),
          const SizedBox(height: 16),
          _buildVersionFooter(),
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color, {VoidCallback? onTap}) {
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
    // Проверяем, является ли текущий пользователь мастером
    final isMaster = UserStorage.findMasterByPhone(GlobalState.userPhone) != null;
    if (!isMaster) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: InkWell(
        onTap: () {
          final master = UserStorage.findMasterByPhone(GlobalState.userPhone);
          if (master != null) {
            Navigator.push(context, MaterialPageRoute(builder: (context) => MasterCabinetScreen(master: master)));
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
                child: const Icon(Icons.work_outline_rounded, color: Colors.white, size: 24),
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
              Icon(Icons.arrow_forward_ios_rounded, size: 16, color: const Color(0xFF27AE60).withOpacity(0.4)),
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
            gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF4CAF50), Color(0xFF2E7D32)]),
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Профиль', style: GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.w800, color: context.cardColor)),
              Container(width: 44, height: 44, decoration: BoxDecoration(color: context.cardColor.withOpacity(0.15), shape: BoxShape.circle), child: Icon(Icons.settings_outlined, color: context.cardColor, size: 22)),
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
                decoration: BoxDecoration(color: Color(0xFFE8F5E9), borderRadius: BorderRadius.circular(24), border: Border.all(color: context.cardColor, width: 4), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: Offset(0, 4))]),
                child: Center(child: Text(GlobalState.initials, style: GoogleFonts.inter(fontSize: 28, fontWeight: FontWeight.w800, color: const Color(0xFF4CAF50)))),
              ),
              Positioned(
                bottom: -2,
                right: -2,
                child: Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(color: Color(0xFF4CAF50), shape: BoxShape.circle, border: Border.all(color: context.cardColor, width: 2.5)),
                  child: Icon(Icons.edit_rounded, color: context.cardColor, size: 14),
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
          Expanded(child: InkWell(onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (context) => const CartScreen())), child: _buildGridCard(Icons.shopping_bag_outlined, 'Корзина', 'Оформить заказ', cartManager.itemCount.toString(), const Color(0xFF4CAF50)))),
          const SizedBox(width: 16),
          Expanded(child: InkWell(onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (context) => const FavoritesScreen())), child: _buildGridCard(Icons.favorite_outline_rounded, 'Избранное', 'Мастера и товары', user.favoriteCount.toString(), const Color(0xFF4CAF50)))),
        ],
      ),
    ).animate().fadeIn(delay: 400.ms);
  }

  Widget _buildGridCard(IconData icon, String title, String subtitle, String badge, Color color) {
    return Container(padding: EdgeInsets.all(20), decoration: BoxDecoration(color: context.cardColor, borderRadius: BorderRadius.circular(24), border: Border.all(color: context.dividerColor)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Icon(icon, color: color, size: 28), if (badge != "0") Container(padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(10)), child: Text(badge, style: TextStyle(color: context.cardColor, fontSize: 10, fontWeight: FontWeight.bold)))]), SizedBox(height: 24), Text(title, style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: context.textColor)), Text(subtitle, style: GoogleFonts.inter(fontSize: 12, color: context.textSecondary))]));
  }

  Widget _buildSettingsList(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        decoration: BoxDecoration(color: context.cardColor, borderRadius: BorderRadius.circular(24), border: Border.all(color: context.dividerColor)),
        child: Column(
          children: [
            _buildListItem(context, Icons.history_rounded, 'История заказов', '12'),
            _buildDivider(),
            _buildListItem(context, Icons.credit_card_rounded, 'Способы оплаты', 'Visa •• 4521'),
            _buildDivider(),
            _buildListItem(context, Icons.location_on_outlined, 'Мои адреса', '3'),
            _buildDivider(),
            _buildListItem(context, Icons.notifications_none_rounded, 'Уведомления', ''),
            _buildDivider(),
            _buildListItem(context, Icons.security_rounded, 'Безопасность', ''),
            _buildDivider(),
            _buildListItem(context, Icons.settings_outlined, 'Настройки', ''),
            _buildDivider(),
            _buildListItem(context, Icons.help_outline_rounded, 'Помощь и поддержка', ''),
          ],
        ),
      ),
    ).animate().fadeIn(delay: 500.ms);
  }

  Widget _buildListItem(BuildContext context, IconData icon, String title, String trailingText) {
    return InkWell(
      onTap: () {
        if (title == 'История заказов') {
          Navigator.of(context).push(MaterialPageRoute(builder: (context) => const OrderHistoryScreen()));
        } else if (title == 'Способы оплаты') {
          Navigator.of(context).push(MaterialPageRoute(builder: (context) => const PaymentMethodsScreen()));
        } else if (title == 'Мои адреса') {
          Navigator.of(context).push(MaterialPageRoute(builder: (context) => const MyAddressesScreen()));
        } else if (title == 'Уведомления') {
          Navigator.of(context).push(MaterialPageRoute(builder: (context) => const NotificationsScreen()));
        } else if (title == 'Безопасность') {
          Navigator.of(context).push(MaterialPageRoute(builder: (context) => const SecurityScreen()));
        } else if (title == 'Настройки') {
          Navigator.of(context).push(MaterialPageRoute(builder: (context) => const SettingsScreen()));
        } else if (title == 'Помощь и поддержка') {
          Navigator.of(context).push(MaterialPageRoute(builder: (context) => const HelpSupportScreen()));
        }
      },
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(width: 40, height: 40, decoration: BoxDecoration(color: context.surfaceColor, borderRadius: BorderRadius.circular(12)), child: Icon(icon, size: 20, color: context.textSecondary)),
            const SizedBox(width: 16),
            Text(title, style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w600, color: context.textColor)),
            const Spacer(),
            if (trailingText.isNotEmpty) Text(trailingText, style: GoogleFonts.inter(fontSize: 13, color: context.textSecondary)),
            const SizedBox(width: 8),
            Icon(Icons.arrow_forward_ios_rounded, size: 14, color: context.textSecondary),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider() => Divider(height: 1, color: context.dividerColor, indent: 70, endIndent: 20);

  Widget _buildLogoutButton() {
    return Center(
      child: TextButton.icon(
        onPressed: () {
          showDialog(
            context: context,
            builder: (ctx) => AlertDialog(
              title: Text('Выйти из аккаунта?', style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
              content: Text('Вы уверены, что хотите выйти?', style: GoogleFonts.inter()),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: Text('Отмена', style: GoogleFonts.inter()),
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
                  child: Text('Выйти', style: GoogleFonts.inter(color: Colors.redAccent, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          );
        },
        icon: const Icon(Icons.logout_rounded, color: Colors.redAccent, size: 20),
        label: Text('Выйти из аккаунта', style: GoogleFonts.inter(color: Colors.redAccent, fontSize: 16, fontWeight: FontWeight.bold)),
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
    return Center(child: Text('Master Chas - v1.0.0', style: GoogleFonts.inter(fontSize: 12, color: context.textSecondary)));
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
  final _cityController = TextEditingController(text: 'Москва');
  final _expController = TextEditingController();
  final _aboutController = TextEditingController();
  String _specialty = 'Электрик';
  bool _isLoading = false;

  final List<String> _specialties = [
    'Электрик', 'Сантехник', 'Отделочник', 'Плотник',
    'Сборщик мебели', 'Маляр', 'Уборщик', 'Другое',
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
    if (_nameController.text.trim().isEmpty || _phoneController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Заполните обязательные поля (имя и телефон)'), backgroundColor: Colors.redAccent, behavior: SnackBarBehavior.floating),
      );
      return;
    }
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 1500));
    masterApplicationSent.value = true;
    if (mounted) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Заявка успешно отправлена! Ответ придёт в течение 24 часов.'), backgroundColor: Color(0xFF4CAF50), behavior: SnackBarBehavior.floating),
      );
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new, size: 20, color: Colors.black87), onPressed: () => Navigator.pop(context)),
        title: Text('Стать мастером', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.black87)),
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
                gradient: const LinearGradient(colors: [Color(0xFF43A047), Color(0xFF2E7D32)]),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(12)),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.star_rounded, color: Colors.white, size: 14),
                        const SizedBox(width: 6),
                        Text('ЗАРАБАТЫВАЙТЕ БОЛЬШЕ', style: GoogleFonts.inter(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.5)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text('Принимайте заказы\nрядом с домом', style: GoogleFonts.inter(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800, height: 1.2)),
                  const SizedBox(height: 8),
                  Text('Средний доход мастера — 80 000 ₽ в месяц', style: GoogleFonts.inter(color: Colors.white.withOpacity(0.85), fontSize: 13)),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      _buildStat('184', 'Мастеров'),
                      _buildStatDivider(),
                      _buildStat('3.2k', 'Заказов/мес'),
                      _buildStatDivider(),
                      _buildStat('4.8★', 'Рейтинг'),
                    ],
                  ),
                ],
              ),
            ).animate().fadeIn().slideY(begin: -0.05, end: 0),
            const SizedBox(height: 20),
            // --- Form ---
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Заявка мастера', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.black87)),
                  const SizedBox(height: 20),
                  _buildField(label: 'ВАШ ИМЯ*', icon: Icons.person_outline_rounded, controller: _nameController, hint: 'Иван Петров'),
                  const SizedBox(height: 16),
                  _buildField(label: 'ТЕЛЕФОН*', icon: Icons.phone_outlined, controller: _phoneController, hint: '+7 999 000 00 00', keyboard: TextInputType.phone),
                  const SizedBox(height: 16),
                  _buildField(label: 'ГОРОД', icon: Icons.location_on_outlined, controller: _cityController, hint: 'Москва'),
                  const SizedBox(height: 16),
                  Text('СПЕЦИАЛЬНОСТЬ*', style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.grey[500], letterSpacing: 0.8)),
                  const SizedBox(height: 8),
                  Container(
                    decoration: BoxDecoration(border: Border.all(color: Colors.grey[200]!), borderRadius: BorderRadius.circular(14)),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Row(
                      children: [
                        Icon(Icons.work_outline_rounded, color: Colors.grey[400], size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _specialty,
                              isExpanded: true,
                              icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF4CAF50)),
                              style: GoogleFonts.inter(fontSize: 15, color: Colors.black87),
                              items: _specialties.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                              onChanged: (v) => setState(() => _specialty = v!),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildField(label: 'ОПЫТ', icon: Icons.military_tech_outlined, controller: _expController, hint: '5 лет'),
                  const SizedBox(height: 16),
                  Text('О СЕБЕ', style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.grey[500], letterSpacing: 0.8)),
                  const SizedBox(height: 8),
                  Container(
                    decoration: BoxDecoration(border: Border.all(color: Colors.grey[200]!), borderRadius: BorderRadius.circular(14)),
                    padding: const EdgeInsets.all(14),
                    child: TextField(
                      controller: _aboutController,
                      maxLines: 4,
                      style: GoogleFonts.inter(fontSize: 15, color: Colors.black87),
                      decoration: InputDecoration(
                        hintText: 'Расскажите о своём опыте и услугах...',
                        hintStyle: GoogleFonts.inter(color: Colors.grey[400], fontSize: 14),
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
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  elevation: 0,
                ),
                child: _isLoading
                    ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                    : Text('Отправить заявку', style: GoogleFonts.inter(fontSize: 17, fontWeight: FontWeight.w700)),
              ),
            ).animate().fadeIn(delay: 200.ms),
            const SizedBox(height: 12),
            Text(
              'Нажимая кнопку, вы соглашаетесь с условиями работы мастера на платформе Master Chas',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(fontSize: 12, color: Colors.grey[500], height: 1.4),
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
          Text(value, style: GoogleFonts.inter(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
          Text(label, style: GoogleFonts.inter(color: Colors.white.withOpacity(0.8), fontSize: 11)),
        ],
      ),
    );
  }

  Widget _buildStatDivider() {
    return Container(width: 1, height: 32, color: Colors.white.withOpacity(0.3));
  }

  Widget _buildField({required String label, required IconData icon, required TextEditingController controller, required String hint, TextInputType keyboard = TextInputType.text}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.grey[500], letterSpacing: 0.8)),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(border: Border.all(color: Colors.grey[200]!), borderRadius: BorderRadius.circular(14)),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          child: Row(
            children: [
              Icon(icon, color: Colors.grey[400], size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: controller,
                  keyboardType: keyboard,
                  style: GoogleFonts.inter(fontSize: 15, color: Colors.black87),
                  decoration: InputDecoration(
                    hintText: hint,
                    hintStyle: GoogleFonts.inter(color: Colors.grey[400], fontSize: 14),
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
class OrderHistoryScreen extends StatelessWidget {
  const OrderHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bgColor,
      appBar: AppBar(backgroundColor: context.cardColor, elevation: 0, centerTitle: true, leading: IconButton(icon: Icon(Icons.arrow_back_ios_new, color: context.textColor, size: 20), onPressed: () => Navigator.of(context).pop()), title: Text('История заказов', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w700, color: context.textColor))),
      body: ListView(padding: const EdgeInsets.all(24), children: [_buildOrderCard(context, 'Электрик · Алексей Иванов', '28 апр 2026 · 14:30', '1 800 ₽'), const SizedBox(height: 16), _buildOrderCard(context, 'Сантехник · Дмитрий Петров', '25 апр 2026 · 10:00', '1 500 ₽'), const SizedBox(height: 16), _buildOrderCard(context, 'Ремонт · Сергей Сидоров', '20 апр 2026 · 16:45', '2 400 ₽')]),
    );
  }

  Widget _buildOrderCard(BuildContext context, String masterInfo, String dateTime, String price) {
    return Container(padding: EdgeInsets.all(20), decoration: BoxDecoration(color: context.cardColor, borderRadius: BorderRadius.circular(24), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: Offset(0, 4))]), child: Row(children: [Container(width: 32, height: 32, decoration: BoxDecoration(color: Color(0xFFE8F5E9), shape: BoxShape.circle), child: Icon(Icons.check_circle_outline_rounded, color: Color(0xFF4CAF50), size: 20)), SizedBox(width: 16), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(masterInfo, style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.bold, color: context.textColor)), SizedBox(height: 4), Text(dateTime, style: GoogleFonts.inter(fontSize: 13, color: context.textSecondary))])), Text(price, style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w800, color: context.textColor))])).animate().fadeIn(duration: 400.ms).slideX(begin: 0.1, end: 0);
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
      appBar: AppBar(backgroundColor: context.cardColor, elevation: 0, centerTitle: true, leading: IconButton(icon: Icon(Icons.arrow_back_ios_new, color: context.textColor, size: 20), onPressed: () => Navigator.of(context).pop()), title: Text('Корзина', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w700, color: context.textColor))),
      body: cartManager.items.isEmpty ? _buildEmptyCart() : Column(children: [Expanded(child: ListView.separated(padding: const EdgeInsets.all(24), itemCount: cartManager.items.length, separatorBuilder: (context, index) => const SizedBox(height: 16), itemBuilder: (context, index) => _buildCartItem(cartManager.items[index]))), _buildCartFooter()]),
    );
  }

  Widget _buildEmptyCart() {
    return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.shopping_bag_outlined, size: 80, color: Colors.grey[300]), SizedBox(height: 24), Text('В корзине пока пусто', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey[400])), SizedBox(height: 12), ElevatedButton(onPressed: () => Navigator.pop(context), style: ElevatedButton.styleFrom(backgroundColor: Color(0xFF4CAF50), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))), child: Text('Перейти в магазин', style: TextStyle(color: context.cardColor)))]));
  }

  Widget _buildCartItem(CartItem item) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: context.cardColor, borderRadius: BorderRadius.circular(24), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: Offset(0, 4))]),
      child: Row(
        children: [
          ClipRRect(borderRadius: BorderRadius.circular(16), child: Image.network(item.product.imageUrl, width: 80, height: 80, fit: BoxFit.contain)),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Expanded(child: Text(item.product.name, style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.bold), maxLines: 2, overflow: TextOverflow.ellipsis)), InkWell(onTap: () => cartManager.removeItem(item.product.id), child: const Icon(Icons.delete_outline_rounded, color: Colors.grey, size: 20))]),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('${item.product.price} ₽', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w800, color: const Color(0xFF4CAF50))),
                    Container(
                      decoration: BoxDecoration(color: context.surfaceColor, borderRadius: BorderRadius.circular(20)),
                      child: Row(
                        children: [
                          _buildQtyBtn(Icons.remove, () => cartManager.updateQuantity(item.product.id, -1)),
                          Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Text(item.quantity.toString(), style: const TextStyle(fontWeight: FontWeight.bold))),
                          _buildQtyBtn(Icons.add, () => cartManager.updateQuantity(item.product.id, 1), isAdd: true),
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
        decoration: isAdd ? const BoxDecoration(color: Color(0xFF4CAF50), shape: BoxShape.circle) : null,
        child: Icon(icon, size: 16, color: isAdd ? context.cardColor : Colors.black),
      ),
    );
  }

  Widget _buildCartFooter() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: context.cardColor, borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('Доставка', style: GoogleFonts.inter(fontSize: 15, color: context.textSecondary)), Text('Бесплатно', style: TextStyle(color: Color(0xFF4CAF50), fontWeight: FontWeight.bold))]),
          const SizedBox(height: 16),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('Итого', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w800)), Text('${cartManager.totalAmount} ₽', style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.w900))]),
          const SizedBox(height: 24),
          SizedBox(width: double.infinity, height: 60, child: ElevatedButton(onPressed: () {}, style: ElevatedButton.styleFrom(backgroundColor: Color(0xFF4CAF50), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))), child: Text('Оформить заказ', style: TextStyle(color: context.cardColor, fontSize: 18, fontWeight: FontWeight.bold))))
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
  String _selectedCategory = 'Все';
  final TextEditingController _searchController = TextEditingController();

  final List<Product> _allProducts = [
    Product(id: 's1', name: 'Шуруповёрт ', price: 5990, imageUrl: 'https://ir.ozone.ru/s3/multimedia-1-d/wc1000/10025324581.jpg'),
    Product(id: 's2', name: 'Молоток столярный', price: 590, imageUrl: 'https://ir.ozone.ru/s3/multimedia-1-v/wc1000/7579604191.jpg'),
    Product(id: 's3', name: 'Ящик для инструментов', price: 2580, imageUrl: 'https://ir.ozone.ru/s3/multimedia-1-d/wc1000/9381265213.jpg'),
    Product(id: 's4', name: 'Ключ разводной', price: 790, imageUrl: 'https://ir.ozone.ru/s3/multimedia-1-k/wc1000/8014044728.jpg'),
    Product(id: 's6', name: 'Набор отверток 12шт', price: 1200, imageUrl: 'https://ir.ozone.ru/s3/multimedia-1-f/wc1000/7297337931.jpg'),
    Product(id: 's8', name: 'Рулетка 5м', price: 450, imageUrl: 'https://ir.ozone.ru/s3/multimedia-1-3/wc1000/9265386279.jpg'),
    Product(id: 's9', name: 'Уровень 40см', price: 980, imageUrl: 'https://ir.ozone.ru/s3/multimedia-1-a/wc1000/10000801486.jpg'),
  ];

  List<Product> get _filteredProducts {
    if (_selectedCategory == 'Все') return _allProducts;
    if (_selectedCategory == 'Электроинструмент') {
      return _allProducts.where((p) => p.name.contains('Шуруповёрт') || p.name.contains('Лобзик') || p.name.contains('Перфоратор')).toList();
    }
    if (_selectedCategory == 'Ручной инструмент') {
      return _allProducts.where((p) => p.name.contains('Молоток') || p.name.contains('Ключ') || p.name.contains('Набор отверток')).toList();
    }
    return _allProducts;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Магазин', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.black87)),
        centerTitle: true,
        actions: [
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.shopping_cart_outlined, color: Colors.black87),
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const CartScreen())),
              ),
              Positioned(
                right: 8, top: 8,
                child: ListenableBuilder(
                  listenable: CartManager(),
                  builder: (context, _) => CartManager().itemCount > 0 
                    ? Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(color: Color(0xFF28a745), shape: BoxShape.circle),
                        child: Text(CartManager().itemCount.toString(), style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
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
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4))]),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'Поиск товара',
          hintStyle: GoogleFonts.inter(color: Colors.grey[400], fontSize: 15),
          prefixIcon: Icon(Icons.search, color: Colors.grey[400]),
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
        gradient: const LinearGradient(colors: [Color(0xFF28a745), Color(0xFF218838)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Скидка до 30%', style: GoogleFonts.inter(color: Colors.white.withOpacity(0.9), fontSize: 13, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Text('На электроинструмент BERALI', style: GoogleFonts.inter(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          Text('Бесплатная доставка от 3000 ₽', style: GoogleFonts.inter(color: Colors.white.withOpacity(0.8), fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildCategories() {
    final categories = ['Все', 'Электроинструмент', 'Ручной инструмент'];
    return Container(
      height: 40,
      margin: const EdgeInsets.symmetric(vertical: 24),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: categories.length,
        itemBuilder: (context, index) {
          bool isSelected = _selectedCategory == categories[index];
          return GestureDetector(
            onTap: () => setState(() => _selectedCategory = categories[index]),
            child: Container(
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFF28a745) : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: isSelected ? const Color(0xFF28a745) : Colors.transparent),
              ),
              child: Text(categories[index], style: GoogleFonts.inter(color: isSelected ? Colors.white : Colors.black87, fontWeight: isSelected ? FontWeight.bold : FontWeight.w600, fontSize: 13)),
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
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisSpacing: 16, crossAxisSpacing: 16, childAspectRatio: 0.72),
        itemCount: products.length,
        itemBuilder: (context, index) => _buildShopProductCard(products[index]),
      ),
    );
  }

  Widget _buildShopProductCard(Product product) {
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Padding(padding: const EdgeInsets.all(16), child: Center(child: Image.network(product.imageUrl, fit: BoxFit.contain)))),
          Padding(
            padding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.star_rounded, color: Colors.orange, size: 14),
                    const SizedBox(width: 4),
                    Text('4.8', style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.bold)),
                    const SizedBox(width: 4),
                    Text('• в наличии', style: GoogleFonts.inter(fontSize: 11, color: Colors.grey[400])),
                  ],
                ),
                const SizedBox(height: 8),
                Text(product.name, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w700), maxLines: 2, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('${product.price} ₽', style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w800, color: Colors.black87)),
                    GestureDetector(
                      onTap: () {
                        CartManager().addItem(product);
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${product.name} добавлен в корзину'), duration: const Duration(seconds: 1), backgroundColor: const Color(0xFF28a745), behavior: SnackBarBehavior.floating));
                      },
                      child: Container(width: 32, height: 32, decoration: const BoxDecoration(color: Color(0xFF28a745), shape: BoxShape.circle), child: const Icon(Icons.add, color: Colors.white, size: 20)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms).scale(begin: const Offset(0.95, 0.95), end: const Offset(1, 1));
  }
}




// --- Payment Methods Screen ---
class PaymentCard {
  final String id;
  final String type;
  final String lastFour;
  final String expiry;
  bool isPrimary;

  PaymentCard({required this.id, required this.type, required this.lastFour, required this.expiry, this.isPrimary = false});
}

class CardNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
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
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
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
    PaymentCard(id: '1', type: 'Visa', lastFour: '4521', expiry: '09/27', isPrimary: true),
    PaymentCard(id: '2', type: 'Mastercard', lastFour: '8810', expiry: '03/28', isPrimary: false),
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
                    Text('Новая карта', style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.bold, color: context.textColor)),
                    InkWell(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(color: context.surfaceColor, shape: BoxShape.circle),
                        child: Icon(Icons.close_rounded, size: 18, color: context.textColor),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Text('Номер карты', style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: context.textSecondary)),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(color: context.surfaceColor, borderRadius: BorderRadius.circular(12)),
                  child: TextField(
                    controller: numController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      CardNumberFormatter(),
                    ],
                    style: GoogleFonts.inter(fontSize: 16, color: context.textColor),
                    decoration: InputDecoration(border: InputBorder.none, hintText: '1234 5678 9012 3456', hintStyle: TextStyle(color: context.textSecondary)),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Срок (ММ/ГГ)', style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: context.textSecondary)),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            decoration: BoxDecoration(color: context.surfaceColor, borderRadius: BorderRadius.circular(12)),
                            child: TextField(
                              controller: expController,
                              keyboardType: TextInputType.datetime,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                ExpiryDateFormatter(),
                              ],
                              style: GoogleFonts.inter(fontSize: 16, color: context.textColor),
                              decoration: InputDecoration(border: InputBorder.none, hintText: '09/27', hintStyle: TextStyle(color: context.textSecondary)),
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
                          Text('CVV', style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: context.textSecondary)),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            decoration: BoxDecoration(color: context.surfaceColor, borderRadius: BorderRadius.circular(12)),
                            child: TextField(
                              controller: cvvController,
                              keyboardType: TextInputType.number,
                              obscureText: true,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(3),
                              ],
                              style: GoogleFonts.inter(fontSize: 16, color: context.textColor),
                              decoration: InputDecoration(border: InputBorder.none, hintText: '123', hintStyle: TextStyle(color: context.textSecondary)),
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
                      if (numController.text.length >= 4 && expController.text.isNotEmpty) {
                        setState(() {
                          _cards.add(PaymentCard(
                            id: DateTime.now().toString(),
                            type: numController.text.startsWith('4') || numController.text.startsWith('5') ? 'Mastercard' : 'Visa',
                            lastFour: numController.text.substring(numController.text.length - 4),
                            expiry: expController.text,
                            isPrimary: _cards.isEmpty,
                          ));
                        });
                        Navigator.pop(context);
                      }
                    },
                    icon: Icon(Icons.check, color: context.cardColor, size: 20),
                    label: Text('Сохранить карту', style: TextStyle(color: context.cardColor, fontSize: 16, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF28a745),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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
      appBar: AppBar(backgroundColor: context.cardColor, elevation: 0, centerTitle: true, leading: IconButton(icon: Icon(Icons.arrow_back_ios_new, color: context.textColor, size: 20), onPressed: () => Navigator.of(context).pop()), title: Text('Способы оплаты', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w700, color: context.textColor))),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Column(
            children: [
              if (_cards.isNotEmpty)
                Container(
                  decoration: BoxDecoration(color: context.cardColor, borderRadius: BorderRadius.circular(24), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: Offset(0, 4))]),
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
                        BoxShadow(color: const Color(0xFF28a745).withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 8)),
                      ],
                    ),
                    child: ElevatedButton.icon(
                      onPressed: _showAddCardDialog,
                      icon: Icon(Icons.add, color: context.cardColor),
                      label: Text('Добавить карту', style: TextStyle(color: context.cardColor, fontSize: 18, fontWeight: FontWeight.bold)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF28a745),
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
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
          const Icon(Icons.credit_card_outlined, color: Color(0xFF28a745), size: 28),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${card.type} •• ${card.lastFour}', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: context.textColor)),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text('Истекает ${card.expiry}', style: GoogleFonts.inter(fontSize: 13, color: context.textSecondary)),
                    if (card.isPrimary) ...[
                      Text(' · ', style: GoogleFonts.inter(fontSize: 13, color: context.textSecondary)),
                      Text('Основная', style: GoogleFonts.inter(fontSize: 13, color: context.textSecondary)),
                    ]
                  ],
                ),
              ],
            ),
          ),
          if (!card.isPrimary)
            InkWell(
              onTap: () => _setPrimary(card.id),
              child: Text('Сделать осн.', style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.bold, color: const Color(0xFF28a745))),
            ),
          const SizedBox(width: 16),
          InkWell(
            onTap: () => _deleteCard(card.id),
            child: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 24),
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

  AddressItem({required this.id, required this.name, required this.address, this.isPrimary = false});
}

class MyAddressesScreen extends StatefulWidget {
  const MyAddressesScreen({super.key});

  @override
  State<MyAddressesScreen> createState() => _MyAddressesScreenState();
}

class _MyAddressesScreenState extends State<MyAddressesScreen> {
  final List<AddressItem> _addresses = [
    AddressItem(id: '1', name: 'Дом', address: 'Москва, Тверская 12, кв. 45', isPrimary: true),
    AddressItem(id: '2', name: 'Работа', address: 'Москва, Лесная 5, офис 301', isPrimary: false),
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
                    Text('Новый адрес', style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.bold, color: context.textColor)),
                    InkWell(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(color: context.surfaceColor, shape: BoxShape.circle),
                        child: Icon(Icons.close_rounded, size: 18, color: context.textColor),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Text('Название', style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: context.textSecondary)),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(color: context.surfaceColor, borderRadius: BorderRadius.circular(12)),
                  child: TextField(
                    controller: nameController,
                    style: GoogleFonts.inter(fontSize: 16, color: context.textColor),
                    decoration: InputDecoration(border: InputBorder.none, hintText: 'Дом, Работа, Дача...', hintStyle: TextStyle(color: context.textSecondary)),
                  ),
                ),
                const SizedBox(height: 16),
                Text('Адрес', style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: context.textSecondary)),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(color: context.surfaceColor, borderRadius: BorderRadius.circular(12)),
                  child: TextField(
                    controller: addressController,
                    style: GoogleFonts.inter(fontSize: 16, color: context.textColor),
                    decoration: InputDecoration(border: InputBorder.none, hintText: 'Город, улица, дом, кв.', hintStyle: TextStyle(color: context.textSecondary)),
                  ),
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      if (nameController.text.isNotEmpty && addressController.text.isNotEmpty) {
                        setState(() {
                          _addresses.add(AddressItem(
                            id: DateTime.now().toString(),
                            name: nameController.text,
                            address: addressController.text,
                            isPrimary: _addresses.isEmpty,
                          ));
                        });
                        Navigator.pop(context);
                      }
                    },
                    icon: Icon(Icons.check, color: context.cardColor, size: 20),
                    label: Text('Сохранить адрес', style: TextStyle(color: context.cardColor, fontSize: 16, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF28a745),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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
      appBar: AppBar(backgroundColor: context.cardColor, elevation: 0, centerTitle: true, leading: IconButton(icon: Icon(Icons.arrow_back_ios_new, color: context.textColor, size: 20), onPressed: () => Navigator.of(context).pop()), title: Text('Мои адреса', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w700, color: context.textColor))),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Column(
            children: [
              if (_addresses.isNotEmpty)
                Container(
                  decoration: BoxDecoration(color: context.cardColor, borderRadius: BorderRadius.circular(24), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: Offset(0, 4))]),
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
                        BoxShadow(color: const Color(0xFF28a745).withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 8)),
                      ],
                    ),
                    child: ElevatedButton.icon(
                      onPressed: _showAddAddressDialog,
                      icon: Icon(Icons.add, color: context.cardColor),
                      label: Text('Добавить адрес', style: TextStyle(color: context.cardColor, fontSize: 18, fontWeight: FontWeight.bold)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF28a745),
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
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
    if (address.name.toLowerCase().contains('дом')) {
      iconData = Icons.home_outlined;
    } else if (address.name.toLowerCase().contains('работ') || address.name.toLowerCase().contains('офис')) {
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
                    Text(address.name, style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: context.textColor)),
                    if (address.isPrimary) ...[
                      Text(' · ', style: GoogleFonts.inter(fontSize: 13, color: context.textSecondary)),
                      Text('Основной', style: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF28a745), fontWeight: FontWeight.w600)),
                    ]
                  ],
                ),
                const SizedBox(height: 4),
                Text(address.address, style: GoogleFonts.inter(fontSize: 13, color: context.textSecondary)),
              ],
            ),
          ),
          if (!address.isPrimary)
            InkWell(
              onTap: () => _setPrimary(address.id),
              child: Text('Осн.', style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.bold, color: const Color(0xFF28a745))),
            ),
          const SizedBox(width: 16),
          InkWell(
            onTap: () => _deleteAddress(address.id),
            child: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 24),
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

  NotificationSetting({required this.title, required this.subtitle, required this.icon, required this.isActive});
}

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final List<NotificationSetting> _settings = [
    NotificationSetting(title: 'Push-уведомления', subtitle: 'Статусы заказов и сообщения', icon: Icons.notifications_none_rounded, isActive: true),
    NotificationSetting(title: 'Сообщения от мастеров', subtitle: 'Чаты и звонки', icon: Icons.chat_bubble_outline_rounded, isActive: true),
    NotificationSetting(title: 'Акции и скидки', subtitle: 'Спецпредложения и бонусы', icon: Icons.star_border_rounded, isActive: false),
    NotificationSetting(title: 'Email-рассылка', subtitle: 'Новости и отчёты', icon: Icons.mail_outline_rounded, isActive: false),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bgColor,
      appBar: AppBar(backgroundColor: context.cardColor, elevation: 0, centerTitle: true, leading: IconButton(icon: Icon(Icons.arrow_back_ios_new, color: context.textColor, size: 20), onPressed: () => Navigator.of(context).pop()), title: Text('Уведомления', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w700, color: context.textColor))),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Container(
            decoration: BoxDecoration(color: context.cardColor, borderRadius: BorderRadius.circular(24), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: Offset(0, 4))]),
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
            decoration: BoxDecoration(color: context.surfaceColor, borderRadius: BorderRadius.circular(16)),
            child: Icon(setting.icon, color: context.textColor, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(setting.title, style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: context.textColor)),
                const SizedBox(height: 4),
                Text(setting.subtitle, style: GoogleFonts.inter(fontSize: 13, color: context.textSecondary)),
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
                    Text('Сменить пин-код', style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.bold, color: context.textColor)),
                    InkWell(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(color: context.surfaceColor, shape: BoxShape.circle),
                        child: Icon(Icons.close_rounded, size: 18, color: context.textColor),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Text('Текущий пин-код', style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: context.textSecondary)),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(color: context.surfaceColor, borderRadius: BorderRadius.circular(12)),
                  child: TextField(
                    controller: curPinController,
                    obscureText: true,
                    keyboardType: TextInputType.number,
                    style: GoogleFonts.inter(fontSize: 16, color: context.textColor),
                    decoration: const InputDecoration(border: InputBorder.none),
                  ),
                ),
                const SizedBox(height: 16),
                Text('Новый пин-код', style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: context.textSecondary)),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(color: context.surfaceColor, borderRadius: BorderRadius.circular(12)),
                  child: TextField(
                    controller: newPinController,
                    obscureText: true,
                    keyboardType: TextInputType.number,
                    style: GoogleFonts.inter(fontSize: 16, color: context.textColor),
                    decoration: const InputDecoration(border: InputBorder.none),
                  ),
                ),
                const SizedBox(height: 16),
                Text('Повторите новый', style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: context.textSecondary)),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(color: context.surfaceColor, borderRadius: BorderRadius.circular(12)),
                  child: TextField(
                    controller: repeatPinController,
                    obscureText: true,
                    keyboardType: TextInputType.number,
                    style: GoogleFonts.inter(fontSize: 16, color: context.textColor),
                    decoration: const InputDecoration(border: InputBorder.none),
                  ),
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    icon: Icon(Icons.check, color: context.cardColor, size: 20),
                    label: Text('Сохранить', style: TextStyle(color: context.cardColor, fontSize: 16, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF28a745),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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
                    Text('Активные сессии', style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.bold, color: context.textColor)),
                    InkWell(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(color: context.surfaceColor, shape: BoxShape.circle),
                        child: Icon(Icons.close_rounded, size: 18, color: context.textColor),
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
                      decoration: BoxDecoration(color: context.surfaceColor, borderRadius: BorderRadius.circular(16)),
                      child: Icon(Icons.smartphone_rounded, color: context.textColor, size: 24),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('iPhone 15 · Москва', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: context.textColor)),
                          const SizedBox(height: 4),
                          Text('Сейчас активна', style: GoogleFonts.inter(fontSize: 13, color: context.textSecondary)),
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
                      decoration: BoxDecoration(color: context.surfaceColor, borderRadius: BorderRadius.circular(16)),
                      child: Icon(Icons.laptop_mac_rounded, color: context.textColor, size: 24),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('MacBook Pro · Москва', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: context.textColor)),
                          const SizedBox(height: 4),
                          Text('2 часа назад', style: GoogleFonts.inter(fontSize: 13, color: context.textSecondary)),
                        ],
                      ),
                    ),
                    InkWell(
                      onTap: () {},
                      child: Text('Выйти', style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.redAccent)),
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
      appBar: AppBar(backgroundColor: context.cardColor, elevation: 0, centerTitle: true, leading: IconButton(icon: Icon(Icons.arrow_back_ios_new, color: context.textColor, size: 20), onPressed: () => Navigator.of(context).pop()), title: Text('Безопасность', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w700, color: context.textColor))),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Container(
            decoration: BoxDecoration(color: context.cardColor, borderRadius: BorderRadius.circular(24), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: Offset(0, 4))]),
            child: Column(
              children: [
                InkWell(
                  onTap: _showChangePinDialog,
                  child: _buildSettingItem(Icons.lock_outline_rounded, 'Сменить пин-код', 'Последняя смена 2 мес. назад'),
                ),
                Divider(height: 1, color: context.dividerColor),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(color: context.surfaceColor, borderRadius: BorderRadius.circular(16)),
                        child: Icon(Icons.smartphone_rounded, color: context.textColor, size: 24),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Двухфакторная защита', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: context.textColor)),
                            const SizedBox(height: 4),
                            Text('Защита через SMS', style: GoogleFonts.inter(fontSize: 13, color: context.textSecondary)),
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
                        trackOutlineColor: MaterialStateProperty.all(Colors.transparent),
                      ),
                    ],
                  ),
                ),
                Divider(height: 1, color: context.dividerColor),
                InkWell(
                  onTap: _showActiveSessionsDialog,
                  child: _buildSettingItem(Icons.shield_outlined, 'Активные сессии', '2 устройства'),
                ),
                Divider(height: 1, color: context.dividerColor),
                _buildSettingItem(Icons.description_outlined, 'История входов', 'Последний вход сегодня, 12:30'),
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
            decoration: BoxDecoration(color: context.surfaceColor, borderRadius: BorderRadius.circular(16)),
            child: Icon(icon, color: context.textColor, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: context.textColor)),
                const SizedBox(height: 4),
                Text(subtitle, style: GoogleFonts.inter(fontSize: 13, color: context.textSecondary)),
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
    _phone = GlobalState.userPhone.isEmpty ? '+992 000 000 00' : '+992 ${GlobalState.userPhone}';
  }

  bool _pushEnabled = true;
  bool _callsEnabled = true;

  String _language = 'Русский';
  String _city = 'Душанбе';

  void _showEditDialog(String title, String currentValue, Function(String) onSave, {bool isPhone = false, bool isNumber = false}) {
    final controller = TextEditingController(text: currentValue);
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
                    Text(title, style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.bold, color: context.textColor)),
                    InkWell(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(color: context.surfaceColor, shape: BoxShape.circle),
                        child: Icon(Icons.close_rounded, size: 18, color: context.textColor),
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
                    border: Border.all(color: const Color(0xFF28a745), width: 1),
                  ),
                  child: TextField(
                    controller: controller,
                    keyboardType: (isPhone || isNumber) ? TextInputType.number : TextInputType.text,
                    inputFormatters: isPhone
                        ? [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(9)]
                        : (isNumber ? [FilteringTextInputFormatter.digitsOnly] : []),
                    style: GoogleFonts.inter(fontSize: 16, color: context.textColor),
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
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            elevation: 0,
                          ),
                          child: Text('Отмена', style: TextStyle(color: context.textColor, fontSize: 16, fontWeight: FontWeight.bold)),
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
                          icon: const Icon(Icons.check, color: Colors.white, size: 20),
                          label: const Text('Сохранить', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF28a745),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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

  void _showSelectionDialog(String title, List<String> options, String currentValue, Function(String) onSelect) {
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
                    Text(title, style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.bold, color: context.textColor)),
                    InkWell(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(color: context.surfaceColor, shape: BoxShape.circle),
                        child: Icon(Icons.close_rounded, size: 18, color: context.textColor),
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
                    separatorBuilder: (context, index) => Divider(height: 1, color: context.dividerColor),
                    itemBuilder: (context, index) {
                      final option = options[index];
                      final isSelected = option == currentValue;
                      return ListTile(
                        title: Text(option, style: GoogleFonts.inter(fontSize: 16, color: context.textColor, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
                        trailing: isSelected ? const Icon(Icons.check, color: Color(0xFF28a745)) : null,
                        onTap: () {
                          onSelect(option);
                          Navigator.pop(context);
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
    final isDark = themeNotifier.value == ThemeMode.dark;

    return Scaffold(
      backgroundColor: context.bgColor,
      appBar: AppBar(backgroundColor: context.cardColor, elevation: 0, centerTitle: true, leading: IconButton(icon: Icon(Icons.arrow_back_ios_new, color: context.textColor, size: 20), onPressed: () => Navigator.of(context).pop()), title: Text('Настройки', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w700, color: context.textColor))),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionTitle('ЛИЧНЫЕ ДАННЫЕ'),
              Container(
                decoration: BoxDecoration(color: context.cardColor, borderRadius: BorderRadius.circular(24), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))]),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        children: [
                          Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(color: const Color(0xFFE8F5E9), borderRadius: BorderRadius.circular(20)),
                            child: Center(child: Text('ИП', style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.bold, color: const Color(0xFF4CAF50)))),
                          ),
                          const SizedBox(width: 16),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(_name, style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, color: context.textColor)),
                              const SizedBox(height: 4),
                              Text(_phone, style: GoogleFonts.inter(fontSize: 14, color: context.textSecondary)),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Divider(height: 1, color: context.dividerColor),
                    _buildEditableItem(Icons.person_outline_rounded, 'Имя', _name, () => _showEditDialog('Изменить имя', _name, (val) => setState(() => _name = val))),
                    Divider(height: 1, color: context.dividerColor),
                    _buildEditableItem(Icons.cake_outlined, 'Возраст', _age, () => _showEditDialog('Изменить возраст', _age, (val) => setState(() => _age = val), isNumber: true)),
                    Divider(height: 1, color: context.dividerColor),
                    _buildEditableItem(Icons.phone_outlined, 'Номер телефона', _phone, () => _showEditDialog('Изменить номер', _phone, (val) => setState(() => _phone = val), isPhone: true)),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              _buildSectionTitle('ВНЕШНИЙ ВИД'),
              Container(
                decoration: BoxDecoration(color: context.cardColor, borderRadius: BorderRadius.circular(24), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))]),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Container(width: 48, height: 48, decoration: BoxDecoration(color: context.surfaceColor, borderRadius: BorderRadius.circular(16)), child: Icon(Icons.wb_sunny_outlined, color: context.textColor, size: 24)),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Тёмная тема', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: context.textColor)),
                            const SizedBox(height: 4),
                            Text(isDark ? 'Включена' : 'Выключена', style: GoogleFonts.inter(fontSize: 13, color: context.textSecondary)),
                          ],
                        ),
                      ),
                      Switch(
                        value: isDark,
                        onChanged: (value) {
                          themeNotifier.value = value ? ThemeMode.dark : ThemeMode.light;
                          setState(() {});
                        },
                        activeColor: Colors.white,
                        activeTrackColor: const Color(0xFF28a745),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              _buildSectionTitle('РЕГИОН'),
              Container(
                decoration: BoxDecoration(color: context.cardColor, borderRadius: BorderRadius.circular(24), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))]),
                child: Column(
                  children: [
                    InkWell(
                      onTap: () => _showSelectionDialog('Выберите язык', ['Русский', 'Английский', 'Таджикский'], _language, (val) => setState(() => _language = val)),
                      child: _buildSelectableItem(Icons.language_rounded, 'Язык', _language),
                    ),
                    Divider(height: 1, color: context.dividerColor),
                    InkWell(
                      onTap: () => _showSelectionDialog('Выберите город', ['Москва', 'Санкт-Петербург', 'Нью-Йорк', 'Париж', 'Лондон', 'Токио', 'Дубай', 'Берлин', 'Стамбул', 'Ташкент', 'Душанбе', 'Алматы'], _city, (val) => setState(() => _city = val)),
                      child: _buildSelectableItem(Icons.location_on_outlined, 'Город', _city),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              _buildSectionTitle('УВЕДОМЛЕНИЯ'),
              Container(
                decoration: BoxDecoration(color: context.cardColor, borderRadius: BorderRadius.circular(24), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))]),
                child: Column(
                  children: [
                    _buildToggleItem(Icons.notifications_none_rounded, 'Push-уведомления', _pushEnabled, (val) => setState(() => _pushEnabled = val)),
                    Divider(height: 1, color: context.dividerColor),
                    _buildToggleItem(Icons.phone_iphone_rounded, 'Звонки в чате', _callsEnabled, (val) => setState(() => _callsEnabled = val)),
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
                      Icon(Icons.info_outline_rounded, size: 16, color: context.textSecondary),
                      const SizedBox(width: 8),
                      Text('Master Chas · v1.0.0', style: GoogleFonts.inter(fontSize: 14, color: context.textSecondary)),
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
      child: Text(title, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.bold, color: context.textSecondary, letterSpacing: 0.5)),
    );
  }

  Widget _buildEditableItem(IconData icon, String title, String value, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(width: 48, height: 48, decoration: BoxDecoration(color: context.surfaceColor, borderRadius: BorderRadius.circular(16)), child: Icon(icon, color: const Color(0xFF4CAF50), size: 24)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: context.textColor)),
                  const SizedBox(height: 4),
                  Text(value, style: GoogleFonts.inter(fontSize: 14, color: context.textSecondary)),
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
          Container(width: 48, height: 48, decoration: BoxDecoration(color: context.surfaceColor, borderRadius: BorderRadius.circular(16)), child: Icon(icon, color: context.textColor, size: 24)),
          const SizedBox(width: 16),
          Expanded(child: Text(title, style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: context.textColor))),
          Text(value, style: GoogleFonts.inter(fontSize: 14, color: context.textSecondary)),
          const SizedBox(width: 8),
          Icon(Icons.arrow_forward_ios_rounded, color: context.textSecondary, size: 14),
        ],
      ),
    );
  }

  Widget _buildToggleItem(IconData icon, String title, bool value, Function(bool) onChanged) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Container(width: 48, height: 48, decoration: BoxDecoration(color: context.surfaceColor, borderRadius: BorderRadius.circular(16)), child: Icon(icon, color: context.textColor, size: 24)),
          const SizedBox(width: 16),
          Expanded(child: Text(title, style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: context.textColor))),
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
                    Text('Чат с поддержкой', style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.bold, color: context.textColor)),
                    IconButton(onPressed: () => Navigator.pop(context), icon: Icon(Icons.close_rounded, color: context.textSecondary)),
                  ],
                ),
                const SizedBox(height: 16),
                Text('Опишите ваш вопрос — мы ответим в течение 5 минут.', style: GoogleFonts.inter(fontSize: 14, color: context.textSecondary)),
                const SizedBox(height: 20),
                Container(
                  height: 120,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(color: context.surfaceColor, borderRadius: BorderRadius.circular(16), border: Border.all(color: context.dividerColor)),
                  child: TextField(
                    maxLines: null,
                    style: GoogleFonts.inter(color: context.textColor),
                    decoration: InputDecoration(hintText: 'Ваш вопрос...', hintStyle: GoogleFonts.inter(color: context.textSecondary.withOpacity(0.5)), border: InputBorder.none),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.check, color: Colors.white),
                    label: const Text('Отправить', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF28a745), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), elevation: 0),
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
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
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
                    Text('Частые вопросы', style: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.bold, color: context.textColor)),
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
                        icon: Icon(Icons.close_rounded, color: context.textSecondary, size: 20),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        _buildFAQItem(context, 'Как заказать мастера?', 'Выберите категорию услуги, мастера и удобное время.\nПодтверждение придёт в чат.', 0),
                        _buildFAQDivider(context),
                        _buildFAQItem(context, 'Как оплатить заказ?', 'Картой в приложении или наличными мастеру после выполнения работ.', 1),
                        _buildFAQDivider(context),
                        _buildFAQItem(context, 'Можно ли отменить заказ?', 'Да, бесплатно за 1 час до приезда мастера.', 2),
                        _buildFAQDivider(context),
                        _buildFAQItem(context, 'Как стать мастером?', 'Откройте «Стать мастером» в меню действий и заполните анкету.', 3),
                        _buildFAQDivider(context),
                        _buildFAQItem(context, 'Кто несёт ответственность за качество?', 'Каждый мастер проходит проверку. При спорах поможет поддержка.', 4),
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
            Text(q, style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: context.textColor)),
            const SizedBox(height: 8),
            Text(a, style: GoogleFonts.inter(fontSize: 14, color: context.textSecondary, height: 1.4)),
          ],
        ),
      ),
    ).animate().fadeIn(delay: (100 * index).ms, duration: 400.ms).moveY(begin: 10, end: 0);
  }

  Widget _buildFAQDivider(BuildContext context) => Divider(height: 1, color: context.dividerColor);

  void _showEmailDialog(BuildContext context) {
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
                    Text('Написать на email', style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.bold, color: context.textColor)),
                    IconButton(onPressed: () => Navigator.pop(context), icon: Icon(Icons.close_rounded, color: context.textSecondary)),
                  ],
                ),
                const SizedBox(height: 16),
                Text('Письмо будет отправлено на support@masterchas.ru', style: GoogleFonts.inter(fontSize: 14, color: context.textSecondary)),
                const SizedBox(height: 20),
                _buildLabelField(context, 'Ваш email', 'you@example.com'),
                const SizedBox(height: 16),
                _buildLabelField(context, 'Тема', 'Кратко о проблеме'),
                const SizedBox(height: 16),
                _buildLabelField(context, 'Сообщение', 'Опишите вопрос...', isLarge: true),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.email_outlined, color: Colors.white),
                    label: const Text('Отправить письмо', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF28a745), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), elevation: 0),
                  ),
                ),
              ],
            ),
          ),
        ).animate().scale(duration: 200.ms, curve: Curves.easeOutCubic);
      },
    );
  }

  Widget _buildLabelField(BuildContext context, String label, String hint, {bool isLarge = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: context.textColor)),
        const SizedBox(height: 8),
        Container(
          height: isLarge ? 100 : 48,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(color: context.surfaceColor, borderRadius: BorderRadius.circular(12), border: Border.all(color: context.dividerColor)),
          alignment: isLarge ? Alignment.topLeft : Alignment.centerLeft,
          child: TextField(
            maxLines: isLarge ? null : 1,
            style: GoogleFonts.inter(color: context.textColor, fontSize: 14),
            decoration: InputDecoration(hintText: hint, hintStyle: GoogleFonts.inter(color: context.textSecondary.withOpacity(0.5)), border: InputBorder.none),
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
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Условия использования', style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.bold, color: context.textColor)),
                    IconButton(onPressed: () => Navigator.pop(context), icon: Icon(Icons.close_rounded, color: context.textSecondary)),
                  ],
                ),
                const SizedBox(height: 16),
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildTermsSection(context, '1. Общие положения', 'Используя приложение Master Chas, вы соглашаетесь с условиями настоящего соглашения. Сервис предоставляет платформу для связи пользователей с мастерами по бытовому ремонту.'),
                        _buildTermsSection(context, '2. Регистрация', 'Регистрация осуществляется по номеру телефона. Вы обязуетесь предоставлять достоверные данные и нести ответственность за сохранность доступа к аккаунту.'),
                        _buildTermsSection(context, '3. Заказы и оплата', 'Стоимость услуг указывается мастером. Оплата производится картой в приложении или наличными после выполнения работ. Отмена бесплатна за 1 час до визита.'),
                        _buildTermsSection(context, '4. Ответственность', 'Каждый мастер проходит проверку документов. Споры разрешаются службой поддержки. Сервис не несёт ответственности за действия третьих лиц.'),
                        _buildTermsSection(context, '5. Контакты', 'По всем вопросам: support@masterchas.ru · +7 800 555 35 35'),
                        const SizedBox(height: 16),
                        Text('Дата вступления в силу: 1 января 2026 г.', style: GoogleFonts.inter(fontSize: 12, color: context.textSecondary)),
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

  Widget _buildTermsSection(BuildContext context, String title, String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: context.textColor)),
          const SizedBox(height: 8),
          Text(content, style: GoogleFonts.inter(fontSize: 14, color: context.textSecondary, height: 1.5)),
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
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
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
                        style: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.bold, color: context.textColor),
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
                        icon: Icon(Icons.close_rounded, color: context.textSecondary, size: 20),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Flexible(
                  child: Theme(
                    data: Theme.of(context).copyWith(
                      scrollbarTheme: ScrollbarThemeData(
                        thumbColor: WidgetStateProperty.all(context.textSecondary.withOpacity(0.3)),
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
                            _buildTermsSection(context, '1. Какие данные мы собираем', 'Имя, возраст, номер телефона, адреса доставки, данные платёжных карт (в зашифрованном виде), история заказов и сообщения с мастерами.'),
                            _buildTermsSection(context, '2. Зачем нужны данные', 'Для подбора мастера, проведения оплаты, доставки товаров, поддержки пользователей и улучшения качества сервиса.'),
                            _buildTermsSection(context, '3. Передача третьим лицам', 'Мы не продаём ваши данные. Передаём только мастерам в объёме, необходимом для выполнения заказа, и платёжным системам для проведения транзакций.'),
                            _buildTermsSection(context, '4. Хранение и защита', 'Данные хранятся на защищённых серверах. Используется шифрование, двухфакторная защита и регулярный аудит безопасности.'),
                            _buildTermsSection(context, '5. Ваши права', 'Вы можете запросить, изменить или удалить свои данные в любой момент через настройки или поддержку: support@masterchas.ru.'),
                            const SizedBox(height: 16),
                            Text(
                              'Последнее обновление: 1 января 2026 г.',
                              style: GoogleFonts.inter(fontSize: 14, color: context.textSecondary.withOpacity(0.6)),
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
      appBar: AppBar(backgroundColor: context.cardColor, elevation: 0, centerTitle: true, leading: IconButton(icon: Icon(Icons.arrow_back_ios_new, color: context.textColor, size: 20), onPressed: () => Navigator.pop(context)), title: Text('Помощь и поддержка', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w700, color: context.textColor))),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Container(
          decoration: BoxDecoration(color: context.cardColor, borderRadius: BorderRadius.circular(24), border: Border.all(color: context.dividerColor)),
          child: Column(
            children: [
              _buildActionItem(context, Icons.chat_bubble_outline_rounded, 'Чат с поддержкой', 'Среднее время ответа — 5 мин', const Color(0xFF28a745), () => _showChatDialog(context)),
              _buildDivider(context),
              _buildActionItem(context, Icons.help_outline_rounded, 'Частые вопросы', 'Ответы на популярные вопросы', Colors.blueGrey, () => _showFAQDialog(context)),
              _buildDivider(context),
              _buildActionItem(context, Icons.phone_outlined, 'Позвонить в поддержку', '+7 800 555 35 35', Colors.blue, () {}),
              _buildDivider(context),
              _buildActionItem(context, Icons.email_outlined, 'Написать на email', 'support@masterchas.ru', Colors.redAccent, () => _showEmailDialog(context)),
              _buildDivider(context),
              _buildActionItem(context, Icons.description_outlined, 'Условия использования', '', Colors.grey, () => _showTermsDialog(context)),
              _buildDivider(context),
              _buildActionItem(context, Icons.security_rounded, 'Политика конфиденциальности', '', Colors.blueAccent, () => _showPrivacyDialog(context)),
            ],
          ),
        ),
      ),
    ).animate().fadeIn();
  }

  Widget _buildActionItem(BuildContext context, IconData icon, String title, String subtitle, Color iconColor, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(width: 48, height: 48, decoration: BoxDecoration(color: iconColor.withOpacity(0.1), borderRadius: BorderRadius.circular(16)), child: Icon(icon, color: iconColor, size: 24)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: context.textColor)),
                  if (subtitle.isNotEmpty) ...[const SizedBox(height: 4), Text(subtitle, style: GoogleFonts.inter(fontSize: 13, color: context.textSecondary))],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider(BuildContext context) => Divider(height: 1, color: context.dividerColor, indent: 84, endIndent: 20);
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
  final List<String> _afternoonSlots = ['13:00', '14:00', '15:00', '16:00', '17:00'];
  final List<String> _eveningSlots = ['18:00', '19:00', '20:00', '21:00'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Запись к мастеру', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.black87)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildMasterSmallCard(),
            const SizedBox(height: 30),
            Text('Выберите дату', style: GoogleFonts.inter(fontSize: 17, fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            _buildCalendar(),
            const SizedBox(height: 30),
            Text('Выберите время', style: GoogleFonts.inter(fontSize: 17, fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            _buildTimeSlots(),
            const SizedBox(height: 30),
            Text('Адрес и детали', style: GoogleFonts.inter(fontSize: 17, fontWeight: FontWeight.w700)),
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
            width: 50, height: 50,
            decoration: BoxDecoration(color: widget.master.avatarColor.withOpacity(0.2), shape: BoxShape.circle),
            child: Center(child: Text(widget.master.initials, style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: widget.master.avatarColor))),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.master.name, style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700)),
              Text(widget.master.specialty, style: GoogleFonts.inter(fontSize: 13, color: Colors.grey[600])),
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
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(_getMonthName(_selectedDate), style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700)),
              Row(
                children: [
                  IconButton(icon: const Icon(Icons.chevron_left), onPressed: () => setState(() => _selectedDate = DateTime(_selectedDate.year, _selectedDate.month - 1, 1))),
                  IconButton(icon: const Icon(Icons.chevron_right), onPressed: () => setState(() => _selectedDate = DateTime(_selectedDate.year, _selectedDate.month + 1, 1))),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'].map((d) => Text(d, style: GoogleFonts.inter(fontSize: 12, color: Colors.grey[400], fontWeight: FontWeight.w600))).toList(),
          ),
          const SizedBox(height: 10),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 7, mainAxisSpacing: 8, crossAxisSpacing: 8),
            itemCount: 42,
            itemBuilder: (context, index) {
              DateTime firstDayOfMonth = DateTime(_selectedDate.year, _selectedDate.month, 1);
              int offset = firstDayOfMonth.weekday - 1;
              int day = index + 1 - offset;
              
              if (day <= 0 || day > DateTime(_selectedDate.year, _selectedDate.month + 1, 0).day) return const SizedBox();
              
              bool isSelected = _selectedDate.day == day;
              bool isToday = DateTime.now().day == day && DateTime.now().month == _selectedDate.month && DateTime.now().year == _selectedDate.year;
              
              return GestureDetector(
                onTap: () => setState(() => _selectedDate = DateTime(_selectedDate.year, _selectedDate.month, day)),
                child: Container(
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFF4CAF50) : (isToday ? const Color(0xFF4CAF50).withOpacity(0.1) : Colors.transparent),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(
                      day.toString(),
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                        color: isSelected ? Colors.white : (isToday ? const Color(0xFF4CAF50) : Colors.black87),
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
        _timeSection('Утро', _morningSlots),
        const SizedBox(height: 16),
        _timeSection('День', _afternoonSlots),
        const SizedBox(height: 16),
        _timeSection('Вечер', _eveningSlots),
      ],
    );
  }

  Widget _timeSection(String label, List<String> slots) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.inter(fontSize: 13, color: Colors.grey[500], fontWeight: FontWeight.w600)),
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
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFF4CAF50) : Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: isSelected ? const Color(0xFF4CAF50) : Colors.grey[300]!),
                ),
                child: Text(time, style: GoogleFonts.inter(fontSize: 14, fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500, color: isSelected ? Colors.white : Colors.black87)),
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
            hintText: 'Адрес выезда',
            prefixIcon: const Icon(Icons.location_on_outlined, color: Color(0xFF4CAF50)),
            filled: true,
            fillColor: Colors.grey[50],
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
            contentPadding: const EdgeInsets.all(18),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _commentController,
          maxLines: 3,
          decoration: InputDecoration(
            hintText: 'Комментарий (что нужно сделать)',
            prefixIcon: const Icon(Icons.edit_note_rounded, color: Color(0xFF4CAF50)),
            filled: true,
            fillColor: Colors.grey[50],
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
            contentPadding: const EdgeInsets.all(18),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 34),
      decoration: BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -5))]),
      child: ElevatedButton(
        onPressed: _selectedTime == null ? null : () {
          _showSuccessDialog();
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF4CAF50),
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 54),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          elevation: 0,
        ),
        child: Text(_selectedTime == null ? 'Выберите время' : 'Записаться на $_selectedTime', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700)),
      ),
    );
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 20),
            Container(
              width: 80, height: 80,
              decoration: const BoxDecoration(color: Color(0xFFE8F5E9), shape: BoxShape.circle),
              child: const Icon(Icons.check_circle_rounded, color: Color(0xFF4CAF50), size: 50),
            ),
            const SizedBox(height: 24),
            Text('Запись оформлена!', style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            Text('Мастер приедет в $_selectedTime по адресу:\n${_addressController.text.isEmpty ? "Ваш адрес" : _addressController.text}', textAlign: TextAlign.center, style: GoogleFonts.inter(fontSize: 14, color: Colors.grey[600])),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context); // Close dialog
                Navigator.pop(context); // Back to Master Detail
                Navigator.pop(context); // Back to Masters list
              },
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4CAF50), foregroundColor: Colors.white, minimumSize: const Size(double.infinity, 50), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), elevation: 0),
              child: const Text('Понятно', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  String _getMonthName(DateTime date) {
    const months = ['Январь', 'Февраль', 'Март', 'Апрель', 'Май', 'Июнь', 'Июль', 'Август', 'Сентябрь', 'Октябрь', 'Ноябрь', 'Декабрь'];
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
        title: Text('История заказов', style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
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
                  Icon(Icons.assignment_outlined, size: 64, color: context.hintColor.withOpacity(0.3)),
                  const SizedBox(height: 16),
                  Text('У вас пока нет заказов', style: GoogleFonts.inter(color: context.hintColor)),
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
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: Colors.blue.withOpacity(0.1), shape: BoxShape.circle),
                      child: const Icon(Icons.build_outlined, color: Colors.blue),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(order.serviceName, style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 16)),
                          Text(order.date, style: GoogleFonts.inter(color: context.hintColor, fontSize: 13)),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('${order.price} с.', style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: context.primaryColor)),
                        Text(order.status, style: GoogleFonts.inter(color: Colors.green, fontSize: 12, fontWeight: FontWeight.w600)),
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
        title: Text('Избранное', style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
        backgroundColor: context.scaffoldBackgroundColor,
        elevation: 0,
        foregroundColor: context.textColor,
      ),
      body: ValueListenableBuilder<Set<String>>(
        valueListenable: GlobalState.favoritesNotifier,
        builder: (context, favorites, _) {
          final favMasters = _allMasters.where((m) => favorites.contains(m.id)).toList();
          if (favMasters.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.favorite_border, size: 64, color: context.hintColor.withOpacity(0.3)),
                  const SizedBox(height: 16),
                  Text('Список пуст', style: GoogleFonts.inter(color: context.hintColor)),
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
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)],
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: master.avatarColor.withOpacity(0.1),
                    child: Text(master.initials, style: TextStyle(color: master.avatarColor, fontWeight: FontWeight.bold)),
                  ),
                  title: Text(master.name, style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
                  subtitle: Text(master.specialty, style: GoogleFonts.inter(color: context.hintColor)),
                  trailing: IconButton(
                    icon: const Icon(Icons.favorite, color: Colors.red),
                    onPressed: () {
                      final current = Set<String>.from(GlobalState.favoritesNotifier.value);
                      current.remove(master.id);
                      GlobalState.favoritesNotifier.value = current;
                    },
                  ),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => MasterDetailScreen(master: master))),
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
      PaymentRecord(id: 'p1', title: 'Оплата услуги: Электрика', amount: 120, date: '12 Май, 2024', icon: Icons.bolt),
      PaymentRecord(id: 'p2', title: 'Оплата услуги: Сантехника', amount: 85, date: '10 Май, 2024', icon: Icons.water_drop),
      PaymentRecord(id: 'p3', title: 'Оплата услуги: Клининг', amount: 150, date: '05 Май, 2024', icon: Icons.cleaning_services),
      PaymentRecord(id: 'p4', title: 'Пополнение баланса', amount: 500, date: '01 Май, 2024', icon: Icons.add_card),
    ];

    return Scaffold(
      backgroundColor: context.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('Транзакции', style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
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
              gradient: LinearGradient(colors: [context.primaryColor, context.primaryColor.withOpacity(0.8)]),
              borderRadius: BorderRadius.circular(32),
              boxShadow: [BoxShadow(color: context.primaryColor.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 10))],
            ),
            child: Column(
              children: [
                Text('Общий баланс', style: GoogleFonts.inter(color: Colors.white70, fontSize: 16)),
                const SizedBox(height: 8),
                Text('1,250.00 c.', style: GoogleFonts.inter(color: Colors.white, fontSize: 36, fontWeight: FontWeight.w900)),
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
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: (isExpense ? Colors.red : Colors.green).withOpacity(0.1), shape: BoxShape.circle),
                        child: Icon(payment.icon, color: isExpense ? Colors.red : Colors.green),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(payment.title, style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 15)),
                            Text(payment.date, style: GoogleFonts.inter(color: context.hintColor, fontSize: 12)),
                          ],
                        ),
                      ),
                      Text(
                        '${isExpense ? "-" : "+"}${payment.amount} c.',
                        style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: isExpense ? Colors.red : Colors.green, fontSize: 16),
                      ),
                    ],
                  ),
                ).animate().fadeIn(delay: (index * 100).ms).slideY(begin: 0.2, end: 0);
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
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Text('Кабинет мастера', style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 18)),
        backgroundColor: Colors.white,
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
                      const Icon(Icons.account_balance_wallet_outlined, color: Colors.white70, size: 20),
                      const SizedBox(width: 8),
                      Text('Заработано в этом месяце', style: GoogleFonts.inter(color: Colors.white70, fontSize: 14)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('0 c.', style: GoogleFonts.inter(color: Colors.white, fontSize: 36, fontWeight: FontWeight.w900)),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(12)),
                        child: Text('АКТИВЕН', style: GoogleFonts.inter(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.trending_up, color: Colors.white70, size: 16),
                      const SizedBox(width: 4),
                      Text('+0 новых заказов', style: GoogleFonts.inter(color: Colors.white70, fontSize: 12)),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(child: _buildMiniStat('0', 'Заказы')),
                      const SizedBox(width: 12),
                      Expanded(child: _buildMiniStat(widget.master.rating.toString(), 'Рейтинг')),
                      const SizedBox(width: 12),
                      Expanded(child: _buildMiniStat('0', 'Отзывы')),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => setState(() => isAcceptingOrders = !isAcceptingOrders),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isAcceptingOrders ? Colors.white.withOpacity(0.2) : Colors.red.withOpacity(0.8),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                          ),
                          child: Text(isAcceptingOrders ? 'Принимать заказы' : 'Отдыхаю', style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {},
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: const Color(0xFF0E8A5E),
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                          ),
                          child: Text('Вывести деньги', style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),
            _buildSectionHeader(Icons.calendar_today_outlined, 'Сегодня · 0 активных'),
            _buildEmptyCard('Активных заказов нет'),

            const SizedBox(height: 24),
            _buildSectionHeader(Icons.history_outlined, 'История заказов · 0'),
            _buildEmptyCard('Ещё нет завершённых заказов с отзывами'),

            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Мои услуги', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
                TextButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.add, size: 18, color: Color(0xFF0E8A5E)),
                  label: Text('Добавить', style: GoogleFonts.inter(color: Color(0xFF0E8A5E), fontWeight: FontWeight.bold)),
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
                              decoration: BoxDecoration(color: const Color(0xFF0E8A5E).withOpacity(0.1), shape: BoxShape.circle),
                              child: const Icon(Icons.inventory_2_outlined, color: Color(0xFF0E8A5E), size: 20),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(service.name, style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600)),
                                  Text(service.category, style: GoogleFonts.inter(fontSize: 12, color: Colors.grey)),
                                ],
                              ),
                            ),
                            Text('${service.price} c.', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
                            const SizedBox(width: 8),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
                              onPressed: () {
                                // Логика удаления
                                final currentCustom = MasterStorage.getServices(widget.master.phone);
                                currentCustom.removeWhere((s) => s.name == service.name);
                                MasterStorage.saveServices(widget.master.phone, currentCustom);
                                setState(() {});
                              },
                            ),
                          ],
                        ),
                      ),
                      if (index != widget.master.services.length - 1)
                        const Divider(height: 1, indent: 70, endIndent: 20, color: Colors.black12),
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
                  await Navigator.push(context, MaterialPageRoute(builder: (context) => AddServiceScreen(phone: widget.master.phone)));
                  setState(() {});
                },
                icon: const Icon(Icons.add),
                label: const Text('Добавить услугу'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF27AE60),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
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
      decoration: BoxDecoration(color: Colors.white.withOpacity(0.1), borderRadius: BorderRadius.circular(16)),
      child: Column(
        children: [
          Text(value, style: GoogleFonts.inter(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 2),
          Text(label, style: GoogleFonts.inter(color: Colors.white70, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(IconData icon, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.black54),
          const SizedBox(width: 8),
          Text(title, style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
        ],
      ),
    );
  }

  Widget _buildEmptyCard(String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24), border: Border.all(color: Colors.black12.withOpacity(0.05))),
      child: Center(child: Text(text, style: GoogleFonts.inter(color: Colors.black38, fontSize: 14))),
    );
  }
}

// --- Add Service Screen ---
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
  final List<String> categories = ['Электрик', 'Сантехник', 'Ремонт', 'Плотник', 'Стройка', 'Авто'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Text('Новая услуга', style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 18)),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildInputSection('НАЗВАНИЕ УСЛУГИ', 'Например, замена розетки', _nameController),
            const SizedBox(height: 24),
            Text('КАТЕГОРИЯ', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey[600], letterSpacing: 1)),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
              child: Wrap(
                spacing: 12,
                runSpacing: 12,
                children: categories.map((cat) => _buildCategoryTag(cat)).toList(),
              ),
            ),
            const SizedBox(height: 24),
            _buildInputSection('ЦЕНА', '600', _priceController, suffix: 'Р', isNumber: true),
            const SizedBox(height: 24),
            _buildInputSection('ОПИСАНИЕ', 'Опишите услугу подробно...', _descController, isMultiline: true),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saveService,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2ECC71),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                  elevation: 0,
                ),
                child: Text('Сохранить услугу', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputSection(String label, String hint, TextEditingController controller, {String? suffix, bool isNumber = false, bool isMultiline = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey[600], letterSpacing: 1)),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
          child: TextField(
            controller: controller,
            maxLines: isMultiline ? 4 : 1,
            keyboardType: isNumber ? TextInputType.number : (isMultiline ? TextInputType.multiline : TextInputType.text),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: GoogleFonts.inter(color: Colors.grey[400]),
              border: InputBorder.none,
              suffixText: suffix,
              suffixStyle: GoogleFonts.inter(color: Colors.grey[600], fontSize: 18),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryTag(String cat) {
    final isSelected = selectedCategory == cat;
    return GestureDetector(
      onTap: () => setState(() => selectedCategory = cat),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF2ECC71) : const Color(0xFFF1F3F4),
          borderRadius: BorderRadius.circular(30),
        ),
        child: Text(
          cat,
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

    Navigator.pop(context);
  }
}
