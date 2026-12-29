#!/usr/bin/env bash
set -euo pipefail

BASE_URL="${1:-http://localhost:8080}"

echo "Testing endpoints against $BASE_URL ..."

echo -e "\n1) GET /health"
curl -fsS "$BASE_URL/health" | tee /dev/stderr

echo -e "\n\n2) GET /api/books"
curl -fsS "$BASE_URL/api/books" | tee /dev/stderr

echo -e "\n\n3) GET /api/books/1"
curl -fsS "$BASE_URL/api/books/1" | tee /dev/stderr

echo -e "\n\n4) GET /api/books/9999 (expect HTTP 404)"
STATUS=$(curl -s -o /dev/null -w "%{http_code}" "$BASE_URL/api/books/9999")
echo "HTTP status: $STATUS"
[[ "$STATUS" -eq 404 ]]

echo -e "\n5) GET /api/report"
curl -fsS "$BASE_URL/api/report" | tee /dev/stderr

echo -e "\n\nAll endpoint tests passed!"