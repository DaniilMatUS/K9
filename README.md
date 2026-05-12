# CRM Mobile App

Flutter-клиент для iOS и Android. Веб и десктоп не используются.

## Создание проекта и запуск

Если у вас ещё нет сгенерированных android/ios папок:

```bash
flutter create crm_mobile_app
```

Затем замените `pubspec.yaml` и папку `lib` файлами из этого архива.

Установите зависимости:

```bash
flutter pub get
```

Запуск на Android Emulator:

```bash
flutter run --dart-define=API_URL=http://10.0.2.2:3000/api
```

Запуск на iOS Simulator:

```bash
flutter run --dart-define=API_URL=http://localhost:3000/api
```

Запуск на реальном телефоне:

```bash
flutter run --dart-define=API_URL=http://IP_ВАШЕГО_КОМПЬЮТЕРА:3000/api
```

Приложение рассчитано только на мобильные платформы Android/iOS.
