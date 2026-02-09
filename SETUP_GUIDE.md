# Energy Ingestion Engine - Setup Guide

## Quick Start with Docker Compose

### 1. Prerequisites
- Docker Desktop installed
- Docker Compose installed (included with Docker Desktop)

### 2. Start the Services

```bash
# Navigate to project root
cd Zynetic_Assingment

# Start PostgreSQL and Application
docker-compose up

# In another terminal, run migrations (first time only)
docker-compose exec app pnpm exec prisma migrate dev --name init
```

### 3. Verify Services

The application will be running at: `http://localhost:3000`

Check health:
```bash
curl http://localhost:3000/health
```

### 4. Test the API

Use the provided test script:
```bash
bash test-api.sh
```

Or use curl directly:

#### Ingest Meter Telemetry
```bash
curl -X POST http://localhost:3000/v1/ingest/meter \
  -H "Content-Type: application/json" \
  -d '{
    "meterId": "meter_001",
    "kwhConsumedAc": 12.5,
    "voltage": 240,
    "timestamp": "2024-02-09T12:00:00Z"
  }'
```

#### Ingest Vehicle Telemetry
```bash
curl -X POST http://localhost:3000/v1/ingest/vehicle \
  -H "Content-Type: application/json" \
  -d '{
    "vehicleId": "vehicle_001",
    "soc": 85.5,
    "kwhDeliveredDc": 10.2,
    "batteryTemp": 25.3,
    "timestamp": "2024-02-09T12:00:00Z"
  }'
```

#### Get 24-hour Performance Metrics
```bash
curl http://localhost:3000/v1/analytics/performance/vehicle_001
```

### 5. View Database

Access Prisma Studio to browse the database:
```bash
docker-compose exec app pnpm exec prisma studio
```

Then open: http://localhost:5555

### 6. Stop Services

```bash
docker-compose down

# To remove volumes (reset database)
docker-compose down -v
```

## Local Development (Without Docker)

### 1. Prerequisites
- Node.js 20+
- PostgreSQL 16+
- pnpm

### 2. Setup

```bash
# Install dependencies
pnpm install

# Configure database connection
cat > .env << EOF
DATABASE_URL="postgresql://postgres:password@localhost:5432/energy_ingestion"
NODE_ENV="development"
PORT=3000
EOF

# Create database
createdb energy_ingestion

# Run migrations
pnpm exec prisma migrate dev --name init

# Start development server
pnpm start:dev
```

### 3. Testing

```bash
# Unit tests
pnpm test

# E2E tests
pnpm test:e2e

# Watch mode
pnpm test:watch
```

## Troubleshooting

### Docker Issues

#### PostgreSQL won't start
```bash
# Check logs
docker-compose logs postgres

# Rebuild image
docker-compose down
docker-compose build --no-cache
docker-compose up
```

#### Port already in use
```bash
# Change ports in docker-compose.yml, e.g.,
# postgres: 5433:5432
# app: 3001:3000
```

### Database Migration Issues

```bash
# Check migration status
pnpm exec prisma migrate status

# Reset database (WARNING: Deletes all data)
pnpm exec prisma migrate reset

# Generate client
pnpm exec prisma generate
```

### Application Won't Start

```bash
# Clear build
rm -rf dist node_modules/.prisma

# Rebuild
pnpm build

# Check for TypeScript errors
pnpm lint
```

## Performance Testing

### Load Generation (Example)

```bash
# Install Apache Bench
# macOS: brew install httpd
# Ubuntu: sudo apt-get install apache2-utils
# Windows: Use ApacheBench from Apache distribution

# Test ingest endpoint (100 requests, 10 concurrent)
ab -n 100 -c 10 -p payload.json -T application/json http://localhost:3000/v1/ingest/meter

# Test analytics endpoint (50 requests)
ab -n 50 -c 5 http://localhost:3000/v1/analytics/performance/vehicle_001
```

## Next Steps

1. **Deploy to Production**
   - Set up Cloud PostgreSQL (AWS RDS, Azure Database, etc.)
   - Deploy with Docker to container orchestration (Kubernetes, Docker Swarm)
   - Enable monitoring and logging

2. **Scale the System**
   - Add connection pooling (PgBouncer)
   - Set up read replicas for analytics
   - Implement table partitioning for historical data

3. **Add More Features**
   - Real-time WebSocket connections for live streaming
   - Advanced analytics (predictions, anomaly detection)
   - Mobile app integration
