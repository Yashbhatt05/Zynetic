# Energy Ingestion Engine

A high-scale, distributed telemetry ingestion and analytics platform for managing 10,000+ Smart Meters and EV Fleets. Built with NestJS, PostgreSQL, and Prisma.

## Overview

The Energy Ingestion Engine processes real-time data streams from two independent hardware sources:

- **Smart Meters (Grid Side)**: Measure AC power consumption (kWhConsumedAc)
- **EV Chargers & Vehicles (Vehicle Side)**: Report DC power delivery (kWhDeliveredDc) and battery state of charge (SoC)

The system correlates these streams to provide real-time insights into power efficiency and detect anomalies (efficiency < 85% indicates potential hardware faults).

### Capacity & Scalability

- **Daily Throughput**: 14.4M records (10,000 devices × 2 streams × 60-second intervals)
- **Architecture**: Dual-store strategy optimized for 1M+ concurrent telemetry writes and sub-second analytical queries

## Architecture

### Data Strategy: Dual-Store Pattern

The system implements a **Hot/Cold Data Separation** strategy for optimal performance at scale:

#### Operational Store (Hot)
- **Tables**: `Meter`, `Vehicle`
- **Strategy**: UPSERT (atomic updates)
- **Use Case**: Live dashboards, real-time status queries
- **Query Pattern**: Single device lookup by ID
- **Performance**: < 10ms response time (indexed on `meterId`, `vehicleId`)

#### Historical Store (Cold)
- **Tables**: `MeterHistory`, `VehicleHistory`
- **Strategy**: Append-only INSERT
- **Use Case**: Long-term reporting, 24-hour performance analytics
- **Query Pattern**: Range queries by timestamp
- **Performance**: < 100ms for 24-hour aggregations (indexed on `timestamp`, `meterId`, `vehicleId`)

### Why This Design?

1. **Write Efficiency**: UPSERT on small operational tables is O(1) for device state updates
2. **Read Efficiency**: Historical queries use indexed range scans, not full table scans
3. **Audit Trail**: Immutable history preserves all data points for compliance and analysis
4. **Scalability**: Operational tables stay small (1 row per device); historical tables are indexed and can be partitioned by date

### Data Correlation

The analytics engine correlates meter and vehicle data by:
1. Querying the **24-hour historical window** using indexed timestamp ranges
2. Aggregating all meter readings (AC power in) and vehicle readings (DC power out)
3. Computing efficiency ratio: `(Total DC / Total AC) × 100`
4. Alerting when efficiency drops below 85% (indicates conversion loss or hardware fault)

## Project Structure

```
src/
├── app.controller.ts        # Health check endpoint
├── app.service.ts           # Application service
├── app.module.ts            # Root module
├── main.ts                  # Application bootstrap
├── prisma.service.ts        # Prisma ORM client
├── ingestion/
│   ├── ingestion.module.ts
│   ├── ingestion.controller.ts   # POST /v1/ingest/meter, /v1/ingest/vehicle
│   ├── meter.service.ts
│   └── vehicle.service.ts
├── analytics/
│   ├── analytics.module.ts
│   ├── analytics.controller.ts   # GET /v1/analytics/performance/:vehicleId
│   └── analytics.service.ts
prisma/
├── schema.prisma            # Database schema with Hot/Cold tables
└── migrations/              # Automatic migrations

docker-compose.yml           # PostgreSQL + Application services
Dockerfile                   # Container image
```

## API Endpoints

### Ingestion Endpoints

#### Ingest Meter Telemetry
```http
POST /v1/ingest/meter
Content-Type: application/json

{
  "meterId": "meter_001",
  "kwhConsumedAc": 12.5,
  "voltage": 240,
  "timestamp": "2024-02-09T12:00:00Z"
}
```

#### Ingest Vehicle Telemetry
```http
POST /v1/ingest/vehicle
Content-Type: application/json

{
  "vehicleId": "vehicle_001",
  "soc": 85.5,
  "kwhDeliveredDc": 10.2,
  "batteryTemp": 25.3,
  "timestamp": "2024-02-09T12:00:00Z"
}
```

### Analytics Endpoints

#### Get 24-Hour Performance Metrics
```http
GET /v1/analytics/performance/vehicle_001

Response:
{
  "success": true,
  "data": {
    "vehicleId": "vehicle_001",
    "totalEnergyConsumedAc": 250.5,
    "totalEnergyDeliveredDc": 220.3,
    "efficiencyRatio": 87.95,
    "averageBatteryTemp": 24.8,
    "sampleCount": 1440,
    "timeRange": {
      "startTime": "2024-02-08T12:00:00Z",
      "endTime": "2024-02-09T12:00:00Z"
    }
  }
}
```

