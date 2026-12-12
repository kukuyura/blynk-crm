# Design system — Blynk

Источник правды по визуалу (дек 2026):

1. Брендборд «Blynk smarter work. happier clients.» (фото в чате / `landing/assets/brand-board.jpg`)
2. Палитра Lavender Tech (`#8B7CF6` …)
3. Единый документ проекта + User Flow (FigJam `MkoGfzlqPUql4vMuKzqLRN` — доступ у CTO через MCP OK)

## Brand

| Элемент | Правило |
|---|---|
| Name | **Blynk** (wordmark), в UI допустимо `blynk` lowercase в логотипе |
| Mark | Rounded **B** с вырезом (leaf/heart) + 4-point sparkle top-right |
| Promise | All-in-one CRM for beauty & wellness + AI assistant |
| Hero line (EN) | «Blynk smarter work. happier clients.» |
| Hero line (RU site) | «Ваша запись в пару кликов» / «Умнее работа. Довольнее клиенты.» |

## Color tokens

```css
:root {
  --blynk-accent: #8B7CF6;      /* primary CTA, logo fill */
  --blynk-accent-deep: #6D5AE6; /* hover / gradients end */
  --blynk-accent-soft: #C5B8FF; /* secondary washes */
  --blynk-bg: #F3F0FF;          /* page wash */
  --blynk-surface: #FFFFFF;     /* cards */
  --blynk-glass: rgba(255,255,255,0.72);
  --blynk-text: #29263D;
  --blynk-text-muted: rgba(41, 38, 61, 0.68);
  --blynk-success: #22C55E;
  --blynk-danger-soft: #FFE4EA;
  --blynk-radius-lg: 1.5rem;
  --blynk-radius-xl: 2rem;
  --blynk-shadow: 0 20px 50px rgba(109, 90, 230, 0.18);
}
```

Фон: мягкие органические blobs / radial lavender gradients. Не плоский белый лист.

## Typography

- Display / wordmark: **Outfit** (geometric sans; близко к брендборду)
- Body / UI: **Manrope**
- Не использовать Inter / Roboto / Arial как brand default

Hero лендинга = **левый нижний** фрагмент `brand-board.jpg` (белый shell, nav, headline 3 строки, 2 glass-карточки). Не вставлять весь брендборд как hero-картинку.

Иерархия лендинга: бренд (Blynk) — первая строка headline.

## Shape & depth

- Высокий border-radius (кнопки pill или 16–24px, карточки ~24–32px)
- Glassmorphism для floating widgets: `backdrop-filter: blur(12px)`, полупрозрачный белый, мягкая тень
- Sparkle — декоративный акцент, не emoji в UI copy

## Components (product)

### Booking toast (из брендборда)
Аватар + «New booking» / «Новая запись» + «Today, 16:00» — образец статуса в календаре мастера.

### CTA
Primary filled accent; secondary ghost/outline на стекле.

### Navigation (marketing)
Features · Solutions · Pricing · Resources · Log in · Get started — для полноценного маркетинга позже; Alpha-лендинг держит короткий hero.

## Motion

2–3 спокойных жеста:

1. Hero rise (opacity + translateY)
2. Blob drift на фоне
3. Hover lift на primary CTA

`prefers-reduced-motion: reduce` отключает.

## UX principles (из CustDev)

1. Подтверждение записи всегда явное (услуга, мастер, время, цена, статус).
2. Занятое время нельзя выбрать.
3. Перенос/отмена — first-class, с понятным deadline.
4. ИИ показывает карточку подтверждения до любого write.
5. Mobile-first для мастера.

## Screens map (связь с техлогией)

| Экран | Данные |
|---|---|
| Услуги | `services` |
| Дата/время | `SlotService` |
| Подтверждение | draft appointment |
| Мои записи | appointments by client |
| Календарь мастера | appointments by master+day |
| ИИ-чат | ai_sessions + tools |

## Do / Don't

**Do:** lavender brand, glass cards, clear booking status, sparkle sparingly.  
**Don't:** purple-glow ради «AI vibe» сверх бренда; плотные dashboard-сетки в hero; выдуманные цены/слоты в UI copy.
