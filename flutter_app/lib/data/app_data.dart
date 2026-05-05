import 'dart:html' as html;
import 'dart:convert';

/// Модель услуги мастера
class MasterServiceItem {
  final String name;
  final String category;
  final int price;
  final String description;

  const MasterServiceItem({
    required this.name,
    required this.category,
    required this.price,
    this.description = "",
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'category': category,
    'price': price,
    'description': description,
  };

  factory MasterServiceItem.fromJson(Map<String, dynamic> json) => MasterServiceItem(
    name: json['name'],
    category: json['category'],
    price: json['price'],
    description: json['description'] ?? "",
  );
}

/// Модель мастера
class MasterData {
  final String id;
  final String name;
  final String specialty;
  final String phone;      // номер без +992, например "900123456"
  final String pin;        // 4-значный пин
  final double rating;
  final String city;
  final String experience; // например "5 лет"
  final int price;         // от, в сомони
  final String about;

  const MasterData({
    required this.id,
    required this.name,
    required this.specialty,
    required this.phone,
    required this.pin,
    required this.rating,
    required this.city,
    required this.experience,
    required this.price,
    required this.about,
    required this.services,
  });
  
  final List<MasterServiceItem> services;
}

/// База данных мастеров
const List<MasterData> mastersDatabase = [
  MasterData(
    id: 'm001',
    name: 'Алишер Рахимов',
    specialty: 'Электрик',
    phone: '900111001',
    pin: '1001',
    rating: 4.9,
    city: 'Душанбе',
    experience: '7 лет',
    price: 150,
    about: 'Профессиональный электрик. Монтаж проводки, замена розеток, установка щитков.',
    services: [
      MasterServiceItem(name: 'Замена розетки', category: 'Электрик', price: 600),
      MasterServiceItem(name: 'Установка люстры', category: 'Электрик', price: 1500),
      MasterServiceItem(name: 'Прокладка проводки', category: 'Электрик', price: 350),
    ],
  ),
  MasterData(
    id: 'm002',
    name: 'Бобур Назаров',
    specialty: 'Сантехник',
    phone: '900222002',
    pin: '2002',
    rating: 4.8,
    city: 'Душанбе',
    experience: '5 лет',
    price: 120,
    about: 'Устранение засоров, замена труб, установка смесителей и унитазов.',
    services: [
      MasterServiceItem(name: 'Устранение засора', category: 'Сантехник', price: 120),
      MasterServiceItem(name: 'Замена смесителя', category: 'Сантехник', price: 600),
    ],
  ),
  MasterData(
    id: 'm003',
    name: 'Дилшод Каримов',
    specialty: 'Плотник',
    phone: '900333003',
    pin: '3003',
    rating: 4.7,
    city: 'Душанбе',
    experience: '10 лет',
    price: 200,
    about: 'Изготовление и ремонт мебели, установка дверей и окон.',
    services: [
      MasterServiceItem(name: 'Сборка мебели', category: 'Плотник', price: 800),
      MasterServiceItem(name: 'Ремонт шкафа', category: 'Плотник', price: 400),
    ],
  ),
  MasterData(
    id: 'm004',
    name: 'Фаррух Усманов',
    specialty: 'Кондиционеры',
    phone: '900444004',
    pin: '4004',
    rating: 4.9,
    city: 'Душанбе',
    experience: '6 лет',
    price: 180,
    about: 'Установка, чистка и ремонт кондиционеров всех марок.',
    services: [
      MasterServiceItem(name: 'Чистка кондиционера', category: 'Ремонт', price: 500),
      MasterServiceItem(name: 'Заправка фреоном', category: 'Ремонт', price: 1200),
    ],
  ),
  MasterData(
    id: 'm005',
    name: 'Жамшед Мирзоев',
    specialty: 'Маляр',
    phone: '900555005',
    pin: '5005',
    rating: 4.6,
    city: 'Душанбе',
    experience: '8 лет',
    price: 100,
    about: 'Покраска стен, поклейка обоев, декоративные покрытия.',
    services: [
      MasterServiceItem(name: 'Поклейка обоев', category: 'Ремонт', price: 400),
      MasterServiceItem(name: 'Покраска стен', category: 'Ремонт', price: 200),
    ],
  ),
  MasterData(
    id: 'm006',
    name: 'Сухроб Ибрагимов',
    specialty: 'Ремонт техники',
    phone: '900666006',
    pin: '6006',
    rating: 4.8,
    city: 'Душанбе',
    experience: '4 года',
    price: 130,
    about: 'Ремонт стиральных машин, холодильников и прочей бытовой техники.',
    services: [
      MasterServiceItem(name: 'Ремонт стиралок', category: 'Ремонт', price: 1200),
      MasterServiceItem(name: 'Замена компрессора', category: 'Ремонт', price: 2500),
    ],
  ),
  MasterData(
    id: 'm007',
    name: 'Комил Якубов',
    specialty: 'Сварщик',
    phone: '900777007',
    pin: '7007',
    rating: 4.7,
    city: 'Душанбе',
    experience: '12 лет',
    price: 220,
    about: 'Сварочные работы любой сложности. Ворота, решётки, металлоконструкции.',
    services: [
      MasterServiceItem(name: 'Сварка ворот', category: 'Ремонт', price: 1500),
      MasterServiceItem(name: 'Ремонт петель', category: 'Ремонт', price: 300),
    ],
  ),
  MasterData(
    id: 'm008',
    name: 'Рустам Атоев',
    specialty: 'Плиточник',
    phone: '900888008',
    pin: '8008',
    rating: 4.9,
    city: 'Душанбе',
    experience: '9 лет',
    price: 160,
    about: 'Укладка плитки в ванной, кухне и на улице. Мозаика и декор.',
    services: [
      MasterServiceItem(name: 'Укладка кафеля', category: 'Ремонт', price: 800),
      MasterServiceItem(name: 'Затирка швов', category: 'Ремонт', price: 150),
    ],
  ),
  MasterData(
    id: 'm009',
    name: 'Ойбек Турсунов',
    specialty: 'Грузчик/Переезд',
    phone: '900999009',
    pin: '9009',
    rating: 4.5,
    city: 'Душанбе',
    experience: '3 года',
    price: 80,
    about: 'Квартирные и офисные переезды. Подъём мебели и техники.',
    services: [
      MasterServiceItem(name: 'Грузчики 2 чел', category: 'Авто', price: 150),
      MasterServiceItem(name: 'Спуск мебели', category: 'Авто', price: 100),
    ],
  ),
  MasterData(
    id: 'm010',
    name: 'Манучехр Саидов',
    specialty: 'Уборщик',
    phone: '901010010',
    pin: '1010',
    rating: 4.8,
    city: 'Душанбе',
    experience: '2 года',
    price: 90,
    about: 'Генеральная уборка квартир, офисов и после ремонта.',
    services: [
      MasterServiceItem(name: 'Генеральная уборка', category: 'Ремонт', price: 500),
      MasterServiceItem(name: 'Мытье окон', category: 'Ремонт', price: 200),
    ],
  ),
];

// ============================================================
// Система регистрации пользователей
// Хранит данные в localStorage браузера — сохраняются после обновления.
// ============================================================

class RegisteredUser {
  final String phone;
  final String pin;
  final String name;

