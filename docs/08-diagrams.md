# 08. Схемы записи и ИИ-помощника

## A. Онлайн-запись (UI)

```mermaid
flowchart TD
  A[Клиент открывает мастера] --> B[Выбор услуги]
  B --> C[Запрос слотов API]
  C --> D{Есть слоты?}
  D -->|нет| E[Другая дата / услуга]
  E --> C
  D -->|да| F[Выбор даты и времени]
  F --> G[Экран подтверждения]
  G --> H[POST /appointments]
  H --> I{Слот свободен?}
  I -->|да| J[Запись confirmed]
  J --> K[Уведомления]
  J --> L[Календарь мастера]
  I -->|нет| M[409 + новые слоты]
  M --> F
```

## B. Запись через ИИ

```mermaid
flowchart TD
  A[Клиент пишет в чат] --> B[Yandex AI Studio]
  B --> C{Нужны данные CRM?}
  C -->|услуги/цены| D[Tool list_services]
  C -->|время| E[Tool get_available_slots]
  C -->|свои записи| F[Tool list_my_appointments]
  D --> B
  E --> B
  F --> B
  B --> G[Карточка подтверждения]
  G --> H{Клиент сказал да?}
  H -->|нет| I[Уточнение / отмена диалога]
  H -->|да| J[Tool create_appointment]
  J --> K{API OK?}
  K -->|да| L[Сообщение об успехе]
  K -->|нет| M[Предложить другие слоты]
  M --> B
```

## C. Проверка слота внутри API

```mermaid
sequenceDiagram
  participant UI as UI / ИИ
  participant API as CRM API
  participant DB as PostgreSQL
  UI->>API: POST appointment
  API->>DB: BEGIN
  API->>DB: проверка пересечений FOR UPDATE / EXCLUDE
  alt свободно
    API->>DB: INSERT
    API->>DB: COMMIT
    API-->>UI: 201 + appointment
  else занято
    API->>DB: ROLLBACK
    API-->>UI: 409 + alternative slots
  end
```

## D. Связь сущностей (кратко)

```text
User ──< Master
User ──< Client
Master ──< Service
Master ──< WorkingHours
Master ──< ScheduleException
Master ──< Appointment >── Client
Appointment >── Service
Client ──< AiSession
```
