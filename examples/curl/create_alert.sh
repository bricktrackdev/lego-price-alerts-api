#!/usr/bin/env bash
# Track a Set with a Target Price – cURL example
# Usage: BRICKTRACK_API_KEY=your-key bash create_alert.sh
set -euo pipefail

curl -sS --fail-with-body -X POST "https://www.bricktrack.dev/api/v1/products" \
  -H "Authorization: Bearer ${BRICKTRACK_API_KEY}" \
  -H "Content-Type: application/json" \
  --data '{"product": "75192", "marketplace": "com", "target_price": 749.99}'