  RegisteredUser({
    required this.phone,
    required this.pin,
    required this.name,
  });
}

/// Хранилище зарегистрированных пользователей (localStorage)
class UserStorage {
  // Ключи хранилища:
  // user_<phone>_pin  → пин-код
  // user_<phone>_name → имя

  static String _pinKey(String phone)  => 'user_${phone}_pin';
  static String _nameKey(String phone) => 'user_${phone}_name';

  /// Проверить, зарегистрирован ли номер (localStorage или мастер-база)
  static bool isRegistered(String phone) {
    // Сначала проверяем пользователей в localStorage
    // Если значение по ключу пина не пустое — значит зарегистрирован
    final savedPin = html.window.localStorage[_pinKey(phone)];
    if (savedPin != null && savedPin.isNotEmpty) return true;
    
    // Потом проверяем мастеров
    return findMasterByPhone(phone) != null;
  }

  /// Зарегистрировать нового пользователя.
  /// Возвращает false если номер уже занят.
  static bool register(String phone, String pin, {String name = 'Пользователь'}) {
    if (isRegistered(phone)) return false;
    html.window.localStorage[_pinKey(phone)]  = pin;
    html.window.localStorage[_nameKey(phone)] = name;
    return true;
  }

  /// Проверить пин-код для существующего пользователя или мастера
  static bool checkPin(String phone, String pin) {
    // Проверяем обычных пользователей в localStorage
    final savedPin = html.window.localStorage[_pinKey(phone)];
    if (savedPin != null) return savedPin == pin;

    // Проверяем мастеров
    final master = findMasterByPhone(phone);
    return master != null && master.pin == pin;
  }

  /// Получить пользователя по номеру из localStorage
  static RegisteredUser? getUser(String phone) {
    final pin  = html.window.localStorage[_pinKey(phone)];
    final name = html.window.localStorage[_nameKey(phone)] ?? 'Пользователь';
    if (pin == null) return null;
    return RegisteredUser(phone: phone, pin: pin, name: name);
  }

  /// Найти мастера по номеру телефона
  static MasterData? findMasterByPhone(String phone) {
    try {
      final master = mastersDatabase.firstWhere((m) => m.phone == phone);
      // Смешиваем стандартные услуги с теми, что мастер добавил сам
      final customServices = MasterStorage.getServices(phone);
      if (customServices.isNotEmpty) {
        return MasterData(
          id: master.id,
          name: master.name,
          specialty: master.specialty,
          phone: master.phone,
          pin: master.pin,
          rating: master.rating,
          city: master.city,
          experience: master.experience,
          price: master.price,
          about: master.about,
          services: [...master.services, ...customServices],
        );
      }
      return master;
    } catch (_) {
      return null;
    }
  }
}

/// Хранилище настроек мастеров (услуги и т.д.)
class MasterStorage {
  static String _servicesKey(String phone) => 'master_${phone}_services';

  static List<MasterServiceItem> getServices(String phone) {
    final data = html.window.localStorage[_servicesKey(phone)];
    if (data == null) return [];
    try {
      final List<dynamic> decoded = jsonDecode(data);
      return decoded.map((item) => MasterServiceItem.fromJson(item)).toList();
    } catch (e) {
      return [];
    }
  }

  static void saveServices(String phone, List<MasterServiceItem> services) {
    final data = jsonEncode(services.map((s) => s.toJson()).toList());
    html.window.localStorage[_servicesKey(phone)] = data;
  }
}
