# CRM Progress Backend

Бэкенд для мобильного CRM-приложения: Node.js + Express + PostgreSQL + JWT.

## Быстрый запуск через Docker

```bash
cp .env.example .env
docker compose up --build
```

Проверка:

```bash
curl http://localhost:3000/health
```

Тестовые пользователи после seed:

- `admin@crm.local` / `password123` — администратор
- `ivanov@crm.local` / `password123` — менеджер
- `petrova@crm.local` / `password123` — менеджер

## Запуск без Docker

```bash
createdb crm_db
psql "postgres://crm_user:crm_password@localhost:5432/crm_db" -f sql/001_init.sql
psql "postgres://crm_user:crm_password@localhost:5432/crm_db" -f sql/002_seed.sql
npm install
npm run dev
```
