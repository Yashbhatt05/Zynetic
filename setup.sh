#!/bin/bash

###############################################################################
# Energy Ingestion Engine - Complete Setup Script
# 
# This script sets up and configures the entire project in one command.
# It handles:
# - Prerequisite checks (Node.js, pnpm, Docker, PostgreSQL)
# - Interactive environment configuration
# - Dependency installation
# - Database setup and migrations
# - Project build
# - Service startup
#
# Usage: bash setup.sh
###############################################################################

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Log functions
log_info() {
    echo -e "${BLUE}ℹ${NC} $1"
}

log_success() {
    echo -e "${GREEN}[OK]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

log_warning() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

log_header() {
    echo ""
    echo -e "${BLUE}========================================${NC}"
    echo -e "${BLUE}$1${NC}"
    echo -e "${BLUE}========================================${NC}"
    echo ""
}

# Check if command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

###############################################################################
# Step 1: Banner and Welcome
###############################################################################

clear
log_header "Energy Ingestion Engine - Setup Wizard"
echo "Welcome! This script will set up your Energy Ingestion Engine."
echo "It will guide you through configuration and run everything needed."
echo ""

###############################################################################
# Step 2: Check Prerequisites
###############################################################################

log_header "Checking Prerequisites"

# Check Node.js
if command_exists node; then
    NODE_VERSION=$(node -v)
    log_success "Node.js installed: $NODE_VERSION"
else
    log_error "Node.js is not installed"
    echo "Please install Node.js 20+ from https://nodejs.org/"
    exit 1
fi

# Check pnpm
if command_exists pnpm; then
    PNPM_VERSION=$(pnpm -v)
    log_success "pnpm installed: $PNPM_VERSION"
else
    log_warning "pnpm not installed. Installing globally..."
    npm install -g pnpm
    log_success "pnpm installed"
fi

# Check Git (optional but recommended)
if command_exists git; then
    GIT_VERSION=$(git --version | awk '{print $3}')
    log_success "Git installed: $GIT_VERSION"
else
    log_warning "Git is not installed (optional but recommended)"
fi

echo ""

###############################################################################
# Step 3: Interactive Configuration
###############################################################################

log_header "Configuration"
echo "Please provide configuration details for your environment."
echo ""

# Environment
echo -e "${BLUE}Environment:${NC}"
echo "1) development (watch mode, debug enabled)"
echo "2) production (optimized, no debug)"
read -p "Select environment (1-2, default: 1): " ENV_CHOICE
case $ENV_CHOICE in
    2) NODE_ENV="production" ;;
    *) NODE_ENV="development" ;;
esac
log_success "Environment: $NODE_ENV"
echo ""

# Deployment Method
echo -e "${BLUE}Database Setup Method:${NC}"
echo "1) Docker Compose (easiest, auto-installs PostgreSQL)"
echo "2) Local PostgreSQL (you manage the database)"
echo "3) Remote Database (provide connection string)"
read -p "Select method (1-3, default: 1): " DB_METHOD
case $DB_METHOD in
    2) DB_SETUP="local" ;;
    3) DB_SETUP="remote" ;;
    *) DB_SETUP="docker" ;;
esac
log_success "Database method: $DB_SETUP"
echo ""

# Configure Database Connection
if [ "$DB_SETUP" = "docker" ]; then
    log_info "Docker will handle PostgreSQL setup automatically"
    read -p "Database name (default: energy_ingestion): " DB_NAME
    DB_NAME=${DB_NAME:-energy_ingestion}
    read -p "Database user (default: postgres): " DB_USER
    DB_USER=${DB_USER:-postgres}
    read -sp "Database password (default: password): " DB_PASS
    DB_PASS=${DB_PASS:-password}
    echo ""
    read -p "Database port (default: 5432): " DB_PORT
    DB_PORT=${DB_PORT:-5432}
    DB_HOST="localhost"
    DATABASE_URL="postgresql://${DB_USER}:${DB_PASS}@${DB_HOST}:${DB_PORT}/${DB_NAME}"
    
elif [ "$DB_SETUP" = "local" ]; then
    read -p "Database host (default: localhost): " DB_HOST
    DB_HOST=${DB_HOST:-localhost}
    read -p "Database port (default: 5432): " DB_PORT
    DB_PORT=${DB_PORT:-5432}
    read -p "Database name (default: energy_ingestion): " DB_NAME
    DB_NAME=${DB_NAME:-energy_ingestion}
    read -p "Database user (default: postgres): " DB_USER
    DB_USER=${DB_USER:-postgres}
    read -sp "Database password: " DB_PASS
    echo ""
    DATABASE_URL="postgresql://${DB_USER}:${DB_PASS}@${DB_HOST}:${DB_PORT}/${DB_NAME}"
    
else
    read -p "Enter your database connection string: " DATABASE_URL
fi

log_success "Database URL configured"
echo ""

# Application Port
read -p "Application port (default: 3000): " APP_PORT
APP_PORT=${APP_PORT:-3000}
log_success "Application port: $APP_PORT"
echo ""

###############################################################################
# Step 4: Create .env File
###############################################################################

log_header "Creating Environment Configuration"

cat > .env << EOF
# ============================================
# Energy Ingestion Engine Configuration
# Generated by setup.sh on $(date)
# ============================================

# Framework & Environment
NODE_ENV=$NODE_ENV
PORT=$APP_PORT

# Database Configuration
DATABASE_URL=$DATABASE_URL

