import 'dart:io';

class AppConstants {
  // Для Android Emulator используется 10.0.2.2
  // Для iOS Simulator или Web используется localhost
  static final String apiBaseUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: Platform.isAndroid 
        ? 'http://10.0.2.2:3000/api' 
        : 'http://localhost:3000/api',
  );

  static const statuses = <String, String>{
    'lead': 'Лид',
    'contact_established': 'Контакт установлен',
    'negotiation': 'Переговоры',
    'contract': 'Договор',
    'customer': 'Клиент',
    'lost': 'Потерян',
  };

  static const sources = <String, String>{
    'website': 'Сайт',
    'recommendation': 'Рекомендация',
    'cold_call': 'Холодный звонок',
    'social_networks': 'Соцсети',
    'other': 'Другое',
  };
}
