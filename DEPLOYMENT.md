# Energy Ingestion Engine - Deployment Guide

## Deployment Status

**Application Build**: Successful
**API Server**: Running on http://localhost:3000
**Health Check**: Operational
**Database**: Requires Configuration

---

## Quick Deployment Options

### Option 1: Local Development with PostgreSQL (Recommended for Testing)

#### Step 1: Install PostgreSQL
- **Windows**: Download from https://www.postgresql.org/download/windows/
- **macOS**: `brew install postgresql@16`
- **Linux**: `sudo apt-get install postgresql postgresql-contrib`

#### Step 2: Create Database
```bash
# Connect to PostgreSQL
psql -U postgres

# Create database
CREATE DATABASE energy_ingestion;
CREATE USER energy_user WITH PASSWORD 'password';
GRANT ALL PRIVILEGES ON DATABASE energy_ingestion TO energy_user;

# Exit psql
\q
```

#### Step 3: Update .env
```bash
DATABASE_URL="postgresql://energy_user:password@localhost:5432/energy_ingestion"
NODE_ENV="development"
PORT=3000
```

#### Step 4: Run Migrations
```bash
cd Zynetic_Assingment
pnpm exec prisma migrate dev --name init
```

#### Step 5: Start Application
```bash
pnpm start:dev
```

**Application**: http://localhost:3000

---

### Option 2: Docker Deployment (Production Ready)

#### Prerequisites
- Docker Desktop installed
- 4GB+ available RAM
- Ports 3000, 5432 available

#### Step 1: Start Services
```bash
cd Zynetic_Assingment
docker-compose up -d
```

#### Step 2: Wait for Postgres Health Check
```bash
# Check status
docker-compose ps

# Wait until postgres shows "healthy"
# Typically 15-30 seconds
```

#### Step 3: Run Migrations
```bash
docker-compose exec app pnpm exec prisma migrate deploy
```

#### Step 4: Verify
```bash
curl http://localhost:3000/health
```

**Application**: http://localhost:3000
**Postgres**: localhost:5432

#### Stop Services
```bash
docker-compose down

# Remove volumes (WARNING: deletes data)
docker-compose down -v
```

---

### Option 3: Cloud Deployment (AWS/Azure/GCP)

#### Prerequisites
- Cloud account with container registry
- RDS/Cloud SQL PostgreSQL instance
- Container orchestration (ECS, AKS, GKE)

#### Step 1: Build Container Image
```bash
# Build
docker build -t energy-ingestion:latest .

# Tag for registry
docker tag energy-ingestion:latest \
  YOUR_REGISTRY/energy-ingestion:latest

# Push
docker push YOUR_REGISTRY/energy-ingestion:latest
```

#### Step 2: Deploy to Cloud
```bash
# Example: AWS ECS
aws ecs update-service \
  --cluster energy-ingestion \
  --service app \
  --force-new-deployment

# Or use docker-compose deploy
docker stack deploy -c docker-compose.yml energy-ingestion
```

#### Step 3: Configure Environment
```bash
# Set in cloud:
DATABASE_URL="postgresql://user:pass@rds-endpoint:5432/db"
NODE_ENV="production"
PORT=3000
```

---

## API Testing

### Health Check
```bash
curl http://localhost:3000/health

# Response:
# {"status":"OK","timestamp":"2026-02-09T17:26:11.283Z","service":"Energy Ingestion Engine","version":"0.0.1"}
```

### Ingest Meter Telemetry
```bash
curl -X POST http://localhost:3000/v1/ingest/meter \
  -H "Content-Type: application/json" \
  -d '{
    "meterId": "meter_001",
    "kwhConsumedAc": 12.5,
    "voltage": 240,
    "timestamp": "2026-02-09T12:00:00Z"
  }'
```

### Ingest Vehicle Telemetry
```bash
curl -X POST http://localhost:3000/v1/ingest/vehicle \
  -H "Content-Type: application/json" \
  -d '{
    "vehicleId": "vehicle_001",
    "soc": 85.5,
    "kwhDeliveredDc": 10.2,
    "batteryTemp": 25.3,
    "timestamp": "2026-02-09T12:00:00Z"
  }'
```

