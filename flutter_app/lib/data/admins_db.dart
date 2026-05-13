import 'dart:convert';
import 'storage_helper.dart';

class AdminEntry {
  final String id;
  final String name;
  final String login;    
  final String password;
  final String pin;      
  final String role;     
  final String phone;
  final List<String> permissions;

  AdminEntry({
    required this.id,
    required this.name,
    required this.login,
    required this.password,
    required this.pin,
    required this.role,
    required this.phone,
    required this.permissions,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'login': login,
    'password': password,
    'pin': pin,
    'role': role,
    'phone': phone,
    'permissions': permissions,
  };

  factory AdminEntry.fromJson(Map<String, dynamic> json) => AdminEntry(
    id: json['id'],
    name: json['name'],
    login: json['login'],
    password: json['password'],
    pin: json['pin'],
    role: json['role'],
    phone: json['phone'] ?? json['login'],
    permissions: List<String>.from(json['permissions'] ?? []),
  );
}

class AdminStorage {
  static const String _key = 'master_chas_admins_v3';

  static List<AdminEntry> getAdmins() {
    final data = StorageHelper.getString(_key);
    if (data == null) {
      return [
        AdminEntry(
          id: 'adm001',
          name: 'Джамшед Олимов',
          login: '999111222',
          password: '123',
          pin: '1122',
          role: 'admin',
          phone: '+992 999 111 222',
          permissions: ['Заказы', 'Мастера'],
        ),
        AdminEntry(
          id: 'adm002',
          name: 'Нигора Саидова',
          login: '999333444',
          password: '456',
          pin: '3344',
          role: 'admin',
          phone: '+992 999 333 444',
          permissions: ['Финансы', 'Поддержка'],
        ),
        AdminEntry(
          id: 'super001',
          name: 'Умар Мирзоев (Super)',
          login: '000000000',
          password: '789',
          pin: '0000',
          role: 'super_admin',
          phone: '+992 000 000 000',
          permissions: ['Заказы', 'Мастера', 'Финансы', 'Поддержка', 'Магазин'],
        ),
      ];
    }
    try {
      final List<dynamic> decoded = jsonDecode(data);
      return decoded.map((item) => AdminEntry.fromJson(item)).toList();
    } catch (e) {
      return [];
    }
  }

  static void saveAdmins(List<AdminEntry> admins) {
    StorageHelper.setString(_key, jsonEncode(admins.map((e) => e.toJson()).toList()));
  }

  static AdminEntry? findByLogin(String login) {
    final admins = getAdmins();
    try {
      return admins.firstWhere((a) => a.login == login);
    } catch (_) {
      return null;
    }
  }

  static bool checkPin(String login, String pin) {
    final admin = findByLogin(login);
    return admin != null && admin.pin == pin;
  }
}
