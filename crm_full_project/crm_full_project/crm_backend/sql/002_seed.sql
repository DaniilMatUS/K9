-- Пароль для всех пользователей: password123
INSERT INTO users (email, password_hash, role, full_name)
VALUES
('admin@crm.local', '$2a$12$R9h/cIPz0gi.URNNX3kh2OPST9/PgBkqquzi.Ss7KIUgO2t0jWMUW', 'admin', 'Администратор CRM'),
('ivanov@crm.local', '$2a$12$R9h/cIPz0gi.URNNX3kh2OPST9/PgBkqquzi.Ss7KIUgO2t0jWMUW', 'manager', 'Иванов Иван'),
('petrova@crm.local', '$2a$12$R9h/cIPz0gi.URNNX3kh2OPST9/PgBkqquzi.Ss7KIUgO2t0jWMUW', 'manager', 'Петрова Анна')
ON CONFLICT (email) DO NOTHING;

WITH managers AS (
  SELECT id, email FROM users WHERE email IN ('ivanov@crm.local', 'petrova@crm.local')
)
INSERT INTO clients (full_name, phone, email, source, status, responsible_manager_id, comments, created_at, updated_at, last_status_change_at)
SELECT * FROM (
  SELECT 'Смирнов Алексей' AS full_name, '+79990000001' AS phone, 'smirnov@example.com' AS email, 'website'::client_source AS source, 'customer'::client_status AS status, (SELECT id FROM managers WHERE email='ivanov@crm.local') AS responsible_manager_id, 'Клиент пришёл через сайт' AS comments, NOW() - INTERVAL '25 day' AS created_at, NOW() - INTERVAL '2 day' AS updated_at, NOW() - INTERVAL '2 day' AS last_status_change_at
  UNION ALL SELECT 'Кузнецова Мария', '+79990000002', NULL, 'recommendation', 'negotiation', (SELECT id FROM managers WHERE email='ivanov@crm.local'), 'Нужна повторная встреча', NOW() - INTERVAL '12 day', NOW() - INTERVAL '1 day', NOW() - INTERVAL '4 day'
  UNION ALL SELECT 'Васильев Дмитрий', NULL, 'vasiliev@example.com', 'cold_call', 'lead', (SELECT id FROM managers WHERE email='petrova@crm.local'), 'Первичный лид', NOW() - INTERVAL '3 day', NOW() - INTERVAL '3 day', NOW() - INTERVAL '3 day'
  UNION ALL SELECT 'Орлова Елена', '+79990000004', 'orlova@example.com', 'social_networks', 'contract', (SELECT id FROM managers WHERE email='petrova@crm.local'), 'Договор на согласовании', NOW() - INTERVAL '18 day', NOW() - INTERVAL '5 day', NOW() - INTERVAL '5 day'
  UNION ALL SELECT 'Морозов Сергей', '+79990000005', NULL, 'other', 'lost', (SELECT id FROM managers WHERE email='ivanov@crm.local'), 'Отказался из-за цены', NOW() - INTERVAL '40 day', NOW() - INTERVAL '20 day', NOW() - INTERVAL '20 day'
) seed
WHERE NOT EXISTS (SELECT 1 FROM clients);
