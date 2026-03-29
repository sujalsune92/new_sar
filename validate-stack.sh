#!/usr/bin/env bash
# Validate the running DevOps stack
# Usage: bash validate-stack.sh

set -e

API_BASE="${1:-http://localhost:8000}"
UI_BASE="${2:-http://localhost:8080}"

echo "===== DevOps Stack Validation ====="
echo ""

# Colors
GREEN='\033[0;32m'
RED='\033[0;31m'
NC='\033[0m' # No Color

pass() {
  echo -e "${GREEN}✓ PASS${NC}: $1"
}

fail() {
  echo -e "${RED}✗ FAIL${NC}: $1"
  exit 1
}

# Check services are responding
echo "1. Checking service availability..."

if curl -fsS "$API_BASE/health" > /dev/null; then
  pass "Backend API responding"
else
  fail "Backend API not responding ($API_BASE/health)"
fi

if curl -fsS "$UI_BASE" > /dev/null; then
  pass "Frontend UI responding"
else
  fail "Frontend UI not responding ($UI_BASE)"
fi

# Check authentication
echo ""
echo "2. Checking authentication..."

LOGIN_RESPONSE=$(curl -sS -X POST "$API_BASE/login" \
  -H "Content-Type: application/json" \
  -d '{"username":"analyst","password":"password123"}')

if echo "$LOGIN_RESPONSE" | grep -q "access_token"; then
  TOKEN=$(echo "$LOGIN_RESPONSE" | grep -o '"access_token":"[^"]*' | cut -d'"' -f4)
  pass "Login successful"
  
  # Check protected endpoint with token
  if curl -fsS -H "Authorization: Bearer $TOKEN" "$API_BASE/cases" > /dev/null; then
    pass "Authenticated API call successful"
  else
    fail "Authenticated API call failed"
  fi
else
  fail "Login failed"
fi

# Check API documentation
echo ""
echo "3. Checking API documentation..."

if curl -fsS "$API_BASE/docs" | grep -q "openapi"; then
  pass "Swagger documentation available"
else
  fail "Swagger documentation not found"
fi

# Check metrics
echo ""
echo "4. Checking monitoring setup..."

if curl -fsS "$API_BASE/metrics" | grep -q "python_"; then
  pass "Prometheus metrics endpoint exposed"
else
  fail "Prometheus metrics not found"
fi

if curl -fsS "http://localhost:9090/-/ready" > /dev/null 2>&1; then
  pass "Prometheus server ready"
else
  echo "⚠ Prometheus not fully ready (may still be starting)"
fi

if curl -I -fsS "http://localhost:3001" 2>&1 | grep -q "302\|200"; then
  pass "Grafana responding"
else
  echo "⚠ Grafana not yet ready (may still be starting)"
fi

if curl -fsS "http://localhost:3100/ready" > /dev/null 2>&1; then
  pass "Loki ready"
else
  echo "⚠ Loki not yet ready"
fi

echo ""
echo "===== Validation Complete ====="
echo ""
echo "Your DevOps stack is ready!"
echo ""
echo "Access points:"
echo "  - API:          $API_BASE"
echo "  - Frontend:     $UI_BASE"
echo "  - Swagger:      $API_BASE/docs"
echo "  - Prometheus:   http://localhost:9090"
echo "  - Grafana:      http://localhost:3001 (admin / admin)"
echo "  - Loki:         http://localhost:3100"
echo ""
echo "Next steps:"
echo "  1. Configure GitHub secrets (setup-github-secrets.sh)"
echo "  2. Prepare remote servers (setup-remote-server.sh)"
echo "  3. Push to GitHub to trigger CI/CD pipeline"
