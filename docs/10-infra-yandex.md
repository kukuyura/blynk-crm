# 10. Инфраструктура на общей ВМ (Yandex Cloud)

## Принцип соседства

На ВМ уже живут другие проекты. BLYNK — **изолированный жилец**, не «перестройка дома».

```text
Internet
   │
   ▼
nginx (80/443)
   ├─ server_name blynk-crm.ru        → /var/www/blynk-crm/landing
   ├─ server_name app.blynk-crm.ru    → 127.0.0.1:7xxx  (API/web позже)
   └─ другие server_name …            → чужие проекты (не трогаем)
```

## Сейчас (день 0)

1. Купить домен `blynk-crm.ru` (DNS A/AAAA → IP ВМ).
2. Положить статику из `/landing` в отдельный каталог.
3. Добавить **отдельный** nginx `server { … }` с `server_name blynk-crm.ru www.blynk-crm.ru`.
4. HTTPS: certbot только для этих имён.
5. Заглушка-лендинг по брендбуку.

## Дальше (альфа)

| Компонент | Как на общей ВМ |
|---|---|
| PostgreSQL | Отдельная database `blynk` + user `blynk` **или** Docker volume только для BLYNK |
| API | Docker Compose в `/opt/blynk/` или systemd user service, порт localhost |
| Web app | Тот же compose / static + API |
| Yandex AI Studio | Ключ в `/opt/blynk/.env` (chmod 600), наружу только HTTPS к API Яндекса |
| Логи | journald / docker logs с ротацией, не в общий access чужого сайта |

## Жёсткие правила

- Не менять default server nginx без нужды.
- Не использовать чужие `.env` и общие пароли root-БД в приложении.
- Не ставить глобально «единственную» версию Node/Python, ломающую соседей — только контейнер или nvm/pyenv в каталоге BLYNK.
- Перед `apt upgrade` массово — согласовать; для BLYNK предпочитать контейнеры.
- Лимиты: `memory`/`cpus` в compose.

## DNS (после покупки домена)

```text
blynk-crm.ru          A     <VM_IP>
www.blynk-crm.ru      A     <VM_IP>
app.blynk-crm.ru      A     <VM_IP>   # позже
```

## Деплой лендинга (черновик команд на ВМ)

```bash
sudo mkdir -p /var/www/blynk-crm
sudo rsync -a ./landing/ /var/www/blynk-crm/
# добавить sites-available/blynk-crm.ru → sites-enabled
sudo nginx -t && sudo systemctl reload nginx
sudo certbot --nginx -d blynk-crm.ru -d www.blynk-crm.ru
```

Точные пути зависят от того, что уже стоит на ВМ — при первом SSH сверим и зафиксируем в этом файле.
