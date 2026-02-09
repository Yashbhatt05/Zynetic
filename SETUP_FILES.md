# Setup Files Summary

Complete one-command setup for Energy Ingestion Engine on any machine.

## Files Provided

### Setup Scripts (Choose your OS)

| File | OS | How to Use |
|------|----|----|
| **setup.sh** | Linux/macOS | `bash setup.sh` |
| **setup.bat** | Windows | `setup.bat` |

Both scripts:
- Check prerequisites
- Ask for configuration interactively
- Create .env file automatically
- Install dependencies
- Build project
- Optionally start application

### Documentation Files

| File | Purpose | Read Time |
|------|---------|----------|
| **GETTING_STARTED.md** | Absolute quickest way to start | 2 min |
| **QUICKSTART.md** | Quick start guide with examples | 5 min |
| **README.md** | Full architecture & design | 15 min |
| **REQUIREMENTS.md** | System requirements & specifications | 10 min |
| **SETUP_SCENARIOS.md** | Different setup methods & examples | 10 min |
| **HOW_SETUP_WORKS.md** | How the setup process works | 5 min |
| **DEPLOYMENT.md** | Production deployment guide | 15 min |
| **IMPLEMENTATION_SUMMARY.md** | Feature & implementation details | 10 min |

---

## Quick Start - 3 Steps

### Step 1: Run Setup
```bash
# Linux/macOS
bash setup.sh

# Windows
setup.bat
```

### Step 2: Answer Questions
```
- Environment? (Press Enter for development)
- Database? (Press Enter for Docker)
- Password? (Press Enter or enter password)
- Start now? (Type 'y' and press Enter)
```

### Step 3: Test API
```bash
curl http://localhost:3000/health
```

**Total time: 5-10 minutes**

---

## What Each Setup Script Does

### setup.sh & setup.bat

1. **Check Prerequisites**
   - Node.js 20+
   - pnpm (auto-install if needed)
   - Docker (optional)

2. **Interactive Configuration**
   - Ask for environment (dev/prod)
   - Ask for database method (docker/local/remote)
   - Ask for database credentials
   - Ask for application port

3. **Create .env File**
   - Stores all your configuration
   - You never edit it manually
   - Secure (password not in console)

4. **Install Dependencies**
   - `pnpm install`
   - Downloads all npm packages

5. **Setup Database**
   - If Docker: Starts PostgreSQL container
   - If Local: Connects to existing database

6. **Run Migrations**
   - Creates database schema
   - Ready for data

7. **Build Project**
   - Compiles TypeScript
   - Generates JavaScript

8. **Optional Auto-start**
   - Starts application on port 3000
   - Or shows manual commands

---

## Configuration During Setup

The setup script will ask for:

```
1. Environment
   ├─ development (watch mode, debugging)
   └─ production (optimized, no debug)

2. Database Method
   ├─ Docker Compose (easiest)
   ├─ Local PostgreSQL (you manage)
   └─ Remote Database (cloud connection)

3. Database Details (if not remote)
   ├─ Database name
   ├─ Database user
   ├─ Database password
   └─ Database port

4. Application Port
   └─ Default: 3000

5. Start Application?
   ├─ Yes (starts now)
   └─ No (shows manual commands)
```

---

## After Setup

### Application Running
```
- Health endpoint: http://localhost:3000/health
- Meter ingestion: POST /v1/ingest/meter
- Vehicle ingestion: POST /v1/ingest/vehicle
- Analytics: GET /v1/analytics/performance/:vehicleId
```

### .env File Created
```properties
NODE_ENV=development
PORT=3000
DATABASE_URL=postgresql://...
DB_HOST=localhost
DB_PORT=5432
DB_NAME=energy_ingestion
DB_USER=postgres
LOG_LEVEL=info
```

### Ready to Use
```bash
# Development with hot reload
pnpm start:dev

# Production optimized
pnpm start:prod

# View database
pnpm exec prisma studio
```

---

## Different Setups

### Setup 1: Automatic (Recommended)
```bash
bash setup.sh
# Accept all defaults by pressing Enter
# Auto-starts with Docker
```

### Setup 2: Custom Configuration
```bash
bash setup.sh
# Enter your own choices
# database host, port, credentials, etc.
```