#### Get Vehicle Status (Current)
```http
GET /v1/analytics/status/vehicle_001
```

#### Get Efficiency Alerts
```http
GET /v1/analytics/alerts/efficiency

Response: List of vehicles with efficiency < 85%
```

### Health Check
```http
GET /health
```

## Setup & Installation

### Prerequisites
- Node.js 20+
- PostgreSQL 16+ (or use Docker)
- pnpm

### Local Development

1. **Install dependencies**
   ```bash
   pnpm install
   ```

2. **Configure environment**
   ```bash
   # .env file
   DATABASE_URL="postgresql://postgres:password@localhost:5432/energy_ingestion"
   NODE_ENV="development"
   PORT=3000
   ```

3. **Start PostgreSQL (Docker)**
   ```bash
   docker-compose up -d postgres
   ```

4. **Run Prisma migrations**
   ```bash
   pnpm exec prisma migrate dev --name init
   ```

5. **Start development server**
   ```bash
   pnpm start:dev
   ```

### Running with Docker Compose

```bash
# Start both PostgreSQL and application
docker-compose up

# Initial migration (one-time)
docker-compose exec app pnpm exec prisma migrate deploy
```

The application will be available at `http://localhost:3000`

## Running Tests

```bash
# Unit tests
pnpm test

# Watch mode
pnpm test:watch

# Coverage
pnpm test:cov

# E2E tests
pnpm test:e2e
```

## Performance Optimization

### Database Indexes

The schema includes strategic indexes to prevent full table scans:

```sql
-- Operational queries (milliseconds)
Meter: INDEX [meterId], [timestamp]
Vehicle: INDEX [vehicleId], [timestamp]

-- Historical analytics (< 100ms for 24-hour windows)
MeterHistory: INDEX [meterId, timestamp, createdAt]
VehicleHistory: INDEX [vehicleId, timestamp, createdAt]
```

### Scaling Considerations

For handling 14.4M daily records:

1. **Partitioning**: Historical tables can be partitioned by date/month
   ```sql
   ALTER TABLE meter_history
   PARTITION BY RANGE (YEAR(timestamp), MONTH(timestamp))
   ```

2. **Connection Pooling**: Use PgBouncer for connection management
   ```bash
   # In production, set pool size: DATABASE_URL with ?schema=public
   ```

3. **Read Replicas**: Analytical queries can execute on read-only replicas

4. **Archival**: Move data older than 1 year to cold storage

## Data Flow

```
Smart Meter / EV Charger
         ↓
POST /v1/ingest/meter or /v1/ingest/vehicle
         ↓
[Validation & Business Logic]
         ↓
┌─────────────────────────────┐
│ UPSERT to Meter/Vehicle     │ (Operational Hot Store)
│ INSERT to MeterHistory/     │ (Historical Cold Store)
│ VehicleHistory              │
└─────────────────────────────┘
         ↓
GET /v1/analytics/performance/:vehicleId
         ↓
[Query MeterHistory & VehicleHistory with indexed range scan]
         ↓
[Correlate and compute efficiency metrics]
         ↓
Response: 24-hour summary with efficiency ratio
```

## Configuration

### Environment Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `DATABASE_URL` | - | PostgreSQL connection string |
| `NODE_ENV` | development | Runtime environment |
| `PORT` | 3000 | Server port |

## Troubleshooting

### Database Connection Issues
```bash
# Check if PostgreSQL is running
docker-compose ps

# View logs
docker-compose logs postgres
```

### Migration Errors
```bash
# Reset database (WARNING: Deletes all data)
pnpm exec prisma migrate reset

# Check migration status
pnpm exec prisma migrate status
```

### Schema Sync Issues
```bash
# Regenerate Prisma client
pnpm exec prisma generate
```

## Production Deployment

1. **Build Docker image**
   ```bash
   docker build -t energy-ingestion:latest .
   ```

2. **Run with production environment**
   ```bash
   docker run \
     -e DATABASE_URL="postgresql://<prod-db>" \
     -e NODE_ENV=production \
     -p 3000:3000 \
     energy-ingestion:latest
   ```

3. **Enable query logging** (PostgreSQL)
   ```sql
   SET log_min_duration_statement = 100; -- Log queries > 100ms
   ```

## License

MIT