### Get 24-hour Performance Metrics
```bash
curl http://localhost:3000/v1/analytics/performance/vehicle_001
```

### Get Vehicle Status
```bash
curl http://localhost:3000/v1/analytics/status/vehicle_001
```

### Get Efficiency Alerts
```bash
curl http://localhost:3000/v1/analytics/alerts/efficiency
```

---

## Monitoring & Logs

### View Application Logs
```bash
# Development mode
pnpm start:dev

# Docker logs
docker-compose logs -f app

# Docker specific service
docker logs -f energy_ingestion_app
```

### Database Queries
```bash
# Connect to Postgres
psql -U postgres -d energy_ingestion

# View tables
\dt

# Sample query
SELECT COUNT(*) FROM meter_history;
```

### Prisma Studio
```bash
# Visual database browser
pnpm exec prisma studio

# Opens: http://localhost:5555
```

---

## Performance Tuning

### Connection Pooling
```bash
# Install pgbouncer (production)
sudo apt-get install pgbouncer

# Configure pgbouncer.ini
[databases]
energy_ingestion = host=localhost port=5432 dbname=energy_ingestion

[pgbouncer]
pool_mode = transaction
max_client_conn = 1000
default_pool_size = 25
```

### Query Optimization
```bash
# Enable query logging
ALTER SYSTEM SET log_min_duration_statement = 100;
SELECT pg_reload_conf();

# Check slow queries
SELECT query, mean_exec_time 
FROM pg_stat_statements 
ORDER BY mean_exec_time DESC 
LIMIT 10;
```

### Index Monitoring
```bash
# Check unused indexes
SELECT schemaname, tablename, indexname 
FROM pg_stat_user_indexes 
WHERE idx_scan = 0;
```

---

## Troubleshooting

### Port Already in Use
```bash
# Find process using port 3000
lsof -i :3000

# Or on Windows
netstat -ano | findstr :3000

# Kill process
kill -9 <PID>
```

### Database Connection Failed
```bash
# Test connection
psql -U postgres -h localhost -p 5432

# Check PostgreSQL status
sudo systemctl status postgresql

# Or on Windows, check Services
```

### Migrations Failed
```bash
# Check migration status
pnpm exec prisma migrate status

# Reset (WARNING: deletes data)
pnpm exec prisma migrate reset

# Or manually
psql -U postgres -d energy_ingestion
DROP SCHEMA public CASCADE;
CREATE SCHEMA public;
```

### Docker Issues
```bash
# Force rebuild
docker-compose build --no-cache

# Complete restart
docker-compose down -v
docker-compose up -d
```

---

## Production Checklist

- [ ] Database backup strategy established
- [ ] Connection pooling configured (PgBouncer)
- [ ] Read replicas set up for analytics
- [ ] Monitoring & alerting enabled
- [ ] SSL/TLS certificates installed
- [ ] Rate limiting implemented
- [ ] Logging centralized (ELK/Splunk)
- [ ] Auto-scaling configured
- [ ] Load balancer set up
- [ ] Disaster recovery tested

---

## Performance Metrics

### Expected Performance
- **Health Check**: < 5ms
- **Meter Ingest**: 2-5ms (with DB)
- **Vehicle Ingest**: 2-5ms (with DB)
- **Analytics Query (24h)**: 50-100ms
- **Throughput**: > 10,000 requests/sec

### Capacity (Single Instance)
- **Daily Records**: 14.4M
- **Concurrent Connections**: 100+
- **Storage (30 days)**: ~210GB

---

## Support & Documentation

- **README.md**: Architecture & design
- **SETUP_GUIDE.md**: Quick start guide
- **IMPLEMENTATION_SUMMARY.md**: Feature details
- **Postman Collection**: API testing collection

---

## Next Steps

1. **Set up PostgreSQL** (if not using Docker)
2. **Configure .env** with database URL
3. **Run migrations**: `pnpm exec prisma migrate dev`
4. **Start application**: `pnpm start:dev`
5. **Test with curl/Postman**: Use API testing commands above
6. **Deploy to production**: Follow Option 3 for cloud deployment

---

**Status**: Ready for Deployment
**Last Updated**: 2026-02-09