# Database Details (for reference)
DB_HOST=$DB_HOST
DB_PORT=$DB_PORT
DB_NAME=$DB_NAME
DB_USER=$DB_USER

# Application Settings
SERVICE_NAME="Energy Ingestion Engine"
SERVICE_VERSION="0.0.1"

# Logging
LOG_LEVEL=info

# API Configuration
API_VERSION=v1

EOF

log_success ".env file created"
cat .env | grep -v "DB_PASS\|PASSWORD" || true
echo ""

###############################################################################
# Step 5: Install Dependencies
###############################################################################

log_header "Installing Dependencies"

if [ ! -d "node_modules" ]; then
    log_info "Installing project dependencies..."
    pnpm install
    log_success "Dependencies installed"
else
    log_info "node_modules already exists. Skipping installation."
fi
echo ""

###############################################################################
# Step 6: Database Setup
###############################################################################

log_header "Setting up Database"

if [ "$DB_SETUP" = "docker" ]; then
    log_info "Starting PostgreSQL with Docker..."
    
    if command_exists docker && command_exists docker-compose; then
        log_info "Starting Docker services..."
        docker-compose up -d postgres
        
        log_info "Waiting for PostgreSQL to be ready (30 seconds max)..."
        for i in {1..30}; do
            if docker-compose exec -T postgres pg_isready -U $DB_USER >/dev/null 2>&1; then
                log_success "PostgreSQL is ready!"
                break
            fi
            if [ $i -eq 30 ]; then
                log_error "PostgreSQL failed to start within 30 seconds"
                exit 1
            fi
            sleep 1
        done
    else
        log_error "Docker or Docker Compose is not installed"
        echo "Please install Docker Desktop from https://www.docker.com/products/docker-desktop"
        exit 1
    fi
    echo ""
fi

# Run Prisma migrations
log_info "Running database migrations..."
pnpm exec prisma migrate deploy 2>/dev/null || pnpm exec prisma migrate dev --name init

log_success "Database migrations completed"
echo ""

###############################################################################
# Step 7: Build Project
###############################################################################

log_header "Building Project"

log_info "Compiling TypeScript..."
pnpm build
log_success "Build completed"
echo ""

###############################################################################
# Step 8: Startup Options
###############################################################################

log_header "Setup Complete!"
echo ""
log_success "All setup steps completed successfully!"
echo ""
echo -e "${BLUE}Your application is ready to run.${NC}"
echo ""

# Start application
read -p "Start the application now? (y/n, default: y): " START_APP
START_APP=${START_APP:-y}

if [ "$START_APP" = "y" ] || [ "$START_APP" = "Y" ]; then
    log_header "Starting Application"
    echo ""
    
    if [ "$DB_SETUP" = "docker" ]; then
        log_info "Starting Docker services..."
        docker-compose up -d
        log_success "Docker services started"
        sleep 5
    fi
    
    log_info "Starting application..."
    log_info "Server will run on http://localhost:$APP_PORT"
    echo ""
    
    if [ "$NODE_ENV" = "production" ]; then
        pnpm start:prod
    else
        pnpm start:dev
    fi
else
    log_header "Setup Summary"
    echo ""
    echo -e "${GREEN}To start the application later, run:${NC}"
    echo ""
    
    if [ "$DB_SETUP" = "docker" ]; then
        echo "  # Start database"
        echo "  docker-compose up -d"
        echo ""
    fi
    
    if [ "$NODE_ENV" = "production" ]; then
        echo "  # Start application (production)"
        echo "  pnpm start:prod"
    else
        echo "  # Start application (development with watch mode)"
        echo "  pnpm start:dev"
    fi
    echo ""
    echo "Application will be available at: http://localhost:$APP_PORT"
    echo ""
    
    echo -e "${GREEN}Quick API Tests:${NC}"
    echo ""
    echo "  # Health check"
    echo "  curl http://localhost:$APP_PORT/health"
    echo ""
    echo "  # Ingest meter data"
    echo "  curl -X POST http://localhost:$APP_PORT/v1/ingest/meter \\"
    echo "    -H 'Content-Type: application/json' \\"
    echo "    -d '{\"meterId\":\"meter_001\",\"kwhConsumedAc\":12.5,\"voltage\":240,\"timestamp\":\"2026-02-09T12:00:00Z\"}'"
    echo ""
    echo "  # Get performance metrics"
    echo "  curl http://localhost:$APP_PORT/v1/analytics/performance/vehicle_001"
    echo ""
fi

###############################################################################
# Step 9: Cleanup and Exit
###############################################################################

log_header "Setup Completed"
echo ""
log_success "Energy Ingestion Engine is ready!"
echo ""
echo -e "${GREEN}Documentation:${NC}"
echo "  - README.md - Architecture & API documentation"
echo "  - SETUP_GUIDE.md - Quick start guide"
echo "  - DEPLOYMENT.md - Deployment instructions"
echo "  - IMPLEMENTATION_SUMMARY.md - Implementation details"
echo ""
echo -e "${GREEN}Database Tools:${NC}"
echo "  # View database with Prisma Studio"
echo "  pnpm exec prisma studio"
echo ""
echo -e "${GREEN}Development Commands:${NC}"
echo "  - pnpm start:dev - Development mode with auto-reload"
echo "  - pnpm build - Compile project"
echo "  - pnpm test - Run unit tests"
echo "  - pnpm test:e2e - Run E2E tests"
echo "  - pnpm lint - Lint code"
echo ""
