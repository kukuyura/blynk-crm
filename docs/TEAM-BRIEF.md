# BLYNK — бриф команде (CTO), 12 дек 2026 Europe/Moscow

## Что изучено

- Drive: Единый документ проекта, материалы BA, границы MVP, экраны, WBS, бренд  
- CustDev-пакет Анны (паспорт, гайды интервью)  
- Новый брендборд (B + sparkle, glass UI)  
- FigJam User Flow: доступ OK

## Артефакты Юры (готово в GitHub `main` после PR)

| Задача | Документ |
|---|---|
| Структура данных мастер/клиент/услуга | `docs/01-domain-model.md`, `docs/13-er-diagram.md` |
| Последовательность записи | `docs/02-booking-flow.md`, `docs/14-booking-algorithms.md` |
| Слоты + анти-гонка | `docs/03-slot-availability.md`, `docs/14` |
| Создание / перенос / отмена | `docs/14-booking-algorithms.md` |
| ИИ + какие данные CRM | `docs/04-ai-assistant.md` |
| Архитектура | `docs/12-architecture.md` |
| ER | `docs/13-er-diagram.md` |
| Правила календаря | `docs/07-schedule-rules.md` |
| Ограничения Alpha | `docs/15-alpha-tech-limits.md` |
| **MVP-решения основателя** | **`docs/16-mvp-product-decisions.md`** ← шарить команде |
| Design system | `docs/design/design.md` |

Лендинг: https://blynk-crm.ru (только apex; www не используем).

## Выводы для продукта (из CustDev + единого документа)

1. Надёжность записи и одинаковый статус у сторон — критичнее «вау»-фич.  
2. ИИ только поверх реальных услуг/слотов + confirm клиента + **approve мастера**.  
3. Mobile-first для мастера.  
4. Перенос/отмена — без дедлайна в Alpha.  
5. Аналитика/лояльность/оплата — не Alpha.  
6. Клиент приходит по персональной ссылке; уведомления — Telegram.

## Нужно от команды

- **Артём:** сверка `design.md` + экраны `pending` → approve  
- **Все:** прочитать `docs/16-mvp-product-decisions.md`  
- **Юрий:** креды Yandex AI Studio + Telegram-бот в GitHub Secrets (когда скажет CTO)  
