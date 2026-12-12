# 04. ИИ-помощник (Yandex AI Studio)

## Роль

Диалоговый UX над CRM. Не отдельный источник правды. Пишет в календарь только через `AppointmentService` после явного подтверждения.

## Данные CRM, которые использует ИИ

| Данные | Tool / API | Можно клиенту? |
|---|---|---|
| Активные услуги мастера (name, description, duration, price) | `list_services` | да |
| Публичный профиль мастера (имя, спец., локация, bio) | `get_master` | да |
| Свободные слоты на дату/услугу | `get_available_slots` | да |
| Записи текущего клиента | `list_my_appointments` | да (только свои) |
| Draft карточка перед confirm | session state | да |
| `notes_private` мастера | — | **нет** |
| Чужие клиенты / телефоны | — | **нет** |
| Неактивные услуги | — | **нет** |

Обновление каталога/слотов: не дольше TTL сессии (рекомендация ≤ 2 мин) — иначе повторный tool call.

## Вопросы, на которые отвечает

- Какие услуги есть и сколько стоят / сколько длятся
- Подбор услуги по описанию запроса («хочу гель-лак»)
- Когда есть свободное время
- Помощь оформить запись
- Когда у меня ближайшая запись
- Помощь перенести/отменить (с тем же confirm)

Отказывает: медицина/диагнозы, гарантии результата, чужие данные, цены «от себя».

## State machine

```text
greeting → intent(book|info|manage)
  → select_master (если не из /m/{slug})
  → select_service
  → select_datetime
  → confirm_card
  → create_appointment → success | conflict_retry
```

## Подтверждение

Обязательная карточка:

> Записать на «{service}», {date} в {time}, {price} ₽ к {master}?

Клиент: «да» / кнопка Подтвердить → `POST /appointments` (повторная проверка слота).  
Нет «да» — запись не создаётся.

## Интеграция

```text
Client chat → Blynk AI Gateway → Yandex AI Studio
                    │
                    ├── tools → CRM API (services, slots, appointments)
                    └── audit log (без лишних ПДн)
```

Ключ API только server-side (GitHub Secrets / `.env` на ВМ).
