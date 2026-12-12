# BLYNK CRM — техническая документация (CTO)

**Продукт:** мобильная CRM + онлайн-запись для бьюти с ИИ  
**Срок концепции:** 23 января 2027 · **Домен:** https://blynk-crm.ru  
**Инфра:** Yandex Cloud (общая ВМ) + Yandex AI Studio + GitHub Actions  

## Материалы (дек 2026)

| Источник | Статус |
|---|---|
| Drive: Единый документ проекта, материалы BA, WBS, бренд | Прочитано |
| CustDev / паспорт / гайды интервью (файлы в чате) | Прочитано |
| Брендборд «smarter work. happier clients.» | Прочитано → `docs/design/design.md` |
| FigJam User Flow `MkoGfzlqPUql4vMuKzqLRN` | **Нет доступа** у Figma MCP — нужна шара *can view* |

## Карта документов

### Продуктово-техническая логика
| Doc | Содержание |
|---|---|
| [01](01-domain-model.md) | Сущности: мастер, клиент, услуга, расписание, запись |
| [02](02-booking-flow.md) | Последовательность онлайн-записи |
| [03](03-slot-availability.md) | Свободные слоты + re-check |
| [04](04-ai-assistant.md) | ИИ: данные CRM, confirm, tools |
| [05](05-tech-constraints.md) | Ранние ограничения |
| [06](06-beta-scope.md) | Состав alpha/beta |
| [07](07-schedule-rules.md) | Правила календаря |
| [08](08-diagrams.md) | Схемы mermaid |
| [14](14-booking-algorithms.md) | Алгоритмы create / reschedule / cancel + анти-гонка |

### Архитектура Alpha
| Doc | Содержание |
|---|---|
| [12](12-architecture.md) | Общая схема системы |
| [13](13-er-diagram.md) | ER / БД |
| [15](15-alpha-tech-limits.md) | Ограничения Alpha + интеграции |

### Процесс и инфра
| Doc | Содержание |
|---|---|
| [09](09-vibe-coding.md) | BLYNK Slice Protocol |
| [10](10-infra-yandex.md) | Общая ВМ |
| [11](11-domain-and-gha.md) | Домен + GitHub Actions |
| [design](design/design.md) | Design system |
| [TEAM-BRIEF](TEAM-BRIEF.md) | Кратко для команды |

## Открытые продуктовые вопросы

1. Auto-confirm vs approve мастером  
2. Deadline переноса/отмены (часов до визита)  
3. Буфер между услугами (0 в Alpha?)  
4. Каталог мастеров vs только персональная ссылка `/m/{slug}` в Alpha  
5. Канал уведомлений №1 (email / telegram / push)  
6. Квоты/бюджет Yandex AI Studio  
7. Managed Postgres vs контейнер на ВМ  

Лендинг: [`/landing`](../landing/) · только apex `blynk-crm.ru` (www не используем).
