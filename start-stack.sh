#!/bin/bash

set -e

# 🔄 ตั้งรหัสที่ต้องการใช้ล่วงหน้า
KIBANA_PASSWORD=$(openssl rand -base64 12)

echo "📦 Starting Elasticsearch..."
KIBANA_USERNAME=dummy KIBANA_PASSWORD=dummy docker-compose up -d elasticsearch

echo "⏳ Waiting for Elasticsearch to be healthy..."
until docker exec es01 curl -s -u elastic:changeme http://localhost:9200/_cluster/health | grep -q '"status":"green"\|"status":"yellow"'; do
  sleep 2
done

echo "🔐 Setting password for kibana_system user..."
docker exec es01 curl -s -X POST "http://localhost:9200/_security/user/kibana_system/_password" \
  -u elastic:changeme \
  -H "Content-Type: application/json" \
  -d "{\"password\":\"$KIBANA_PASSWORD\"}" > /dev/null

echo "✅ Password set to: $KIBANA_PASSWORD"

echo "📝 Writing .env.kibana..."
cat <<EOF > .env.kibana
KIBANA_USERNAME=kibana_system
KIBANA_PASSWORD=$KIBANA_PASSWORD
EOF

echo "🚀 Starting Kibana..."
docker-compose --env-file .env.kibana up -d kibana
