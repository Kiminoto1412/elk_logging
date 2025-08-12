# ELK Stack with Authentication

ELK Stack (Elasticsearch, Logstash, Kibana) ที่พร้อมใช้งานพร้อม user/password และ security enabled

## การติดตั้งและใช้งาน

### 1. รัน ELK Stack
```bash
docker-compose up -d
```

### 2. สร้าง Service Account Token สำหรับ Kibana
```bash
./setup-kibana-token.sh
```

### 3. รอให้ระบบพร้อมใช้งาน
```bash
# ตรวจสอบสถานะ containers
docker-compose ps

# ดู logs
docker-compose logs -f
```

### 4. เข้าถึง Kibana
- URL: http://localhost:5601
- Username: `elastic`
- Password: `123456`

### 5. เข้าถึง Elasticsearch API
- URL: http://localhost:9200
- Username: `elastic`
- Password: `123456`

## Ports ที่ใช้งาน
- **Elasticsearch**: 9200
- **Kibana**: 5601
- **Logstash**: 
  - Beats: 5044
  - TCP/UDP: 5001
  - API: 9600

## การส่ง Logs ไปยัง Logstash

### ใช้ Filebeat
```yaml
# filebeat.yml
output.logstash:
  hosts: ["localhost:5044"]
```

### ใช้ TCP
```bash
echo "test log message" | nc localhost 5001
```

### ใช้ UDP
```bash
echo "test log message" | nc -u localhost 5001
```

## การหยุดระบบ
```bash
docker-compose down
```

## การลบข้อมูลทั้งหมด
```bash
docker-compose down -v
```

## Troubleshooting

### ตรวจสอบ Elasticsearch
```bash
curl -u elastic:123456 http://localhost:9200/_cluster/health
```

### สร้าง Service Account Token ใหม่
```bash
curl -X POST -u elastic:123456 \
  "http://localhost:9200/_security/service/elastic/kibana/credential/token/kibana-token" \
  -H "Content-Type: application/json"
```

### ตรวจสอบ Kibana
```bash
curl http://localhost:5601/api/status
```

### ดู Logs
```bash
# Elasticsearch logs
docker-compose logs elasticsearch

# Kibana logs
docker-compose logs kibana

# Logstash logs
docker-compose logs logstash
``` 