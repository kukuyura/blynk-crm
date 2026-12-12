# 13. Структура БД (ER)

СУБД: PostgreSQL. Деньги — целые копейки. Время — `timestamptz`, расчёты в `masters.timezone`.

## ER (логический)

```mermaid
erDiagram
  users ||--o| masters : "may be"
  users ||--o| clients : "may be"
  masters ||--o{ services : owns
  masters ||--o{ working_hours : has
  masters ||--o{ schedule_exceptions : has
  masters ||--o{ appointments : receives
  clients ||--o{ appointments : books
  services ||--o{ appointments : "snapshot from"
  masters ||--o{ master_clients : tracks
  clients ||--o{ master_clients : appears_in
  clients ||--o{ ai_sessions : chats
  appointments ||--o{ notifications : emits

  users {
    uuid id PK
    string phone UK
    string email
    string role
    timestamptz created_at
  }

  masters {
    uuid id PK
    uuid user_id FK
    string display_name
    string slug UK
    string specialization
    text bio
    string photo_url
    string location_text
    string timezone
    string status
  }

  clients {
    uuid id PK
    uuid user_id FK
    string display_name
    string phone
  }

  services {
    uuid id PK
    uuid master_id FK
    string name
    text description
    string category
    int duration_min
    int price_amount
    string price_currency
    bool is_active
    string image_url
  }

  working_hours {
    uuid id PK
    uuid master_id FK
    int weekday
    time start_time
    time end_time
    bool is_day_off
  }

  schedule_exceptions {
    uuid id PK
    uuid master_id FK
    date date
    string type
    time start_time
    time end_time
    string reason
  }

  appointments {
    uuid id PK
    uuid master_id FK
    uuid client_id FK
    uuid service_id FK
    timestamptz starts_at
    timestamptz ends_at
    string status
    string source
    int price_snapshot
    int duration_snapshot
    uuid replaces_id
  }

  master_clients {
    uuid master_id FK
    uuid client_id FK
    text notes_private
    timestamptz first_seen_at
    timestamptz last_visit_at
  }

  ai_sessions {
    uuid id PK
    uuid client_id FK
    uuid master_id FK
    string state
    jsonb draft_slots
  }

  notifications {
    uuid id PK
    uuid appointment_id FK
    string channel
    string type
    string status
  }
```

## Ключевые ограничения

```sql
-- анти-пересечение активных записей одного мастера
EXCLUDE USING gist (
  master_id WITH =,
  tstzrange(starts_at, ends_at, '[)') WITH &&
) WHERE (status IN ('pending', 'confirmed'));

UNIQUE (masters.slug);
CHECK (services.duration_min > 0);
CHECK (services.price_amount >= 0);
CHECK (appointments.ends_at > appointments.starts_at);
```

## Детализация сущностей

### Master
Публичный профиль + `slug` для персональной ссылки `blynk-crm.ru/m/{slug}`.

### Client
Минимум: имя + телефон. Заметки мастера — только в `master_clients.notes_private` (ИИ клиенту не отдаёт).

### Service
Цена — поле услуги (не отдельная таблица в Alpha). Неактивные скрыты из каталога и ИИ.

### Schedule
Слоты **не храним** как строки на год вперёд — вычисляем. Храним правила (`working_hours`, `schedule_exceptions`).

### Appointment
Снимки цены/длительности обязательны. `source ∈ {ui, ai, master_manual}`.  
`replaces_id` — связь при переносе (старая → cancelled/rescheduled).

## Статусы записи

| Статус | Блокирует слот? |
|---|---|
| `pending` | да (Alpha: заявка ждёт approve мастера) |
| `confirmed` | да |
| `completed` | нет (прошлое) |
| `cancelled` | нет |
| `no_show` | нет |
| `rescheduled` | нет (терминальный для старой записи) |

Alpha: клиент создаёт `pending` → мастер approve → `confirmed` (см. [16-mvp-product-decisions.md](16-mvp-product-decisions.md)).
