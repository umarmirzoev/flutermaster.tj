// ============================================================
// lib/data/users_db.dart
// База данных зарегистрированных пользователей (обновляется ИИ)
// ============================================================

class UserEntry {
  final String phone;
  final String pin;
  final String name;

  const UserEntry({
    required this.phone,
    required this.pin,
    this.name = 'Пользователь',
  });
}

/// Список всех зарегистрированных пользователей
final List<UserEntry> registeredUsersDatabase = [
  // Сюда я буду добавлять новых пользователей автоматически
];
