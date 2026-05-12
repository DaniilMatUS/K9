# Мобильное CRM-приложение для управления клиентской базой и отчётов

## 1. Архитектура и схема взаимодействия

Приложение состоит из мобильного Flutter-клиента, REST API на Node.js/Express и базы данных PostgreSQL. Flutter-приложение устанавливается и запускается только на мобильных устройствах Android/iOS. Клиент отправляет HTTP-запросы к API, API проверяет JWT-токен, применяет ограничения по ролям и выполняет параметризованные SQL-запросы к PostgreSQL. Менеджер видит собственных клиентов и отчёты, администратор видит всех менеджеров и общую аналитику.

```mermaid
flowchart LR
    A[Flutter Mobile App\nAndroid / iOS] -->|REST JSON + JWT| B[Node.js + Express API]
    B --> C[Auth Middleware\nJWT validation]
    C --> D[Role Middleware\nmanager / admin]
    D --> E[Controllers\nauth / clients / reports]
    E --> F[Services\nbusiness logic]
    F -->|Parameterized SQL| G[(PostgreSQL)]
    G --> F --> E --> B --> A
```

## 2. ER-диаграмма БД

```mermaid
erDiagram
    users ||--o{ clients : responsible_for
    users ||--o{ status_history : changes
    clients ||--o{ status_history : has

    users {
        uuid id PK
        varchar email UK
        text password_hash
        user_role role
        varchar full_name
        timestamptz created_at
    }

    clients {
        uuid id PK
        varchar full_name
        varchar phone
        varchar email
        client_source source
        client_status status
        uuid responsible_manager_id FK
        text comments
        timestamptz created_at
        timestamptz updated_at
        timestamptz last_status_change_at
        boolean is_archived
    }

    status_history {
        uuid id PK
        uuid client_id FK
        client_status old_status
        client_status new_status
        uuid changed_by FK
        timestamptz changed_at
    }
```

## 3. API-эндпоинты

Базовый адрес: `/api`. Для всех защищённых запросов нужен заголовок `Authorization: Bearer <token>`.

### Auth

| Метод | Путь | Тело | Ответ | Авторизация |
|---|---|---|---|---|
| POST | `/auth/register` | `{ "email": "user@mail.ru", "password": "123456", "fullName": "Иванов Иван", "role": "manager" }` | `{ "user": {...}, "token": "..." }` | Нет |
| POST | `/auth/login` | `{ "email": "user@mail.ru", "password": "123456" }` | `{ "user": {...}, "token": "..." }` | Нет |
| GET | `/auth/me` | — | `{ "user": {...} }` | Да |

### Users

| Метод | Путь | Тело | Ответ | Авторизация |
|---|---|---|---|---|
| GET | `/users/managers` | — | `{ "data": [менеджеры] }` | Только admin |

### Clients

| Метод | Путь | Тело / Query | Ответ | Авторизация |
|---|---|---|---|---|
| GET | `/clients?search=&status=&source=&managerId=` | Query-фильтры | `{ "data": [клиенты] }` | Да |
| POST | `/clients` | `{ "fullName", "phone", "email", "source", "status", "comments", "responsibleManagerId" }` | `{ "data": клиент }` | Да |
| GET | `/clients/:id` | — | `{ "data": клиент }` | Да |
| PUT | `/clients/:id` | Поля клиента | `{ "data": клиент }` | Да |
| DELETE | `/clients/:id` | — | `204 No Content` | Да |
| GET | `/clients/:id/history` | — | `{ "data": [история] }` | Да |

### Reports

| Метод | Путь | Query | Ответ | Авторизация |
|---|---|---|---|---|
| GET | `/reports/dashboard` | — | `{ newToday, activeDeals, monthConversion }` | Да |
| GET | `/reports/funnel` | `from`, `to`, `managerId` | Конверсия по этапам | Да |
| GET | `/reports/manager-progress` | `from`, `to`, `managerId` | Прогресс менеджеров | Да |
| GET | `/reports/sources` | `from`, `to`, `managerId` | Эффективность источников | Да |
| GET | `/reports/dynamics` | `from`, `to`, `groupBy=day/week` | Динамика клиентов | Да |
| GET | `/reports/export` | `type=funnel/managerProgress/sources/dynamics`, `format=csv/xlsx/pdf`, `from`, `to` | Файл | Да |

## 4. Структура бэкенда

