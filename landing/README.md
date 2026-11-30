# Лендинг-заглушка blynk-crm.ru

Статический сайт по брендбуку **Lavender Tech** и UI-мокапу команды.

## Локальный просмотр

```bash
cd landing
python3 -m http.server 8080 --bind 127.0.0.1
# открыть http://127.0.0.1:8080
```

## Выкладка на ВМ

См. `docs/10-infra-yandex.md`. Коротко: rsync в `/var/www/blynk-crm`, отдельный nginx `server_name`, certbot.
