# Quick Setup Guide

One-command setup for the Energy Ingestion Engine project.

## Prerequisites

Before running setup, ensure you have:
- **Node.js 20+** (https://nodejs.org/)
- **pnpm** (will be installed automatically if missing)
- **Docker** (required only for docker-compose method)
- **PostgreSQL** (required only for local database method)

## Setup Instructions

### Linux/macOS

```bash
bash setup.sh
```

### Windows

```cmd
setup.bat
```

## Setup Wizard

The setup script will interactively ask you for:

1. **Environment**
   - Development (with hot reload & debugging)
   - Production (optimized build)

2. **Database Setup Method**
   - **Docker Compose** (easiest - auto-manages PostgreSQL)
   - **Local PostgreSQL** (you manage the database)
   - **Remote Database** (provide connection string)

3. **Database Details** (if not using remote)
   - Database name
   - Database user
   - Database password
   - Database port

4. **Application Port**
   - Default: 3000

5. **Auto-start**
   - Choose whether to start the application immediately

## What the Script Does

- Checks for Node.js and pnpm  
- Creates .env configuration file  
- Installs dependencies  
- Sets up PostgreSQL (if using Docker)  
- Runs database migrations  
- Builds the TypeScript project  
- Optionally starts the application  

## During Setup

The script creates your `.env` file with your configuration:

```
NODE_ENV=development
PORT=3000
DATABASE_URL=postgresql://user:pass@localhost:5432/energy_ingestion
...
```

**Note:** Your password is NOT displayed in console for security.

## After Setup

### Application Running

If you chose to auto-start:
- Open http://localhost:3000/health
- The application is ready for API calls

### Manual Start Later

#### With Docker (if set up with Docker method)
```bash
# Start services
docker-compose up -d

# Start application
pnpm start:dev
```

#### Without Docker (if set up with local database)
```bash
# Ensure PostgreSQL is running, then:
pnpm start:dev
```

## Testing the API

### Health Check
```bash
curl http://localhost:3000/health
```

### Ingest Meter Data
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

### Ingest Vehicle Data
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

### Get Performance Metrics
```bash
curl http://localhost:3000/v1/analytics/performance/vehicle_001
```

## Common Issues

### Port 3000 Already in Use
Edit `.env` and change `PORT=3001` (or any available port)

### Docker Connection Failed
- Ensure Docker Desktop is running
- Check `docker-compose logs postgres`

### Database Migration Error
```bash
# Reset database (WARNING: deletes all data)
pnpm exec prisma migrate reset
```

### Node not found
Ensure Node.js is in your PATH. Restart your terminal if you just installed it.

## Directory Structure After Setup

```
project/
├── .env                          ← Your configuration (auto-created)
├── node_modules/                 ← Dependencies (auto-installed)
├── src/
│   ├── ingestion/               ← Meter & Vehicle ingestion
│   ├── analytics/               ← Performance metrics
│   └── ...
├── dist/                        ← Compiled TypeScript
├── prisma/
│   ├── schema.prisma            ← Database schema
│   └── migrations/              ← Auto-generated
└── docker-compose.yml           ← For Docker method
```

## Next Steps

1. Setup complete
2. Read [README.md](README.md) for architecture details
3. 🧪 Use Postman collection for API testing
4. 🗄️ View database: `pnpm exec prisma studio`
5. Deploy to production (see [DEPLOYMENT.md](DEPLOYMENT.md))

## Additional Documentation

- **README.md** - Full project documentation
- **SETUP_GUIDE.md** - Detailed setup guide
- **DEPLOYMENT.md** - Production deployment
- **IMPLEMENTATION_SUMMARY.md** - Feature details

## Development Commands

```bash
pnpm start:dev      # Development with hot reload
pnpm build          # Build project
pnpm test           # Run unit tests
pnpm test:e2e       # Run E2E tests
pnpm lint           # Lint code
pnpm format         # Format code
```

## Database Management

```bash
# View database with visual UI
pnpm exec prisma studio

# Check migration status
pnpm exec prisma migrate status

# Create new migration
pnpm exec prisma migrate dev --name <migration_name>

# Reset database (WARNING: DELETES ALL DATA)
pnpm exec prisma migrate reset
```

## Need Help?

Check the [DEPLOYMENT.md](DEPLOYMENT.md) for troubleshooting and advanced configuration.

---

**Status**: Ready to deploy  
**Last Updated**: 2026-02-09
