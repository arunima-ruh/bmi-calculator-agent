#!/bin/bash
# Environment validator for BMI Calculator Agent

set -e

echo "🔍 BMI Calculator Agent — Environment Check"
echo "=========================================="

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

ERRORS=0

# Check required binaries
echo ""
echo "📦 Checking required binaries..."
for bin in curl jq python3; do
  if command -v $bin &> /dev/null; then
    echo -e "${GREEN}✓${NC} $bin found"
  else
    echo -e "${RED}✗${NC} $bin NOT FOUND"
    ERRORS=$((ERRORS+1))
  fi
done

# Check environment variables
echo ""
echo "🔐 Checking environment variables..."
for var in DATA_INGESTION_BASE_URL DATA_INGESTION_ORG_ID DATA_INGESTION_AGENT_ID; do
  if [ -z "${!var}" ]; then
    echo -e "${RED}✗${NC} $var NOT SET"
    ERRORS=$((ERRORS+1))
  else
    echo -e "${GREEN}✓${NC} $var set"
  fi
done

# Test data-ingestion service connectivity
echo ""
echo "🌐 Testing data-ingestion service connectivity..."
if [ -n "${DATA_INGESTION_BASE_URL}" ]; then
  HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" "${DATA_INGESTION_BASE_URL}/health" || echo "000")
  if [ "$HTTP_CODE" = "200" ]; then
    echo -e "${GREEN}✓${NC} Data-ingestion service reachable"
  elif [ "$HTTP_CODE" = "000" ]; then
    echo -e "${RED}✗${NC} Cannot connect to data-ingestion service"
    ERRORS=$((ERRORS+1))
  else
    echo -e "${YELLOW}⚠${NC} Service returned HTTP $HTTP_CODE (may be cold-starting)"
  fi
else
  echo -e "${YELLOW}⚠${NC} Skipping connectivity test (DATA_INGESTION_BASE_URL not set)"
fi

# Test Python dependencies
echo ""
echo "🐍 Testing Python environment..."
if command -v python3 &> /dev/null; then
  python3 -c 'import json, sys, os' 2>/dev/null
  if [ $? -eq 0 ]; then
    echo -e "${GREEN}✓${NC} Python standard library available"
  else
    echo -e "${RED}✗${NC} Python import failed"
    ERRORS=$((ERRORS+1))
  fi
else
  echo -e "${YELLOW}⚠${NC} Python not installed"
fi

# Summary
echo ""
echo "=========================================="
if [ $ERRORS -eq 0 ]; then
  echo -e "${GREEN}✅ All checks passed!${NC}"
  exit 0
else
  echo -e "${RED}❌ $ERRORS error(s) found${NC}"
  echo ""
  echo "Next steps:"
  echo "  1. Install missing binaries: ./install-dependencies.sh"
  echo "  2. Copy .env.example to .env and fill in values"
  echo "  3. Run this script again"
  exit 1
fi
