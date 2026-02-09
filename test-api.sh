#!/bin/bash

# Energy Ingestion Engine - API Test Script
# This script demonstrates the complete data flow of the energy ingestion system

BASE_URL="http://localhost:3000"

echo "=========================================="
echo "Energy Ingestion Engine - API Test"
echo "=========================================="
echo ""

# Health Check
echo "1. Testing Health Check..."
curl -s -X GET "$BASE_URL/health" | jq .
echo ""
echo ""

# Ingest Meter Data (1-minute intervals over 24 hours = 1440 data points)
echo "2. Ingesting Meter Telemetry..."
for i in {0..5}; do
  TIMESTAMP=$(date -d "-$((i * 60)) minutes" -u +"%Y-%m-%dT%H:%M:%SZ")
  curl -s -X POST "$BASE_URL/v1/ingest/meter" \
    -H "Content-Type: application/json" \
    -d "{
      \"meterId\": \"meter_001\",
      \"kwhConsumedAc\": $((10 + i)),
      \"voltage\": 240,
      \"timestamp\": \"$TIMESTAMP\"
    }" | jq .
  echo ""
done
echo ""

# Ingest Vehicle Data
echo "3. Ingesting Vehicle Telemetry..."
for i in {0..5}; do
  TIMESTAMP=$(date -d "-$((i * 60)) minutes" -u +"%Y-%m-%dT%H:%M:%SZ")
  SOC=$((85 - i * 2))
  KWH_DC=$((8 + i))
  curl -s -X POST "$BASE_URL/v1/ingest/vehicle" \
    -H "Content-Type: application/json" \
    -d "{
      \"vehicleId\": \"vehicle_001\",
      \"soc\": $SOC,
      \"kwhDeliveredDc\": $KWH_DC,
      \"batteryTemp\": $((25 + i)),
      \"timestamp\": \"$TIMESTAMP\"
    }" | jq .
  echo ""
done
echo ""

# Get Vehicle Status
echo "4. Getting Current Vehicle Status..."
curl -s -X GET "$BASE_URL/v1/analytics/status/vehicle_001" | jq .
echo ""
echo ""

# Get 24-hour Performance Metrics
echo "5. Getting 24-hour Performance Metrics..."
curl -s -X GET "$BASE_URL/v1/analytics/performance/vehicle_001" | jq .
echo ""
echo ""

# Get Efficiency Alerts
echo "6. Getting Efficiency Alerts..."
curl -s -X GET "$BASE_URL/v1/analytics/alerts/efficiency" | jq .
echo ""
echo ""

echo "=========================================="
echo "API Test Complete!"
echo "=========================================="