```text
crm_backend/
  package.json
  .env.example
  .env
  Dockerfile
  docker-compose.yml
  sql/
    001_init.sql
    002_seed.sql
  src/
    app.js
    server.js
    config/db.js
    controllers/auth.controller.js
    controllers/clients.controller.js
    controllers/reports.controller.js
    controllers/users.controller.js
    middleware/auth.middleware.js
    middleware/role.middleware.js
    routes/auth.routes.js
    routes/clients.routes.js
    routes/reports.routes.js
    routes/users.routes.js
    services/auth.service.js
    services/client.service.js
    services/report.service.js
    services/export.service.js
    utils/appError.js
    utils/constants.js
```

## 5. Структура Flutter

```text
crm_mobile_app/
  pubspec.yaml
  lib/
    main.dart
    models/user.dart
    models/client.dart
    models/reports.dart
    services/api_service.dart
    services/auth_service.dart
    services/client_service.dart
    services/report_service.dart
    providers/auth_provider.dart
    providers/client_provider.dart
    providers/report_provider.dart
    screens/auth/login_screen.dart
    screens/auth/register_screen.dart
    screens/main_shell.dart
    screens/dashboard/dashboard_screen.dart
    screens/clients/clients_list_screen.dart
    screens/clients/client_form_screen.dart
    screens/clients/client_detail_screen.dart
    screens/reports/reports_screen.dart
    screens/profile/profile_screen.dart
    widgets/status_chip.dart
    utils/app_constants.dart
```

## 6. Алгоритмы в текстовом виде

### Алгоритм расчёта конверсии по этапам

```text
Начало
1. Пользователь выбирает период отчёта.
2. Flutter отправляет GET /api/reports/funnel?from=...&to=...
3. API проверяет JWT-токен.
4. API определяет роль пользователя:
   4.1. Если manager — добавляет фильтр responsible_manager_id = id пользователя.
   4.2. Если admin — показывает всех или фильтрует по managerId.
5. SQL выбирает всех неархивных клиентов за период.
6. SQL группирует клиентов по status.
7. API считает total = общее количество клиентов за период.
8. API считает customers = количество клиентов со status = customer.
9. API считает conversion = customers / total * 100.
10. API возвращает stages + leadToCustomerConversion.
11. Flutter отображает отчёт.
Конец
```

### Алгоритм изменения статуса клиента с историей

```text
Начало
1. Пользователь открывает форму клиента.
2. Пользователь выбирает новый статус.
3. Flutter отправляет PUT /api/clients/:id.
4. API проверяет JWT-токен и права доступа к клиенту.
5. API получает текущий статус клиента из БД.
6. API сравнивает old_status и new_status.
7. Если статус изменился:
   7.1. В таблице clients обновляется status.
   7.2. Обновляется last_status_change_at = NOW().
   7.3. В status_history добавляется запись old_status, new_status, changed_by, changed_at.
8. Если статус не изменился:
   8.1. Обновляются только обычные поля клиента.
9. API возвращает обновлённого клиента.
10. Flutter обновляет список и детали клиента.
Конец
```

## 7. Инструкция по запуску

### PostgreSQL + Node.js через Docker

```bash
cd crm_backend
cp .env.example .env
docker compose up --build
```

API будет доступен по адресу:

```text
http://localhost:3000
```

Проверка:

```bash
curl http://localhost:3000/health
```

### Node.js без Docker

```bash
cd crm_backend
npm install
createdb crm_db
psql "postgres://crm_user:crm_password@localhost:5432/crm_db" -f sql/001_init.sql
psql "postgres://crm_user:crm_password@localhost:5432/crm_db" -f sql/002_seed.sql
npm run dev
```

### Flutter Android/iOS

Создайте Flutter-проект, если нужны системные папки `android/` и `ios`:

```bash
flutter create crm_mobile_app
```

Замените `pubspec.yaml` и папку `lib/` файлами из архива. Затем:

```bash
cd crm_mobile_app
flutter pub get
```

Android Emulator:

```bash
flutter run --dart-define=API_URL=http://10.0.2.2:3000/api
```

iOS Simulator:

```bash
flutter run --dart-define=API_URL=http://localhost:3000/api
```

Реальный Android/iPhone в одной сети с компьютером:

```bash
flutter run --dart-define=API_URL=http://IP_КОМПЬЮТЕРА:3000/api
```

Тестовый вход:

```text
admin@crm.local / password123
ivanov@crm.local / password123
petrova@crm.local / password123
```
