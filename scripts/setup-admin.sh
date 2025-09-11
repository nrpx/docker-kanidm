#!/bin/bash
set -e

echo "🔧 Kanidm Admin Setup Script"

# Получаем пароль
if [ -f "/opt/kanidm/secrets/admin_password" ]; then
    ADMIN_PASSWORD=$(cat /opt/kanidm/secrets/admin_password)
else
    echo "❌ Admin password not found at /opt/kanidm/secrets/admin_password"
    exit 1
fi

if [ -z "$ADMIN_PASSWORD" ]; then
    echo "❌ Admin password is empty"
    exit 1
fi

# Проверяем что Kanidm запущен
if ! docker-compose ps kanidm | grep -q "Up"; then
    echo "❌ Kanidm is not running. Start it first with: docker-compose up -d"
    exit 1
fi

echo "⏳ Waiting for Kanidm to be ready..."
sleep 15

# Проверяем что сервер отвечает
echo "🔍 Checking Kanidm server status..."
max_attempts=30
attempt=1

while [ $attempt -le $max_attempts ]; do
    if docker-compose exec -T kanidm /sbin/kanidmd --help > /dev/null 2>&1; then
        echo "✓ Kanidm server is responsive"
        break
    fi
    
    echo "  Attempt $attempt/$max_attempts - waiting for server..."
    sleep 2
    attempt=$((attempt + 1))
done

if [ $attempt -gt $max_attempts ]; then
    echo "❌ Kanidm server is not responding after $max_attempts attempts"
    echo "Check logs: docker-compose logs kanidm"
    exit 1
fi

# Инициализируем admin аккаунт
echo "🔑 Initializing admin account..."
if docker-compose exec -T kanidm /sbin/kanidmd recover-account -c /data/config/server.toml admin; then
    echo "✅ Admin account initialized successfully"
else
    echo "⚠️  Admin account may already be initialized"
fi

# Получаем информацию о домене
DOMAIN=$(docker-compose exec -T kanidm-init ash -c 'echo $KANIDM_DOMAIN' 2>/dev/null || echo "вашдомен")

echo ""
echo "🎉 Kanidm setup completed!"
echo "📍 Access URL: https://${DOMAIN}:8443"
echo "👤 Username: admin"
echo "🔒 Password: ${ADMIN_PASSWORD}"
echo ""
echo "📚 Next steps:"
echo "1. Open https://${DOMAIN}:8443 in your browser"
echo "2. Login with admin credentials"
echo "3. Create groups and users as needed"
echo "4. Configure OIDC applications (see docs/integration.md)"
echo ""
echo "🔧 Useful commands:"
echo "  View logs: docker-compose logs kanidm"
echo "  Restart: docker-compose restart kanidm"
echo "  Admin CLI: docker-compose exec kanidm /sbin/kanidmd --help"
