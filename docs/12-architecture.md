# 12. Архитектура CRM Blynk (Alpha)

Опора: Единый документ проекта (Drive, дек 2026), CustDev Анны, инфра Yandex Cloud.

## Общая схема

```text
                    ┌─────────────────────────────┐
                    │   Клиенты (Web / PWA / позже │
                    │   mobile shell)              │
                    │  UI-запись │ ИИ-чат │ Мои    │
                    └─────────────┬───────────────┘
                                  │ HTTPS
                    ┌─────────────▼───────────────┐
                    │        Blynk API            │
                    │  auth · services · schedule │
                    │  slots · appointments · AI  │
                    └──────┬──────────────┬───────┘
           ┌───────────────┼──────────────┼───────────────┐
           ▼               ▼              ▼               ▼
     PostgreSQL      Yandex AI Studio   Notifier      Object storage
     (CRM truth)     (tool-calling)    (push/email)   (фото, позже)
           ▲
           │ isolation on shared VM
     /opt/blynk + nginx server_name blynk-crm.ru
```

## Принцип единой правды

Все каналы (каталог UI, ИИ, ручная запись мастера) вызывают **один** доменный слой:

- `SlotService.listAvailable(...)`
- `AppointmentService.create / reschedule / cancel`

ИИ — не отдельная БД, а клиент API с tool calling.

## Модули Alpha

| Модуль | Ответственность |
|---|---|
| Identity | User, роли `master` / `client`, сессии |
| Catalog | услуги мастера (цена, длительность) |
| Schedule | шаблон недели + исключения |
| Booking | слоты, создание/перенос/отмена, анти-гонка |
| CRM Clients | карточка клиента в контексте мастера |
| AI Gateway | промпт, tools, подтверждение, audit |
| Notify | события записи (желательно в Alpha) |

## Развёртывание на общей ВМ

Соседи (resumake и др.) не трогаем. Blynk:

- статика лендинга: `/var/www/blynk-crm`
- API/app: Docker Compose в `/opt/blynk` (localhost порт → nginx)
- БД: отдельный Postgres (`blynk` DB/user) или отдельный контейнер
- секреты: GitHub Actions → `/opt/blynk/.env`

## Потоки данных (мастер ↔ клиент)

1. Мастер пишет услуги и расписание → CRM.
2. Клиент/ИИ читает только активные услуги и вычисленные слоты.
3. После `create` обе роли видят **один** статус записи.
4. Перенос/отмена обновляют календарь и уведомления синхронно в одной транзакции статуса.

## Нефункциональные требования Alpha

- Mobile-first UX (мастер между процедурами).
- Согласованность статусов > богатство функций.
- ПДн: минимум полей, ролевой доступ, без утечек через ИИ.
- Двойная запись технически невозможна (app + DB constraint).