### Setup 3: Production AWS
```bash
bash setup.sh
# Environment: production
# Database Method: remote
# Connection String: <your AWS RDS connection>
```

### Setup 4: Manual (If script fails)
```bash
# See manual setup in DEPLOYMENT.md
# Step-by-step commands provided
```

---

## Troubleshooting

### "bash: setup.sh: Permission denied"
```bash
chmod +x setup.sh
bash setup.sh
```

### "Node is not found"
- Install Node.js from https://nodejs.org/
- Restart terminal after installation

### "Docker is not running"
- Start Docker Desktop
- Or use local PostgreSQL instead

### "Port 3000 already in use"
- Edit `.env` and change `PORT=3001`
- Restart application

### More troubleshooting
See: [DEPLOYMENT.md](DEPLOYMENT.md#Troubleshooting)

---

## File Organization

```
project/
├── setup.sh                      ← Run this (macOS/Linux)
├── setup.bat                     ← Run this (Windows)
├── .env                          ← Auto-created (DO NOT COMMIT)
├── GETTING_STARTED.md           ← Start here (fastest)
├── QUICKSTART.md                ← Quick reference
├── README.md                    ← Full documentation
├── REQUIREMENTS.md              ← System requirements
├── SETUP_SCENARIOS.md           ← Different setups
├── HOW_SETUP_WORKS.md           ← How setup works
├── DEPLOYMENT.md                ← Deploy to production
├── IMPLEMENTATION_SUMMARY.md    ← Implementation details
├── src/                         ← Application code
├── prisma/                      ← Database schema
├── docker-compose.yml           ← Docker configuration
└── Dockerfile                   ← Container image
```

---

## Environment Variable Details

The setup creates `.env` with:

```properties
# Framework
NODE_ENV=<development|production>
PORT=<your chosen port>

# Database
DATABASE_URL=<auto-configured>
DB_HOST=<database host>
DB_PORT=<database port>
DB_NAME=<database name>
DB_USER=<database user>

# Application
SERVICE_NAME=Energy Ingestion Engine
SERVICE_VERSION=0.0.1
LOG_LEVEL=info
API_VERSION=v1
```

---

## Deployment Methods

After setup, deployment options:

### Docker (Easiest)
```bash
docker-compose up -d
```

### Local Development
```bash
pnpm start:dev
```

### Production Server
```bash
pnpm build
pnpm start:prod
```

### Cloud Container
```bash
docker build -t energy-ingestion:latest .
docker push <registry>/energy-ingestion:latest
```

---

## Success Checklist

After running setup:

- [ ] Setup script completed
- [ ] .env file created
- [ ] Dependencies installed
- [ ] Database connected
- [ ] Migrations ran successfully
- [ ] Application started
- [ ] Health endpoint responds
- [ ] API ready for requests

---

## Platform-Specific Notes

### Windows
- Use `setup.bat` (not PowerShell)
- Requires Node.js installed
- Docker Desktop recommended

### macOS
- Use `setup.sh`
- Works with M1/M2 Apple Silicon
- Homebrew: `brew install node`

### Linux
- Use `setup.sh`
- Tested on Ubuntu 20.04+
- Install Node.js via package manager

---

## Support Resources

**Documentation**: See files listed above  
🐛 **Troubleshooting**: [DEPLOYMENT.md](DEPLOYMENT.md#Troubleshooting)  
❓ **FAQ**: [SETUP_SCENARIOS.md](SETUP_SCENARIOS.md)  
**Architecture**: [README.md](README.md)  

---

## Next After Setup

1. **Setup complete** - Application running
2. **Learn it** - Read [README.md](README.md)
3. 🧪 **Test it** - Use [QUICKSTART.md](QUICKSTART.md)
4. **Deploy it** - Follow [DEPLOYMENT.md](DEPLOYMENT.md)
5. **Develop it** - Use `pnpm start:dev`

---

## One-Line Commands

```bash
# Fastest possible start
bash setup.sh

# All defaults, no questions
# Just press Enter for everything

# Result: Application running at http://localhost:3000
```

---

**Status**: Ready to deploy  
**Total Setup Time**: 5-10 minutes  
**Difficulty**: Easy (fully automated)

Just run setup.sh or setup.bat and follow the prompts!
