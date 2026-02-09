# How Setup Works

This document explains the automated setup process.

## Single Command Setup

```bash
# Linux/macOS
bash setup.sh

# Windows
setup.bat
```

## Setup Flow

```
┌─────────────────────────────────────────────────────────┐
│  1. Check Prerequisites                                 │
│  ├─ Node.js 20+                                        │
│  ├─ pnpm (auto-install if missing)                    │
│  ├─ Git (optional)                                    │
│  └─ Docker (if choosing Docker method)                │
└─────────────────────────────────────────────────────────┘
                      ↓
┌─────────────────────────────────────────────────────────┐
│  2. Interactive Configuration                           │
│  ├─ Environment (dev/prod)                            │
│  ├─ Database method (docker/local/remote)             │
│  ├─ Database credentials                              │
│  └─ Application port                                  │
└─────────────────────────────────────────────────────────┘
                      ↓
┌─────────────────────────────────────────────────────────┐
│  3. Create .env File                                    │
│  └─ Stores all configuration                           │
└─────────────────────────────────────────────────────────┘
                      ↓
┌─────────────────────────────────────────────────────────┐
│  4. Install Dependencies                                │
│  └─ pnpm install                                       │
└─────────────────────────────────────────────────────────┘
                      ↓
┌─────────────────────────────────────────────────────────┐
│  5. Database Setup                                      │
│  ├─ If Docker: Start PostgreSQL container             │
│  └─ If Local:  Connect to existing database           │
└─────────────────────────────────────────────────────────┘
                      ↓
┌─────────────────────────────────────────────────────────┐
│  6. Run Migrations                                      │
│  └─ Create database schema                             │
└─────────────────────────────────────────────────────────┘
                      ↓
┌─────────────────────────────────────────────────────────┐
│  7. Build Project                                       │
│  └─ Compile TypeScript → dist/                         │
└─────────────────────────────────────────────────────────┘
                      ↓
┌─────────────────────────────────────────────────────────┐
│  8. Ask User: Start Now?                                │
│  ├─ Yes → Start application & open localhost:3000     │
│  └─ No  → Display manual start commands               │
└─────────────────────────────────────────────────────────┘
```

## What You Need

### Before Running Setup

- **Node.js 20+** (download from https://nodejs.org)
- **Git** (optional, for version control)

That's it! Everything else is handled:
- pnpm installed automatically
- Docker/PostgreSQL optional (choose in setup)
- Dependencies installed automatically
- Database created automatically
- Project built automatically

### After Setup

Your project is ready to:
- Accept API requests
- Ingest meter/vehicle data
- Run analytics queries
- Be deployed to production

## Environment Variables Created

The setup script creates a `.env` file with your configuration:

```properties
NODE_ENV=development              # Your chosen environment
PORT=3000                         # Your chosen port
DATABASE_URL=postgresql://...     # Your connection string
DB_HOST=localhost                 # Database host
DB_PORT=5432                      # Database port
DB_NAME=energy_ingestion          # Database name
DB_USER=postgres                  # Database user
SERVICE_NAME=Energy...            # Application name
LOG_LEVEL=info                    # Logging level
API_VERSION=v1                    # API version
```

The file is automatically created during setup based on your answers.

## Database Method Comparison

| Method | Easiest | Requires | Setup Time |
|--------|---------|----------|-----------|
| **Docker** | Yes | Docker Desktop | 2-3 min |
| **Local** | No | PostgreSQL installed | 1-2 min |
| **Remote** | Maybe | Connection string | 30 sec |

### Docker Method (Recommended)
- Script handles everything
- Automatic cleanup with `docker-compose down -v`
- Best for testing/CI

### Local Method
- You manage PostgreSQL installation
- More control over database
- Good for development

### Remote Method
- Connect to cloud database (RDS, Azure)
- No local database needed
- Ready for production

## Getting Started in 3 Steps

```bash
# Step 1: Run setup (answer questions interactively)
bash setup.sh          # macOS/Linux
setup.bat             # Windows

# Step 2: Wait for setup to complete (5-10 minutes)
# The script will show progress and optional auto-start

# Step 3: Test the API
curl http://localhost:3000/health
```

## Troubleshooting Setup

### "Node.js is not installed"
- Download from https://nodejs.org
- Install with default settings
- Restart terminal after installation

### "Docker is not installed"
- Download Docker Desktop from https://www.docker.com
- Install with default settings
- Restart your computer

### Setup hangs at "Waiting for PostgreSQL"
- Manually start Docker: `docker-compose up -d postgres`
- Then run remaining setup steps manually

### "pnpm: command not found"
- Install globally: `npm install -g pnpm`
- Or restart terminal after script installs it

## Manual Setup (If Script Fails)

```bash
# 1. Install dependencies
pnpm install

# 2. Create .env with your config
echo "DATABASE_URL=postgresql://user:pass@host:5432/db" > .env
echo "NODE_ENV=development" >> .env
echo "PORT=3000" >> .env

# 3. Run migrations
pnpm exec prisma migrate dev --name init

# 4. Build
pnpm build

# 5. Start
pnpm start:dev
```

## After Successful Setup

Application running on http://localhost:3000
Health endpoint: http://localhost:3000/health
Ingestion endpoints ready
Analytics queries working
Database schema created
.env file configured
Ready for development/deployment  

## Next Steps

1. Read [README.md](README.md) - Understand architecture
2. Try API - Use curl commands from [QUICKSTART.md](QUICKSTART.md)
3. Deploy - Follow [DEPLOYMENT.md](DEPLOYMENT.md)
4. Develop - Use `pnpm start:dev` for hot reload

---

**Total Setup Time**: 5-10 minutes
**Difficulty**: Easy (fully automated)
**Support**: See documentation files
