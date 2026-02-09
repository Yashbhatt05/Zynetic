# Setup Scenarios & Examples

Different ways to set up the Energy Ingestion Engine depending on your environment.

## Scenario 1: First-Time Setup (Recommended)

Perfect for developers getting started with the project.

### Commands
```bash
# Linux/macOS
bash setup.sh

# Windows
setup.bat
```

### Choices During Setup
```
Environment: 1 (development)
Database Method: 1 (Docker Compose)
Auto-start: y (yes)
```

### Result
- .env created
- Dependencies installed
- PostgreSQL running in Docker
- Database migrated
- Application running on http://localhost:3000

**Time to Ready**: 5-10 minutes

---

## Scenario 2: Development with Local PostgreSQL

For developers who already have PostgreSQL installed.

### Prerequisites
```bash
# Ubuntu/Debian
sudo apt-get install postgresql postgresql-contrib

# macOS
brew install postgresql@16

# Windows
# Download from https://www.postgresql.org/download/windows/
```

### Commands
```bash
# Linux/macOS
bash setup.sh

# Windows
setup.bat
```

### Choices During Setup
```
Environment: 1 (development)
Database Method: 2 (Local PostgreSQL)
Database Host: localhost
Database Port: 5432
Database Name: energy_ingestion
Database User: postgres
Database Password: <your password>
Auto-start: y (yes)
```

### Result
- .env created with local connection
- Dependencies installed
- Database migrated
- Application running

**Time to Ready**: 3-5 minutes

---

## Scenario 3: Production Deployment (AWS RDS)

For deploying to production with a managed database.

### Prerequisites
- AWS account
- RDS PostgreSQL instance created (14 or higher)
- Connection string from RDS endpoint

### Setup
```bash
# Linux/macOS
bash setup.sh

# Windows
setup.bat
```

### Choices During Setup
```
Environment: 2 (production)
Database Method: 3 (Remote Database)
Connection String: postgresql://user:pass@my-rds-endpoint.amazonaws.com:5432/mydb
Application Port: 3000
Auto-start: n (no - we'll deploy with Docker)
```

### Then Deploy
```bash
# Build Docker image
docker build -t energy-ingestion:latest .

# Push to Amazon ECR
aws ecr get-login-password --region us-east-1 | docker login --username AWS --password-stdin 123456789.dkr.ecr.us-east-1.amazonaws.com
docker tag energy-ingestion:latest 123456789.dkr.ecr.us-east-1.amazonaws.com/energy-ingestion:latest
docker push 123456789.dkr.ecr.us-east-1.amazonaws.com/energy-ingestion:latest

# Deploy to ECS
aws ecs update-service --cluster energy-ingestion --service app --force-new-deployment
```

**Time to Ready**: 10-15 minutes (setup only)

---

## Scenario 4: Docker-Only Setup (No Manual Configuration)

For teams that want complete Docker control.

### Commands
```bash
# Linux/macOS
bash setup.sh

# Windows
setup.bat
```

### Choices
```
All questions → Press Enter (use defaults)
Auto-start: y
```

### Default Configuration
```
Environment: development
Port: 3000
Database: PostgreSQL in Docker
Host: localhost:5432
User: postgres
Password: password
```

### Result
```bash
# Everything in Docker
docker-compose ps

# You'll see:
# - PostgreSQL container running
# - Application container running
```

**Time to Ready**: 5-10 minutes

---

## Scenario 5: Testing on Different Ports

For running multiple instances on same machine.

### Commands
```bash
# Instance 1
bash setup.sh
# Choose Port: 3000

# Instance 2
bash setup.sh
# Choose Port: 3001

# Instance 3
bash setup.sh
# Choose Port: 3002
```

### Result
- Instance 1: http://localhost:3000
- Instance 2: http://localhost:3001
- Instance 3: http://localhost:3002

Each with separate .env files if needed.

**Time per instance**: 5-10 minutes

---

## Scenario 6: CI/CD Pipeline (GitHub Actions)

For automated testing during development.

