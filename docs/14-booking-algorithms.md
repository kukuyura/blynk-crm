# 14. Алгоритмы записи, переноса и отмены

Закрывает: создание записи, слоты, двойное бронирование, перенос/отмена.

## A. Расчёт свободных слотов

Вход: `master_id`, `service_id`, `date` (или диапазон), сейчас = `now()`.

1. Услуга `is_active` → взять `duration_min`.
2. Эффективное окно дня = шаблон `working_hours` ⊕ исключения дня.
3. Если выходной / пустое окно → `[]`.
4. Busy = активные appointments (`pending|confirmed`) ∪ blocked intervals.
5. Кандидаты с шагом **15 мин**: `t` где `[t, t+duration) ⊆ work_window` и не overlaps busy и `t >= now+15min`.
6. Вернуть список `starts_at` (ISO, timezone мастера).

Слоты не материализуем в таблице на Alpha.

## B. Создание записи (бронирование)

```text
UI/ИИ собирает: master_id, service_id, client_id, starts_at
        │
        ▼
POST /appointments
        │
        ├─ validate IDs + service belongs to master + is_active
        ├─ ends_at = starts_at + duration_snapshot
        ├─ BEGIN
        ├─ re-check availability (FOR UPDATE overlapping rows)
        ├─ INSERT appointment status=confirmed, source=ui|ai|master_manual
        ├─ upsert master_clients
        ├─ COMMIT  (DB EXCLUDE ловит гонку)
        ├─ enqueue notifications (master + client)
        └─ 201 | 409 + alternative slots
```

**Повторная проверка обязательна** — между показом слотов и confirm время могло уйти.

## C. Защита от двойного бронирования (слои)

| Слой | Механизм |
|---|---|
| 1 UX | Не показывать занятые слоты |
| 2 App | Повторная проверка в транзакции |
| 3 DB | `EXCLUDE ... gist (tstzrange &&)` |
| 4 API | `409 Conflict` + свежие слоты |
| 5 AI | Тот же `create`; без confirm не пишет |

Параллельные запросы на один интервал: один commit успешен, второй — conflict.

## D. Перенос (reschedule)

Правила Alpha (продуктово уточняемые):

- Клиент может переносить свою будущую `confirmed` запись.
- Мастер может переносить любую свою будущую запись.
- Deadline: не позже чем за **N часов** до `starts_at` (рекомендация N=3; зафиксировать после CustDev).

Алгоритм:

```text
1. Загрузить appointment, проверить права и deadline
2. Выбрать новый starts_at (+ та же или другая услуга — Alpha: та же услуга)
3. BEGIN
4. Пометить старую: status=rescheduled (или cancelled+link)
5. Создать новую с replaces_id=old.id и полной проверкой слота
6. COMMIT
7. Уведомить обе стороны: что изменилось (старое → новое время)
```

Атомарность важна: нельзя оставить две confirmed.

## E. Отмена

```text
1. Права + deadline (или master всегда может)
2. status = cancelled
3. Слот освобождается сразу
4. Уведомление второй стороне с услугой/датой/статусом
```

## F. Данные для создания записи

Обязательные: `master_id`, `client_id`, `service_id`, `starts_at`.  
Сервер пишет: `ends_at`, snapshots, `status`, `source`, timestamps.  
Опционально: комментарий клиента.

## G. Согласованность статусов (CustDev)

Клиент и мастер всегда видят один status. Карточка записи показывает: мастер, услуга, дата/время, адрес/локация, статус. Это закрывает топ-проблемы «непонятно, подтвердилась ли запись».
