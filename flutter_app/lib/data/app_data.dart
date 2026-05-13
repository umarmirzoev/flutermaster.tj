import 'storage_helper.dart';
import 'dart:async';
import 'dart:convert';
import 'package:flutter/widgets.dart';
import 'remote_user_registry.dart';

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

  factory MasterServiceItem.fromJson(Map<String, dynamic> json) =>
      MasterServiceItem(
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
  final String phone; // номер без +992, например "900123456"
  final String pin; // 4-значный пин
  final double rating;
  final String city;
  final String experience; // например "5 лет"
  final int price; // от, в сомони
  final String about;
  final String? avatar;
  final List<MasterServiceItem> services;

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
    this.avatar,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'specialty': specialty,
    'phone': phone,
    'pin': pin,
    'rating': rating,
    'avatar': avatar,
    'city': city,
    'experience': experience,
    'price': price,
    'about': about,
    'services': services.map((s) => s.toJson()).toList(),
  };

  factory MasterData.fromJson(Map<String, dynamic> json) => MasterData(
    id: json['id'],
    name: json['name'],
    specialty: json['specialty'],
    phone: json['phone'],
    pin: json['pin'],
    rating: (json['rating'] as num).toDouble(),
    avatar: json['avatar'],
    city: json['city'],
    experience: json['experience'],
    price: json['price'],
    about: json['about'],
    services: (json['services'] as List)
        .map((s) => MasterServiceItem.fromJson(s))
        .toList(),
  );
}

extension MasterDataL10n on MasterData {
  String localizedName(BuildContext context) {
    return switch (Localizations.localeOf(context).languageCode) {
      'en' => switch (id) {
        'm001' => 'Alisher Rakhimov',
        'm002' => 'Bobur Nazarov',
        'm003' => 'Dilshod Karimov',
        'm004' => 'Farrukh Usmanov',
        'm005' => 'Jamshed Mirzoev',
        'm006' => 'Sukhrob Ibragimov',
        'm007' => 'Komil Yakubov',
        'm008' => 'Rustam Atoev',
        'm009' => 'Oybek Tursunov',
        'm010' => 'Manuchehr Saidov',
        _ => name,
      },
      'tg' => switch (id) {
        'm001' => '\u0410\u043b\u0438\u0448\u0435\u0440 \u0420\u0430\u04b3\u0438\u043c\u043e\u0432',
        'm002' => '\u0411\u043e\u0431\u0443\u0440 \u041d\u0430\u0437\u0430\u0440\u043e\u0432',
        'm003' => '\u0414\u0438\u043b\u0448\u043e\u0434 \u041a\u0430\u0440\u0438\u043c\u043e\u0432',
        'm004' => '\u0424\u0430\u0440\u0440\u0443\u0445 \u0423\u0441\u043c\u043e\u043d\u043e\u0432',
        'm005' => '\u04b6\u0430\u043c\u0448\u0435\u0434 \u041c\u0438\u0440\u0437\u043e\u0435\u0432',
        'm006' => '\u0421\u0443\u0445\u0440\u043e\u0431 \u0418\u0431\u0440\u043e\u04b3\u0438\u043c\u043e\u0432',
        'm007' => '\u041a\u043e\u043c\u0438\u043b \u042f\u043a\u0443\u0431\u043e\u0432',
        'm008' => '\u0420\u0443\u0441\u0442\u0430\u043c \u0410\u0442\u043e\u0435\u0432',
        'm009' => '\u041e\u0439\u0431\u0435\u043a \u0422\u0443\u0440\u0441\u0443\u043d\u043e\u0432',
        'm010' => '\u041c\u0430\u043d\u0443\u0447\u0435\u04b3\u0440 \u0421\u0430\u0438\u0434\u043e\u0432',
        _ => name,
      },
      _ => name,
    };
  }

  String localizedInitials(BuildContext context) {
    final parts = localizedName(context).trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}';
    return parts.first[0];
  }
}

