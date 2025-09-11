# Решение проблемы с Scratch-образом

## Проблема

Образ `kanidm/server` основан на официальном образе `scratch`, который не содержит shell или других исполняемых файлов, необходимых для выполнения bash-скриптов. Это делает невозможным использование традиционного entrypoint скрипта для инициализации конфигурации.

## Решения

### Вариант 1: Init-контейнер (Рекомендуемый)

Этот подход использует отдельный init-контейнер на базе Alpine Linux для подготовки конфигурации.

**Файл:** `docker-compose.yml` (уже обновлён)

**Особенности:**
- ✅ Чистое разделение обязанностей
- ✅ Kanidm контейнер остаётся минимальным
- ✅ Поддержка всех функций (secrets, templating)
- ✅ Автоматическая инициализация

**Использование:**
```bash
docker-compose up -d
```

### Вариант 2: Отдельный сервис генерации конфигурации

Этот подход использует отдельный сервис для генерации конфигурации.

**Файл:** `docker-compose-init.yml`

**Особенности:**
- ✅ Простая архитектура
- ✅ Быстрая генерация конфигурации
- ✅ Без шаблонов (конфигурация генерируется программно)
- ⚠️ Менее гибкий для сложных конфигураций

**Использование:**
```bash
docker-compose -f docker-compose-init.yml up -d
```

### Вариант 3: Предварительная подготовка конфигурации

Для случаев, когда нужна статическая конфигурация без динамических переменных.

**Подготовка:**
```bash
# Экспорт переменных
export KANIDM_DOMAIN="auth.example.com"
export KANIDM_ORIGIN="https://auth.example.com"
export POSTGRES_PASSWORD="your_password"
export ADMIN_PASSWORD="admin_password"

# Генерация конфигурации
envsubst < config/kanidm-server.toml.template > config/kanidm-server.toml
```

**Docker Compose:**
```yaml
services:
  kanidm:
    image: kanidm/server:latest
    volumes:
      - ./config/kanidm-server.toml:/data/config/server.toml:ro
    command: ["server", "-c", "/data/config/server.toml"]
```

## Миграция с существующего решения

### Если используете текущий docker-compose.yml:

1. **Обновите переменные окружения** в `.env` файле
2. **Запустите новую конфигурацию:**
   ```bash
   docker-compose down
   docker-compose up -d
   ```

### Если нужна обратная совместимость:

Сохраните старый `docker-compose.yml` как `docker-compose-legacy.yml` и используйте новый.

## Структура файлов

```
scripts/
├── entrypoint.sh          # Оригинальный (не работает с scratch)
├── init-entrypoint.sh     # Для init-контейнера (Вариант 1)
└── generate-config.sh     # Для config-generator (Вариант 2)
```

## Отладка

### Проверка конфигурации init-контейнера:
```bash
docker-compose logs kanidm-init
```

### Проверка конфигурации config-generator:
```bash
docker-compose -f docker-compose-init.yml logs config-generator
```

### Проверка сгенерированной конфигурации:
```bash
# Для варианта 1
docker run --rm -v kanidm_config-volume:/config alpine cat /config/server.toml

# Для варианта 2  
docker run --rm -v docker-kanidm_config-volume:/config alpine cat /config/server.toml
```

## Рекомендации

1. **Используйте Вариант 1** для продакшена - он обеспечивает лучшую изоляцию и гибкость
2. **Используйте Вариант 2** для простых развёртываний без сложной конфигурации
3. **Используйте Вариант 3** для статических конфигураций в CI/CD пайплайнах

## Безопасность

- Все secrets по-прежнему обрабатываются безопасно через Docker Secrets
- Init-контейнер удаляется после завершения работы
- Конфигурация монтируется в основной контейнер только для чтения
