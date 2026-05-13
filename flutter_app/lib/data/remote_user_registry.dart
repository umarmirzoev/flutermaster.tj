import 'dart:convert';

import 'package:http/http.dart' as http;

/// Синхронизация регистраций между телефонами через Supabase (PostgREST).
///
/// Создайте таблицу в Supabase SQL Editor:
/// ```sql
/// create table public.registered_users (
///   phone text primary key,
///   name text not null default 'User',
///   pin text not null,
///   created_at timestamptz default now()
/// );
/// alter table public.registered_users enable row level security;
/// create policy "allow_anon_rw" on public.registered_users for all using (true) with check (true);
/// ```
///
/// Сборка с ключами:
/// `flutter build apk --release --dart-define=SUPABASE_URL=https://xxx.supabase.co --dart-define=SUPABASE_ANON_KEY=eyJ...`
class RemoteUserRegistry {
  RemoteUserRegistry._();

  static const String _url = String.fromEnvironment('SUPABASE_URL', defaultValue: '');
  static const String _anon = String.fromEnvironment('SUPABASE_ANON_KEY', defaultValue: '');

  static bool get isConfigured => _url.trim().isNotEmpty && _anon.trim().isNotEmpty;

  static String get _base => _url.trim().replaceAll(RegExp(r'/+$'), '');

  static Map<String, String> get _postHeaders => {
        'apikey': _anon,
        'Authorization': 'Bearer $_anon',
        'Content-Type': 'application/json',
        'Prefer': 'return=minimal,resolution=merge-duplicates',
      };

  static Future<void> pushUser({
    required String phone,
    required String name,
    required String pin,
  }) async {
    if (!isConfigured) return;
    try {
      final uri = Uri.parse('$_base/rest/v1/registered_users');
      await http
          .post(
            uri,
            headers: _postHeaders,
            body: jsonEncode({
              'phone': phone,
              'name': name,
              'pin': pin,
              'created_at': DateTime.now().toUtc().toIso8601String(),
            }),
          )
          .timeout(const Duration(seconds: 15));
    } catch (_) {}
  }

  /// Вызывается при старте: подтягивает пользователей с других устройств в локальное хранилище.
  static Future<void> syncIntoLocal(
    Future<void> Function({required String phone, required String name, required String pin}) importUser,
  ) async {
    if (!isConfigured) return;
    try {
      final uri = Uri.parse('$_base/rest/v1/registered_users?select=phone,name,pin');
      final res = await http.get(uri, headers: {
        'apikey': _anon,
        'Authorization': 'Bearer $_anon',
      }).timeout(const Duration(seconds: 20));
      if (res.statusCode != 200) return;
      final decoded = jsonDecode(res.body);
      if (decoded is! List) return;
      for (final row in decoded) {
        if (row is! Map<String, dynamic>) continue;
        final phone = row['phone']?.toString() ?? '';
        final name = row['name']?.toString() ?? 'User';
        final pin = row['pin']?.toString() ?? '';
        if (phone.isEmpty || pin.isEmpty) continue;
        await importUser(phone: phone, name: name, pin: pin);
      }
    } catch (_) {}
  }
}