/// База данных мастеров
const List<MasterData> mastersDatabase = [
  MasterData(
    id: 'm001',
    name: 'Алишер Рахимов',
    specialty: 'Electrician',
    phone: '900111001',
    pin: '1001',
    rating: 4.9,
    city: 'Dushanbe',
    experience: '7 years',
    price: 150,
    about:
        'Professional electrician. Wiring, outlet replacement, and panel installation.',
    services: [
      MasterServiceItem(
        name: 'Outlet replacement',
        category: 'Electrician',
        price: 600,
      ),
      MasterServiceItem(
        name: 'Chandelier installation',
        category: 'Electrician',
        price: 1500,
      ),
      MasterServiceItem(
        name: 'Wiring installation',
        category: 'Electrician',
        price: 350,
      ),
    ],
  ),
  MasterData(
    id: 'm002',
    name: 'Бобур Назаров',
    specialty: 'Plumber',
    phone: '900222002',
    pin: '2002',
    rating: 4.8,
    city: 'Dushanbe',
    experience: '5 years',
    price: 120,
    about:
        'Drain unclogging, pipe replacement, faucet installation, and toilet setup.',
    services: [
      MasterServiceItem(
        name: 'Drain unclogging',
        category: 'Plumber',
        price: 120,
      ),
      MasterServiceItem(
        name: 'Faucet replacement',
        category: 'Plumber',
        price: 600,
      ),
    ],
  ),
  MasterData(
    id: 'm003',
    name: 'Дилшод Каримов',
    specialty: 'Carpenter',
    phone: '900333003',
    pin: '3003',
    rating: 4.7,
    city: 'Dushanbe',
    experience: '10 years',
    price: 200,
    about: 'Furniture making and repair, plus door and window installation.',
    services: [
      MasterServiceItem(
        name: 'Furniture assembly',
        category: 'Carpenter',
        price: 800,
      ),
      MasterServiceItem(
        name: 'Wardrobe repair',
        category: 'Carpenter',
        price: 400,
      ),
    ],
  ),
  MasterData(
    id: 'm004',
    name: 'Фаррух Усманов',
    specialty: 'Air conditioning',
    phone: '900444004',
    pin: '4004',
    rating: 4.9,
    city: 'Dushanbe',
    experience: '6 years',
    price: 180,
    about:
        'Installation, cleaning, and repair of air conditioners of all brands.',
    services: [
      MasterServiceItem(
        name: 'Air conditioner cleaning',
        category: 'Repair',
        price: 500,
      ),
      MasterServiceItem(
        name: 'Refrigerant refill',
        category: 'Repair',
        price: 1200,
      ),
    ],
  ),
  MasterData(
    id: 'm005',
    name: 'Жамшед Мирзоев',
    specialty: 'Painter',
    phone: '900555005',
    pin: '5005',
    rating: 4.6,
    city: 'Dushanbe',
    experience: '8 years',
    price: 100,
    about: 'Wall painting, wallpaper installation, and decorative finishes.',
    services: [
      MasterServiceItem(
        name: 'Wallpaper installation',
        category: 'Repair',
        price: 400,
      ),
      MasterServiceItem(name: 'Wall painting', category: 'Repair', price: 200),
    ],
  ),
  MasterData(
    id: 'm006',
    name: 'Сухроб Ибрагимов',
    specialty: 'Appliance repair',
    phone: '900666006',
    pin: '6006',
    rating: 4.8,
    city: 'Dushanbe',
    experience: '4 years',
    price: 130,
    about:
        'Repair of washing machines, refrigerators, and other household appliances.',
    services: [
      MasterServiceItem(name: 'Washer repair', category: 'Repair', price: 1200),
      MasterServiceItem(
        name: 'Compressor replacement',
        category: 'Repair',
        price: 2500,
      ),
    ],
  ),
  MasterData(
    id: 'm007',
    name: 'Комил Якубов',
    specialty: 'Welder',
    phone: '900777007',
    pin: '7007',
    rating: 4.7,
    city: 'Dushanbe',
    experience: '12 years',
    price: 220,
    about:
        'Welding jobs of any complexity: gates, grilles, and metal structures.',
    services: [
      MasterServiceItem(name: 'Gate welding', category: 'Repair', price: 1500),
      MasterServiceItem(name: 'Hinge repair', category: 'Repair', price: 300),
    ],
  ),
  MasterData(
    id: 'm008',
    name: 'Рустам Атоев',
    specialty: 'Tiler',
    phone: '900888008',
    pin: '8008',
    rating: 4.9,
    city: 'Dushanbe',
    experience: '9 years',
    price: 160,
    about:
        'Tile installation in bathrooms, kitchens, and outdoor areas. Mosaic and decor work.',
    services: [
      MasterServiceItem(
        name: 'Tile installation',
        category: 'Repair',
        price: 800,
      ),
      MasterServiceItem(
        name: 'Grout finishing',
        category: 'Repair',
        price: 150,
      ),
    ],
  ),
  MasterData(
    id: 'm009',
    name: 'Ойбек Турсунов',
    specialty: 'Moving help',
    phone: '900999009',
    pin: '9009',
    rating: 4.5,
    city: 'Dushanbe',
    experience: '3 years',
    price: 80,
    about:
        'Apartment and office moving services, including furniture and appliance lifting.',
    services: [
      MasterServiceItem(name: 'Two movers', category: 'Auto', price: 150),
      MasterServiceItem(
        name: 'Furniture carrying',
        category: 'Auto',
        price: 100,
      ),
    ],
  ),
  MasterData(
    id: 'm010',
    name: 'Манучехр Саидов',
    specialty: 'Cleaner',
    phone: '901010010',
    pin: '1010',
    rating: 4.8,
    city: 'Dushanbe',
    experience: '2 years',
    price: 90,
    about: 'Deep cleaning for apartments, offices, and post-renovation spaces.',
    services: [
      MasterServiceItem(name: 'Deep cleaning', category: 'Repair', price: 500),
      MasterServiceItem(name: 'Window washing', category: 'Repair', price: 200),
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
  final String role;
  final String regDate;

  RegisteredUser({
    required this.phone,
    required this.pin,
    required this.name,
    this.role = 'user',
    this.regDate = '01.05.2026',
  });
}

/// Хранилище зарегистрированных пользователей (localStorage)
class UserStorage {
  // Ключи хранилища:
  // user_<phone>_pin  → пин-код
  // user_<phone>_name → имя

  static String _pinKey(String phone) => 'user_${phone}_pin';
  static String _nameKey(String phone) => 'user_${phone}_name';

  /// Проверить, зарегистрирован ли номер (localStorage или мастер-база)
  static bool isRegistered(String phone) {
    // Сначала проверяем пользователей в localStorage
    // Если значение по ключу пина не пустое — значит зарегистрирован
    final savedPin = StorageHelper.getString(_pinKey(phone));
    if (savedPin != null && savedPin.isNotEmpty) return true;

    // Потом проверяем мастеров
    return findMasterByPhone(phone) != null;
  }

  /// Зарегистрировать нового пользователя (локально + очередь для админа + опционально облако).
  /// Возвращает false если номер уже занят.
  static Future<bool> register(
    String phone,
    String pin, {
    String name = 'Пользователь',
  }) async {
    if (isRegistered(phone)) return false;
    await StorageHelper.setString(_pinKey(phone), pin);
    await StorageHelper.setString(_nameKey(phone), name);
    await PendingUserStorage.addPending(phone, name, pin);
    unawaited(RemoteUserRegistry.pushUser(phone: phone, name: name, pin: pin));
    return true;
  }

  /// Импорт учётной записи с облака (другой телефон); не перезаписывает уже существующего локально.
  static Future<void> importRemoteUser({
    required String phone,
    required String name,
    required String pin,
  }) async {
    if (phone.isEmpty) return;
    if (isRegistered(phone)) return;
    await StorageHelper.setString(_pinKey(phone), pin);
    await StorageHelper.setString(_nameKey(phone), name);
  }

  /// Удалить локальную регистрацию (например отклонение заявки).
  static Future<void> unregister(String phone) async {
    await StorageHelper.remove(_pinKey(phone));
    await StorageHelper.remove(_nameKey(phone));
  }

  /// Все зарегистрированные номера (обычные пользователи, не мастера из встроенной базы).
  static List<String> allRegisteredUserPhones() {
    final out = <String>{};
    for (final k in StorageHelper.keys) {
      if (k.startsWith('user_') && k.endsWith('_pin')) {
        final phone = k.substring('user_'.length, k.length - '_pin'.length);
        if (phone.isNotEmpty) out.add(phone);
      }
    }
    final list = out.toList()..sort();
    return list;
  }

  /// Проверить пин-код для существующего пользователя или мастера
  static bool checkPin(String phone, String pin) {
    // Проверяем обычных пользователей в localStorage
    final savedPin = StorageHelper.getString(_pinKey(phone));
    if (savedPin != null) return savedPin == pin;

    // Проверяем мастеров
    final master = findMasterByPhone(phone);
    return master != null && master.pin == pin;
  }

  /// Получить пользователя по номеру из localStorage
  static RegisteredUser? getUser(String phone) {
    final pin = StorageHelper.getString(_pinKey(phone));
    final name = StorageHelper.getString(_nameKey(phone)) ?? 'Пользователь';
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
    final data = StorageHelper.getString(_servicesKey(phone));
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
    StorageHelper.setString(_servicesKey(phone), data);
  }

  static const String _mastersKey = 'master_chas_custom_masters';
  static List<MasterData> getCustomMasters() {
    final data = StorageHelper.getString(_mastersKey);
    if (data == null) return [];
    try {
      final List decoded = jsonDecode(data);
      return decoded.map((e) => MasterData.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }

  static void saveCustomMasters(List<MasterData> masters) {
    StorageHelper.setString(
      _mastersKey,
      jsonEncode(masters.map((e) => e.toJson()).toList()),
    );
  }
}

// --- Chat & Messaging ---

class ChatMessageData {
  final String text;
  final String time;
  final bool isMine;

  ChatMessageData({
    required this.text,
    required this.time,
    required this.isMine,
  });

  Map<String, dynamic> toJson() => {
    'text': text,
    'time': time,
    'isMine': isMine,
  };

  factory ChatMessageData.fromJson(Map<String, dynamic> json) =>
      ChatMessageData(
        text: json['text'],
        time: json['time'],
        isMine: json['isMine'],
      );
}

class ChatData {
  final String id;
  final String masterPhone;
  final String masterName;
  final String masterImage;
  final String lastMessage;
  final String time;
  final bool isOnline;
  final bool isPending;
  final String? serviceName;
  final String? servicePrice;
  final String orderStatus;
  final String? clientName;
  final String? clientPhone;
  final String? bookingDate;
  final String? bookingTime;
  final String? bookingAddress;
  final String? rejectReason;
  final List<ChatMessageData> messages;
  final int unreadCountMaster;
  final int unreadCountClient;
  final bool isProductOrder;
  final String? productItems;

  ChatData({
    required this.id,
    required this.masterPhone,
    required this.masterName,
    required this.masterImage,
    required this.lastMessage,
    required this.time,
    this.isOnline = false,
    this.isPending = false,
    this.serviceName,
    this.servicePrice,
    this.orderStatus = 'moderation',
    this.clientName,
    this.clientPhone,
    this.bookingDate,
    this.bookingTime,
    this.bookingAddress,
    this.rejectReason,
    this.messages = const [],
    this.unreadCountMaster = 0,
    this.unreadCountClient = 0,
    this.isProductOrder = false,
    this.productItems,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'masterPhone': masterPhone,
    'masterName': masterName,
    'masterImage': masterImage,
    'lastMessage': lastMessage,
    'time': time,
    'isOnline': isOnline,
    'isPending': isPending,
    'serviceName': serviceName,
    'servicePrice': servicePrice,
    'orderStatus': orderStatus,
    'clientName': clientName,
    'clientPhone': clientPhone,
    'bookingDate': bookingDate,
    'bookingTime': bookingTime,
    'bookingAddress': bookingAddress,
    'rejectReason': rejectReason,
    'messages': messages.map((m) => m.toJson()).toList(),
    'unreadCountMaster': unreadCountMaster,
    'unreadCountClient': unreadCountClient,
    'isProductOrder': isProductOrder,
    'productItems': productItems,
  };

  factory ChatData.fromJson(Map<String, dynamic> json) => ChatData(
    id: json['id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
    masterPhone: json['masterPhone'],
    masterName: json['masterName'],
    masterImage: json['masterImage'],
    lastMessage: json['lastMessage'],
    time: json['time'],
    isOnline: json['isOnline'] ?? false,
    isPending: json['isPending'] ?? false,
    serviceName: json['serviceName'],
    servicePrice: json['servicePrice'],
    orderStatus: json['orderStatus'] ?? 'moderation',
    clientName: json['clientName'],
    clientPhone: json['clientPhone'],
    bookingDate: json['bookingDate'],
    bookingTime: json['bookingTime'],
    bookingAddress: json['bookingAddress'],
    rejectReason: json['rejectReason'],
    messages: json['messages'] != null
        ? (json['messages'] as List)
              .map((m) => ChatMessageData.fromJson(m))
              .toList()
        : const [],
    unreadCountMaster: json['unreadCountMaster'] ?? 0,
    unreadCountClient: json['unreadCountClient'] ?? 0,
    isProductOrder: json['isProductOrder'] ?? false,
    productItems: json['productItems'],
  );

  ChatData copyWith({
    String? id,
    String? masterPhone,
    String? masterName,
    String? masterImage,
    String? lastMessage,
    String? time,
    bool? isOnline,
    bool? isPending,
    String? serviceName,
    String? servicePrice,
    String? orderStatus,
    String? clientName,
    String? clientPhone,
    String? bookingDate,
    String? bookingTime,
    String? bookingAddress,
    String? rejectReason,
    List<ChatMessageData>? messages,
    int? unreadCountMaster,
    int? unreadCountClient,
    bool? isProductOrder,
    String? productItems,
  }) {
    return ChatData(
      id: id ?? this.id,
      masterPhone: masterPhone ?? this.masterPhone,
      masterName: masterName ?? this.masterName,
      masterImage: masterImage ?? this.masterImage,
      lastMessage: lastMessage ?? this.lastMessage,
      time: time ?? this.time,
      isOnline: isOnline ?? this.isOnline,
      isPending: isPending ?? this.isPending,
      serviceName: serviceName ?? this.serviceName,
      servicePrice: servicePrice ?? this.servicePrice,
      orderStatus: orderStatus ?? this.orderStatus,
      clientName: clientName ?? this.clientName,
      clientPhone: clientPhone ?? this.clientPhone,
      bookingDate: bookingDate ?? this.bookingDate,
      bookingTime: bookingTime ?? this.bookingTime,
      bookingAddress: bookingAddress ?? this.bookingAddress,
      rejectReason: rejectReason ?? this.rejectReason,
      messages: messages ?? this.messages,
      unreadCountMaster: unreadCountMaster ?? this.unreadCountMaster,
      unreadCountClient: unreadCountClient ?? this.unreadCountClient,
      isProductOrder: isProductOrder ?? this.isProductOrder,
      productItems: productItems ?? this.productItems,
    );
  }
}

class ChatStorage {
  static const String _key = 'master_chas_user_chats';
  static final ValueNotifier<int> notifier = ValueNotifier(0);

  static void _notify() => notifier.value++;

  static List<ChatData> getChats() {
    final data = StorageHelper.getString(_key);
    if (data == null) return [];
    try {
      final List<dynamic> decoded = jsonDecode(data);
      return decoded.map((item) => ChatData.fromJson(item)).toList();
    } catch (e) {
      return [];
    }
  }

  static void saveChats(List<ChatData> chats) {
    StorageHelper.setString(
      _key,
      jsonEncode(chats.map((e) => e.toJson()).toList()),
    );
    _notify();
  }

  static void addChat(ChatData chat) {
    final list = getChats();
    list.removeWhere((c) => c.id == chat.id);
    list.insert(0, chat);
    saveChats(list);
  }

  static void updateChat(ChatData updatedChat) {
    final list = getChats();
    final index = list.indexWhere((c) => c.id == updatedChat.id);
    if (index != -1) {
      list[index] = updatedChat;
      saveChats(list);
    }
  }
}

// --- Notifications ---

class SystemNotification {
  final String id;
  final String title;
  final String body;
  final DateTime date;
  bool isRead;

  SystemNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.date,
    this.isRead = false,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'body': body,
    'date': date.toIso8601String(),
    'isRead': isRead,
  };

  factory SystemNotification.fromJson(Map<String, dynamic> json) =>
      SystemNotification(
        id: json['id'],
        title: json['title'],
        body: json['body'],
        date: DateTime.parse(json['date']),
        isRead: json['isRead'] ?? false,
      );
}

class NotificationStorage {
  static const String _key = 'master_chas_system_notifications';

  static List<SystemNotification> getNotifications() {
    final data = StorageHelper.getString(_key);
    if (data == null) return [];
    try {
      final List<dynamic> decoded = jsonDecode(data);
      return decoded.map((item) => SystemNotification.fromJson(item)).toList();
    } catch (e) {
      return [];
    }
  }

  static void saveNotifications(List<SystemNotification> notifications) {
    StorageHelper.setString(
      _key,
      jsonEncode(notifications.map((e) => e.toJson()).toList()),
    );
  }

  static void addNotification(String title, String body) {
    final list = getNotifications();
    list.insert(
      0,
      SystemNotification(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: title,
        body: body,
        date: DateTime.now(),
      ),
    );
    saveNotifications(list);
  }

  static void addMasterSms(String masterName) {
    addNotification(
      'SMS мастеру',
      'Вы одобрили мастера $masterName. Он получил уведомление.',
    );
  }
}

// --- Admin & Platform Settings ---

class PlatformSettings {
  int platformCommission;
  bool maintenanceMode;
  String version;
  int minWithdrawal;
  bool openRegistration;
  bool masterModeration;
  bool reviewPreModeration;
  bool promoCodesActive;

  PlatformSettings({
    this.platformCommission = 15,
    this.maintenanceMode = false,
    this.version = '1.0.4',
    this.minWithdrawal = 1000,
    this.openRegistration = true,
    this.masterModeration = true,
    this.reviewPreModeration = true,
    this.promoCodesActive = true,
  });

  Map<String, dynamic> toJson() => {
    'platformCommission': platformCommission,
    'maintenanceMode': maintenanceMode,
    'version': version,
    'minWithdrawal': minWithdrawal,
    'openRegistration': openRegistration,
    'masterModeration': masterModeration,
    'reviewPreModeration': reviewPreModeration,
    'promoCodesActive': promoCodesActive,
  };

  factory PlatformSettings.fromJson(Map<String, dynamic> json) =>
      PlatformSettings(
        platformCommission: json['platformCommission'] ?? 15,
        maintenanceMode: json['maintenanceMode'] ?? false,
        version: json['version'] ?? '1.0.4',
        minWithdrawal: json['minWithdrawal'] ?? 1000,
        openRegistration: json['openRegistration'] ?? true,
        masterModeration: json['masterModeration'] ?? true,
        reviewPreModeration: json['reviewPreModeration'] ?? true,
        promoCodesActive: json['promoCodesActive'] ?? true,
      );
}

class SettingsStorage {
  static const String _key = 'master_chas_platform_settings';
  static PlatformSettings getSettings() {
    final data = StorageHelper.getString(_key);
    if (data == null) return PlatformSettings();
    try {
      return PlatformSettings.fromJson(jsonDecode(data));
    } catch (e) {
      return PlatformSettings();
    }
  }

  static void saveSettings(PlatformSettings settings) {
    StorageHelper.setString(_key, jsonEncode(settings.toJson()));
  }
}

class AuditLogData {
  final String id;
  final String action;
  final String adminName;
  final String type;
  final DateTime date;

  AuditLogData({
    required this.id,
    required this.action,
    required this.adminName,
    required this.type,
    required this.date,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'action': action,
    'adminName': adminName,
    'type': type,
    'date': date.toIso8601String(),
  };

  factory AuditLogData.fromJson(Map<String, dynamic> json) => AuditLogData(
    id: json['id'],
    action: json['action'],
    adminName: json['adminName'],
    type: json['type'] ?? 'info',
    date: DateTime.parse(json['date']),
  );
}

class AuditLogStorage {
  static const String _key = 'master_chas_audit_logs';
  static List<AuditLogData> getLogs() {
    final data = StorageHelper.getString(_key);
    if (data == null) return [];
    try {
      final List decoded = jsonDecode(data);
      return decoded.map((e) => AuditLogData.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }

  static void addLog(String action, String adminName, {String type = 'info'}) {
    final list = getLogs();
    list.insert(
      0,
      AuditLogData(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        action: action,
        adminName: adminName,
        type: type,
        date: DateTime.now(),
      ),
    );
    StorageHelper.setString(
      _key,
      jsonEncode(list.map((e) => e.toJson()).toList()),
    );
  }
}

class PendingUserStorage {
  static const String _key = 'master_chas_pending_users';

  static List<RegisteredUser> getPendingUsers() {
    final data = StorageHelper.getString(_key);
    if (data == null) return [];
    try {
      final List decoded = jsonDecode(data);
      return decoded.map((e) {
        final m = Map<String, dynamic>.from(e as Map);
        return RegisteredUser(
          phone: m['phone']?.toString() ?? '',
          pin: m['pin']?.toString() ?? '',
          name: m['name']?.toString() ?? 'Пользователь',
          role: m['role']?.toString() ?? 'user',
          regDate: m['regDate']?.toString() ?? '01.05.2026',
        );
      }).toList();
    } catch (e) {
      return [];
    }
  }

  static Future<void> addPending(String phone, String name, String pin) async {
    final list = getPendingUsers();
    if (list.any((u) => u.phone == phone)) return;
    final now = DateTime.now();
    final regDate =
        '${now.day.toString().padLeft(2, '0')}.${now.month.toString().padLeft(2, '0')}.${now.year}';
    list.add(
      RegisteredUser(
        phone: phone,
        pin: pin,
        name: name,
        role: 'user',
        regDate: regDate,
      ),
    );
    await _persist(list);
  }

  static Future<void> _persist(List<RegisteredUser> list) async {
    await StorageHelper.setString(
      _key,
      jsonEncode(
        list
            .map(
              (u) => {
                'phone': u.phone,
                'name': u.name,
                'pin': u.pin,
                'role': u.role,
                'regDate': u.regDate,
              },
            )
            .toList(),
      ),
    );
  }

  static Future<void> removeUser(String phone) async {
    final list = getPendingUsers();
    list.removeWhere((u) => u.phone == phone);
    await _persist(list);
  }
}

// --- Reviews & Broadcasts ---

enum ReviewStatus { pending, published, rejected }

class ReviewData {
  final String id;
  final String authorName;
  final String masterName;
  final String comment;
  final double rating;
  final DateTime date;
  ReviewStatus status;

  ReviewData({
    required this.id,
    required this.authorName,
    required this.masterName,
    required this.comment,
    required this.rating,
    required this.date,
    this.status = ReviewStatus.pending,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'authorName': authorName,
    'masterName': masterName,
    'comment': comment,
    'rating': rating,
    'date': date.toIso8601String(),
    'status': status.index,
  };

  factory ReviewData.fromJson(Map<String, dynamic> json) => ReviewData(
    id: json['id'],
    authorName: json['authorName'],
    masterName: json['masterName'],
    comment: json['comment'] ?? '',
    rating: (json['rating'] as num).toDouble(),
    date: DateTime.parse(json['date']),
    status: ReviewStatus.values[json['status'] ?? 0],
  );
}

class ReviewStorage {
  static const String _key = 'master_chas_reviews';
  static List<ReviewData> getReviews() {
    final data = StorageHelper.getString(_key);
    if (data == null) return [];
    try {
      final List decoded = jsonDecode(data);
      return decoded.map((e) => ReviewData.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }

  static void saveReviews(List<ReviewData> reviews) {
    StorageHelper.setString(
      _key,
      jsonEncode(reviews.map((e) => e.toJson()).toList()),
    );
  }
}

class BroadcastData {
  final String id;
  final String title;
  final String text;
  final String audience;
  final String channel;
  final DateTime date;
  final int recipientsCount;

  BroadcastData({
    required this.id,
    required this.title,
    required this.text,
    required this.audience,
    required this.channel,
    required this.date,
    required this.recipientsCount,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'text': text,
    'audience': audience,
    'channel': channel,
    'date': date.toIso8601String(),
    'recipientsCount': recipientsCount,
  };

  factory BroadcastData.fromJson(Map<String, dynamic> json) => BroadcastData(
    id: json['id'],
    title: json['title'],
    text: json['text'] ?? '',
    audience: json['audience'] ?? 'Все',
    channel: json['channel'] ?? 'SMS',
    date: DateTime.parse(json['date']),
    recipientsCount: json['recipientsCount'] ?? 0,
  );
}

class BroadcastStorage {
  static const String _key = 'master_chas_broadcasts';
  static List<BroadcastData> getBroadcasts() {
    final data = StorageHelper.getString(_key);
    if (data == null) return [];
    try {
      final List decoded = jsonDecode(data);
      return decoded.map((e) => BroadcastData.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }

  static void saveBroadcasts(List<BroadcastData> broadcasts) {
    StorageHelper.setString(
      _key,
      jsonEncode(broadcasts.map((e) => e.toJson()).toList()),
    );
  }
}

// --- Promotions & Campaigns ---

class PromoCodeData {
  final String id;
  final String code;
  final int discountPercent;
  final int used;
  final int limit;
  final DateTime expiryDate;
  final String? campaign;
  final bool isActive;

  PromoCodeData({
    String? id,
    required this.code,
    required this.discountPercent,
    this.used = 0,
    required this.limit,
    required this.expiryDate,
    this.campaign,
    this.isActive = true,
  }) : id = (id == null || id.isEmpty)
           ? DateTime.now().millisecondsSinceEpoch.toString()
           : id;

  Map<String, dynamic> toJson() => {
    'id': id,
    'code': code,
    'discountPercent': discountPercent,
    'used': used,
    'limit': limit,
    'expiryDate': expiryDate.toIso8601String(),
    'campaign': campaign,
    'isActive': isActive,
  };

  factory PromoCodeData.fromJson(Map<String, dynamic> json) => PromoCodeData(
    id: json['id'],
    code: json['code'],
    discountPercent: json['discountPercent'],
    used: json['used'] ?? 0,
    limit: json['limit'],
    expiryDate: DateTime.parse(json['expiryDate']),
    campaign: json['campaign'],
    isActive: json['isActive'] ?? true,
  );
}

class CampaignData {
  final String id;
  final String name;
  final String description;
  final DateTime startDate;
  final int durationDays;
  final int discountPercent;
  final String audience;
  final bool isRunning;

  CampaignData({
    required this.id,
    required this.name,
    required this.description,
    required this.startDate,
    required this.durationDays,
    required this.discountPercent,
    required this.audience,
    this.isRunning = true,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'description': description,
    'startDate': startDate.toIso8601String(),
    'durationDays': durationDays,
    'discountPercent': discountPercent,
    'audience': audience,
    'isRunning': isRunning,
  };

  factory CampaignData.fromJson(Map<String, dynamic> json) => CampaignData(
    id: json['id'],
    name: json['name'],
    description: json['description'],
    startDate: DateTime.parse(json['startDate']),
    durationDays: json['durationDays'] ?? 30,
    discountPercent: json['discountPercent'] ?? 10,
    audience: json['audience'] ?? 'Все',
    isRunning: json['isRunning'] ?? true,
  );
}

class PromoStorage {
  static const String _promoKey = 'master_chas_promos';
  static const String _campKey = 'master_chas_campaigns';

  static List<PromoCodeData> getPromos() {
    final data = StorageHelper.getString(_promoKey);
    if (data == null) return [];
    try {
      final List decoded = jsonDecode(data);
      return decoded.map((e) => PromoCodeData.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }

  static void savePromos(List<PromoCodeData> promos) {
    StorageHelper.setString(
      _promoKey,
      jsonEncode(promos.map((e) => e.toJson()).toList()),
    );
  }

  static List<CampaignData> getCampaigns() {
    final data = StorageHelper.getString(_campKey);
    if (data == null) return [];
    try {
      final List decoded = jsonDecode(data);
      return decoded.map((e) => CampaignData.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }

  static void saveCampaigns(List<CampaignData> campaigns) {
    StorageHelper.setString(
      _campKey,
      jsonEncode(campaigns.map((e) => e.toJson()).toList()),
    );
  }
}

// --- Warehouse / Inventory ---

class ProductData {
  final String id;
  final String name;
  final int stock;
  final int price;
  final String category;
  final String brand;
  final String description;
  final String imageUrl;
  final bool isDiscounted;
  final int? discountPrice;

  ProductData({
    required this.id,
    required this.name,
    required this.stock,
    required this.price,
    required this.category,
    this.brand = "",
    this.description = "",
    this.imageUrl = "",
    this.isDiscounted = false,
    this.discountPrice,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'stock': stock,
    'price': price,
    'category': category,
    'brand': brand,
    'description': description,
    'imageUrl': imageUrl,
    'isDiscounted': isDiscounted,
    'discountPrice': discountPrice,
  };

  factory ProductData.fromJson(Map<String, dynamic> json) => ProductData(
    id: json['id'],
    name: json['name'],
    stock: json['stock'],
    price: (json['price'] as num).toInt(),
    category: json['category'],
    brand: json['brand'] ?? "",
    description: json['description'] ?? "",
    imageUrl: json['imageUrl'] ?? "",
    isDiscounted: json['isDiscounted'] ?? false,
    discountPrice: json['discountPrice'] != null
        ? (json['discountPrice'] as num).toInt()
        : null,
  );
}

class ProductStorage {
  static const String _key = 'master_chas_products';
  static List<ProductData> getProducts() {
    final data = StorageHelper.getString(_key);
    if (data == null) {
      // Возвращаем товары по запросу пользователя
      return [
        ProductData(
          id: 'p1',
          name: 'BERALI drill driver',
          stock: 12,
          price: 5990,
          category: 'Power tools',
          brand: 'BERALI',
          description: 'Powerful drill driver for everyday repair tasks.',
          imageUrl:
              'https://ir.ozone.ru/s3/multimedia-1-d/wc1000/10025324581.jpg',
        ),
        ProductData(
          id: 'p2',
          name: 'Carpenter hammer',
          stock: 30,
          price: 590,
          category: 'Hand tools',
          brand: 'Standard',
          description: 'Comfortable carpenter hammer with a rubberized grip.',
          imageUrl:
              'https://ir.ozone.ru/s3/multimedia-1-v/wc1000/7579604191.jpg',
        ),
        ProductData(
          id: 'p3',
          name: 'Tool box',
          stock: 15,
          price: 2580,
          category: 'Hand tools',
          brand: 'ToolBox Pro',
          description: 'Spacious tool box for organized storage.',
          imageUrl:
              'https://ir.ozone.ru/s3/multimedia-1-d/wc1000/9381265213.jpg',
        ),
        ProductData(
          id: 'p4',
          name: 'Adjustable wrench',
          stock: 20,
          price: 790,
          category: 'Hand tools',
          brand: 'Master',
          description: 'Reliable adjustable wrench for daily use.',
          imageUrl:
              'https://ir.ozone.ru/s3/multimedia-1-k/wc1000/8014044728.jpg',
        ),
      ];
    }
    try {
      final List decoded = jsonDecode(data);
      return decoded.map((e) => ProductData.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }

  static void saveProducts(List<ProductData> products) {
    StorageHelper.setString(
      _key,
      jsonEncode(products.map((e) => e.toJson()).toList()),
    );
  }
}
