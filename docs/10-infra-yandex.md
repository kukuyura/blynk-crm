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

1. Купить домен `blynk-crm.ru` (DNS A/AAAA → IP ВМ). ✅
2. Секреты SSH и деплой через **GitHub Actions** (не руками в чат) — см. [11-domain-and-gha.md](11-domain-and-gha.md).
3. Положить статику из `/landing` в `/var/www/blynk-crm` (workflow Deploy landing).
4. Добавить **отдельный** nginx `server { … }` с `server_name blynk-crm.ru www.blynk-crm.ru`.
5. HTTPS: certbot только для этих имён (флаг в workflow после DNS).

## Дальше (альфа)

| Компонент | Как на общей ВМ |
|---|---|
| PostgreSQL | Отдельная database `blynk` + user `blynk` **или** Docker volume только для BLYNK |
| API | Docker Compose в `/opt/blynk/` или systemd user service, порт localhost |
| Web app | Тот же compose / static + API |
| Yandex AI Studio | Ключ в GitHub Secrets → при деплое в `/opt/blynk/.env` (chmod 600) |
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

## Деплой лендинга

Предпочтительно: GitHub Actions → workflows `Probe BLYNK VM` / `Deploy landing`.

Ручной запасной вариант на ВМ:

```bash
sudo mkdir -p /var/www/blynk-crm
sudo rsync -a ./landing/ /var/www/blynk-crm/
sudo bash ./deploy/bootstrap-landing.sh
sudo certbot --nginx -d blynk-crm.ru -d www.blynk-crm.ru
```

Первый заход: workflow **Probe** покажет, что уже стоит (nginx/docker/порты), затем Deploy с `run_bootstrap=true`.
