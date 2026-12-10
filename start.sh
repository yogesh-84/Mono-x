#!/usr/bin/env bash
set -euo pipefail

# Mono-x local startup helper (Linux/macOS shell).
# Review and adapt commands for your machine before running.

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "[1/5] Starting OpenTelemetry Collector..."
docker compose -f "$ROOT_DIR/infra/otel-collector/docker-compose.yaml" up -d

echo "[2/5] Starting dashboard backend (http://localhost:8000)..."
(
  cd "$ROOT_DIR/dashboard/backend"
  nohup python main.py > "$ROOT_DIR/dashboard/backend/backend.log" 2>&1 &
)

echo "[3/5] Starting stream processor..."
(
  cd "$ROOT_DIR/stream-processor"
  nohup python -m bytewax.run dataflow:flow > "$ROOT_DIR/stream-processor/bytewax.log" 2>&1 &
)

echo "[4/5] Starting instrumented sample services..."
(
  cd "$ROOT_DIR/microservices/api-gateway"
  nohup env OTEL_SERVICE_NAME=api-gateway "$ROOT_DIR/instrumentation/node-wrapper/run_instrumented.sh" node index.js > "$ROOT_DIR/microservices/api-gateway/gateway.log" 2>&1 &
)
(
  cd "$ROOT_DIR/microservices/quote-service"
  nohup env OTEL_SERVICE_NAME=quote-service "$ROOT_DIR/instrumentation/python-wrapper/run_instrumented.sh" python main.py > "$ROOT_DIR/microservices/quote-service/quote-service.log" 2>&1 &
)

echo "[5/5] Done."
echo "Dashboard:    http://localhost:5173 (start frontend separately with npm run dev)"
echo "Backend API:  http://localhost:8000/docs"
echo "Collector:    OTLP gRPC :4317 / HTTP :4318"
echo ""
echo "Notes:"
echo "- Ensure RabbitMQ is running and matches infra/otel-collector/config.yaml."
echo "- Install dependencies in each component before first run."
