#!/usr/bin/env bash
# run_tests.sh — Run all MarketMate tests
# Usage:
#   ./run_tests.sh              → unit tests only (no device needed)
#   ./run_tests.sh --all        → unit + integration tests (requires emulator)
#   ./run_tests.sh --integration → integration tests only

set -e

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

echo -e "${CYAN}========================================${NC}"
echo -e "${CYAN}  MarketMate Test Runner${NC}"
echo -e "${CYAN}========================================${NC}"

run_unit() {
  echo -e "\n${YELLOW}▶ Running unit tests (DB layer)...${NC}"
  flutter test test/database_helper_test.dart --reporter expanded
  echo -e "${GREEN}✓ Unit tests passed${NC}"
}

run_integration() {
  echo -e "\n${YELLOW}▶ Running integration tests (requires running emulator)...${NC}"
  flutter test integration_test/app_test.dart --reporter expanded
  echo -e "${GREEN}✓ Integration tests passed${NC}"
}

case "$1" in
  --all)
    run_unit
    run_integration
    ;;
  --integration)
    run_integration
    ;;
  *)
    run_unit
    ;;
esac

echo -e "\n${GREEN}========================================${NC}"
echo -e "${GREEN}  All done! 🎉${NC}"
echo -e "${GREEN}========================================${NC}"
