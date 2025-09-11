# Первоначальная настройка Kanidm

После успешного запуска стека Kanidm требует первоначальной настройки через CLI.

## Шаги настройки

### 1. Проверьте статус сервисов

```bash
docker-compose ps
docker-compose logs kanidm
```

### 2. Получите admin пароль

```bash
# Пароль сохранён в файле конфигурации
docker run --rm -v docker-kanidm_config-volume:/config alpine cat /config/admin_password

# Или из secrets файла
cat /opt/kanidm/secrets/admin_password
```

### 3. Инициализируйте базу данных

```bash
# Выполните в контейнере kanidm
docker-compose exec kanidm /sbin/kanidmd recover-account -c /data/config/server.toml admin
```

### 4. Установите admin пароль

```bash
# Замените YOUR_ADMIN_PASSWORD на реальный пароль
ADMIN_PASSWORD=$(cat /opt/kanidm/secrets/admin_password)

docker-compose exec kanidm /sbin/kanidmd recover-account -c /data/config/server.toml admin
# Следуйте инструкциям для установки пароля
```

### 5. Проверьте доступ через веб-интерфейс

Откройте в браузере: `https://ваш-домен:8443`

- Логин: `admin`
- Пароль: из файла `/opt/kanidm/secrets/admin_password`

## Автоматизированная настройка

Создайте скрипт для автоматической настройки:

```bash
#!/bin/bash
# setup-admin.sh

set -e

echo "🔧 Setting up Kanidm admin account..."

# Получаем пароль
ADMIN_PASSWORD=$(cat /opt/kanidm/secrets/admin_password)

if [ -z "$ADMIN_PASSWORD" ]; then
    echo "❌ Admin password not found"
    exit 1
fi

# Проверяем что Kanidm запущен
if ! docker-compose ps kanidm | grep -q "Up"; then
    echo "❌ Kanidm is not running"
    exit 1
fi

echo "⏳ Waiting for Kanidm to be ready..."
sleep 10

# Инициализируем admin аккаунт
echo "🔑 Initializing admin account..."
docker-compose exec -T kanidm /sbin/kanidmd recover-account -c /data/config/server.toml admin

echo "✅ Admin account initialized"
echo "🌐 Access Kanidm at: https://вашдомен:8443"
echo "👤 Username: admin"
echo "🔒 Password: (saved in secrets file)"
```

## Устранение проблем

### Ошибка "executable file not found"

Убедитесь что в docker-compose.yml используется:
```yaml
command: ["/sbin/kanidmd", "server", "-c", "/data/config/server.toml"]
```

### База данных не готова

Проверьте логи PostgreSQL:
```bash
docker-compose logs postgres
```

### Конфигурация не создаётся

Проверьте логи init-контейнера:
```bash
docker-compose logs kanidm-init
```

### Проблемы с сетью

Убедитесь что сеть `npm_nw` существует:
```bash
docker network ls | grep npm_nw
# Если нет, создайте:
docker network create npm_nw
```

## Дополнительная настройка

### Создание групп и пользователей

После настройки admin аккаунта вы можете создавать группы и пользователей через веб-интерфейс или CLI.

### Настройка OIDC приложений

См. документацию `docs/integration.md` для настройки интеграции с различными сервисами.
