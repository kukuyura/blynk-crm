# 01. Основные данные системы

Детализация сущностей Alpha. Полная ER: [13-er-diagram.md](13-er-diagram.md).

## Master (мастер)

Рабочее пространство CRM. Часто частный специалист со смартфона (портрет «Алина»).

| Поле | Обяз. | Заметки |
|---|---|---|
| `id` | да | UUID |
| `user_id` | да | аккаунт |
| `display_name` | да | как видит клиент |
| `slug` | да | персональная ссылка `/m/{slug}` |
| `specialization` | желат. | маникюр, брови, … |
| `bio` | нет | |
| `photo_url` | нет | |
| `location_text` | желат. | адрес / «выезд» — клиенту до записи |
| `timezone` | да | default `Europe/Moscow` |
| `status` | да | `active` / `hidden` |

Связи: owns `services`, `working_hours`, `schedule_exceptions`, `appointments`; tracks `master_clients`.

## Client (клиент)

| Поле | Обяз. | Заметки |
|---|---|---|
| `id` | да | |
| `user_id` | да | |
| `display_name` | да | |
| `phone` | да | связь / напоминания |
| `email` | нет | |

В контексте мастера (`master_clients`): `notes_private`, `first_seen_at`, `last_visit_at`.  
Заметки **не** отдаются ИИ и другим клиентам.

## Service (услуга) и цена

Цена в Alpha — поле услуги (отдельной сущности Price нет).

| Поле | Обяз. | Заметки |
|---|---|---|
| `master_id` | да | услуга принадлежит мастеру |
| `name` | да | |
| `description` | нет | важно для выбора и ИИ |
| `category` | нет | фильтры UI |
| `duration_min` | да | влияет на слоты |
| `price_amount` | да | копейки |
| `price_currency` | да | `RUB` |
| `is_active` | да | false → скрыта из каталога и ИИ |
| `image_url` | нет | |

## Schedule (расписание)

Не храним готовые слоты. Храним правила:

- `working_hours` — шаблон недели  
- `schedule_exceptions` — выходные, кастомные часы, блоки  

Слоты = функция(правила, duration услуги, busy appointments). См. [03](03-slot-availability.md), [14](14-booking-algorithms.md).

## Appointment (запись)

| Поле | Обяз. | Заметки |
|---|---|---|
| `master_id`, `client_id`, `service_id` | да | |
| `starts_at`, `ends_at` | да | ends вычисляется |
| `status` | да | см. ER |
| `source` | да | `ui` / `ai` / `master_manual` |
| `price_snapshot`, `duration_snapshot` | да | фиксация на момент записи |
| `replaces_id` | нет | при переносе |

## Инварианты

1. Услуга всегда принадлежит одному мастеру.  
2. Активные записи одного мастера не пересекаются.  
3. Клиент не видит чужие ПДн.  
4. ИИ читает только активный каталог и API-слоты.  
5. Статус записи одинаков для мастера и клиента.  
