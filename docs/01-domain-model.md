# 01. Основные данные системы

Сущности альфы. Поля помечены: **обязательное** / опциональное / вычисляемое.

## Master (мастер)

| Поле | Тип | Примечание |
|---|---|---|
| `id` | UUID | **обязательное** |
| `user_id` | UUID | связь с аккаунтом |
| `display_name` | string | **обязательное** |
| `specialization` | string[] | маникюр, брови, … |
| `bio` | text | опционально |
| `photo_url` | string | опционально |
| `location_text` | string | адрес / «выезд» |
| `timezone` | string | по умолчанию `Europe/Moscow` |
| `status` | enum | `active` / `hidden` |

## Client (клиент)

| Поле | Тип | Примечание |
|---|---|---|
| `id` | UUID | **обязательное** |
| `user_id` | UUID | связь с аккаунтом |
| `display_name` | string | **обязательное** |
| `phone` | string | **обязательное** для связи |
| `email` | string | опционально |
| `notes_private` | text | только для мастера; не отдаём ИИ клиенту |

Связь мастер↔клиент появляется при первой записи (`MasterClient` с `first_seen_at`, `last_visit_at`).

## Service (услуга)

| Поле | Тип | Примечание |
|---|---|---|
| `id` | UUID | **обязательное** |
| `master_id` | UUID | **обязательное** — услуга принадлежит мастеру |
| `name` | string | **обязательное** |
| `description` | text | опционально |
| `category` | string | бьюти / массаж / … |
| `duration_min` | int | **обязательное**, шаг 5–15 мин |
| `price_amount` | int | **обязательное**, в копейках |
| `price_currency` | string | `RUB` |
| `is_active` | bool | скрытые услуги не в каталоге и не в ИИ |
| `image_url` | string | опционально |

Цена не отдельная сущность в альфе: она поле услуги. История цен — позже.

## Schedule (расписание)

Два уровня:

### WorkingHours (шаблон недели)

| Поле | Тип | Примечание |
|---|---|---|
| `master_id` | UUID | **обязательное** |
| `weekday` | 0–6 | **обязательное** |
| `start_time` | time | например `10:00` |
| `end_time` | time | например `19:00` |
| `is_day_off` | bool | |

### ScheduleException (исключения)

| Поле | Тип | Примечание |
|---|---|---|
| `master_id` | UUID | |
| `date` | date | |
| `type` | enum | `day_off` / `custom_hours` / `blocked_interval` |
| `start_time` / `end_time` | time | для блокировок и кастомных часов |
| `reason` | string | опционально |

## Appointment (запись)

| Поле | Тип | Примечание |
|---|---|---|
| `id` | UUID | **обязательное** |
| `master_id` | UUID | **обязательное** |
| `client_id` | UUID | **обязательное** |
| `service_id` | UUID | **обязательное** |
| `starts_at` | timestamptz | **обязательное** |
| `ends_at` | timestamptz | **вычисляемое** = start + duration (+ буфер, если есть) |
| `status` | enum | см. ниже |
| `source` | enum | `ui` / `ai` / `master_manual` |
| `price_snapshot` | int | цена на момент записи |
| `duration_snapshot` | int | длительность на момент записи |
| `created_at` / `updated_at` | timestamptz | |

### Статусы записи

```
draft → pending → confirmed → completed
                 ↘ cancelled
                 ↘ no_show
                 ↘ rescheduled (старая закрывается, создаётся новая)
```

В альфе можно упростить до: `confirmed` | `cancelled` | `completed` | `no_show`, если нет ручного подтверждения мастером.

## Вспомогательные сущности альфы

- **User** — телефон/email, роль (`master` | `client`), auth.
- **AiSession** — диалог ИИ: `client_id`, состояние слотов записи, история сообщений (кратко).
- **Notification** (желательно) — тип, канал, статус отправки.

## Инварианты

1. Услуга всегда принадлежит одному мастеру.
2. Запись ссылается на снимки цены/длительности — прайс потом можно менять.
3. Две активные записи одного мастера не пересекаются по `[starts_at, ends_at)`.
4. Клиент не видит чужие персональные данные.
5. ИИ читает только `is_active` услуги и свободные слоты API — не «из головы».