### setup.yml
```yaml
name: Setup & Test

on: [push]

jobs:
  setup:
    runs-on: ubuntu-latest
    services:
      postgres:
        image: postgres:16
        env:
          POSTGRES_PASSWORD: password
          POSTGRES_DB: energy_ingestion
        options: >-
          --health-cmd pg_isready
          --health-interval 10s
          --health-timeout 5s
          --health-retries 5

    steps:
      - uses: actions/checkout@v3
      
      - name: Setup Node.js
        uses: actions/setup-node@v3
        with:
          node-version: '20'
      
      - name: Install pnpm
        run: npm install -g pnpm
      
      - name: Install dependencies
        run: pnpm install
      
      - name: Run migrations
        env:
          DATABASE_URL: postgresql://postgres:password@localhost:5432/energy_ingestion
        run: pnpm exec prisma migrate deploy
      
      - name: Build
        run: pnpm build
      
      - name: Run tests
        run: pnpm test
```

---

## Scenario 7: Manual Setup (If Script Fails)

### Step-by-Step

```bash
# 1. Clone or navigate to project
cd energy-ingestion-engine

# 2. Install Node.js (if needed)
node -v  # Check if already installed

# 3. Install pnpm
npm install -g pnpm

# 4. Create .env manually
cat > .env << EOF
NODE_ENV=development
PORT=3000
DATABASE_URL=postgresql://postgres:password@localhost:5432/energy_ingestion
DB_HOST=localhost
DB_PORT=5432
DB_NAME=energy_ingestion
DB_USER=postgres
LOG_LEVEL=info
EOF

# 5. Install dependencies
pnpm install

# 6. Start PostgreSQL (if using local)
# macOS with Homebrew:
brew services start postgresql@16

# Linux:
sudo systemctl start postgresql

# Windows:
# Start from Services or pgAdmin

# 7. Create database
psql -U postgres -c "CREATE DATABASE energy_ingestion;"

# 8. Run migrations
pnpm exec prisma migrate deploy

# 9. Build TypeScript
pnpm build

# 10. Start application
pnpm start:dev
```

---

## Scenario 8: Team Development

Multiple developers on same project.

### First Developer (Sets up repo)
```bash
bash setup.sh
# Fill in database details
# Commit .env.example (NOT .env)
git add .env.example
git commit -m "Add environment template"
git push
```

### Other Developers
```bash
# Clone project
git clone <repo>
cd project

# Run setup with project-specific config
bash setup.sh
# Choose same settings as first developer

# Result: Same environment for all developers
```

---

## Scenario 9: Docker Swarm Cluster

For multi-node deployments.

### Commands
```bash
# On manager node
docker swarm init

# Build and push to registry
docker build -t myregistry/energy-ingestion:1.0 .
docker push myregistry/energy-ingestion:1.0

# Deploy
docker stack deploy -c docker-compose.yml energy-ingestion
```

---

## Scenario 10: Kubernetes Deployment

For cloud-native deployments.

### helm/values.yaml
```yaml
image: myregistry/energy-ingestion:1.0
replicas: 3
database:
  url: postgresql://user:pass@postgres.default:5432/production
port: 8080
```

### Deploy
```bash
helm install energy-ingestion ./helm \
  -f helm/values.yaml \
  --namespace production
```

---

## Quick Comparison

| Scenario | Time | Complexity | Use Case |
|----------|------|-----------|----------|
| Automatic Setup | 5-10 min | Easy | Getting started |
| Local PostgreSQL | 3-5 min | Easy | Development |
| Production AWS | 10-15 min | Medium | Production |
| Docker Only | 5-10 min | Easy | Containerized |
| Manual Setup | 15-20 min | Hard | Troubleshooting |
| CI/CD Setup | 20-30 min | Medium | Automation |
| Team Setup | 5-10 min | Easy | Collaboration |
| Docker Swarm | 15-20 min | Hard | Clustering |
| Kubernetes | 20-30 min | Very Hard | Cloud-native |

---

## Recommended Path

### For Local Development
```
Start with: Scenario 1 (Automatic Setup)
→ Use: Docker or Local PostgreSQL
→ Time: 5-10 minutes
```

### For Team Development
```
Start with: Scenario 8 (Team Development)
→ Setup: Once per team
→ Time: 5-10 minutes per developer
```

### For Production
```
Start with: Scenario 3 (Production Deployment)
→ Database: AWS RDS / Azure Database
→ Container: Docker
→ Time: 10-15 minutes
```

---

**Choose the scenario that matches your environment and run setup once!**

All scenarios result in the same working project, just configured differently.
