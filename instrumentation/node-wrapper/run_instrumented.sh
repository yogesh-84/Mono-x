#!/usr/bin/env bash
set -euo pipefail

# Default Collector Endpoint (HTTP for Node.js auto-instrumentation)
COLLECTOR_ENDPOINT=${OTEL_EXPORTER_OTLP_ENDPOINT:-"http://localhost:4318"}
SERVICE_NAME=${OTEL_SERVICE_NAME:-"node-service"}

echo "Starting Node.js service with OpenTelemetry auto-instrumentation..."
echo "Service name: $SERVICE_NAME"
echo "Collector:    $COLLECTOR_ENDPOINT"

# Export standard OTel vars
export OTEL_SERVICE_NAME="$SERVICE_NAME"
export OTEL_EXPORTER_OTLP_ENDPOINT="$COLLECTOR_ENDPOINT"

# Enable auto-instrumentation via register hook
export NODE_OPTIONS="${NODE_OPTIONS:-} --require @opentelemetry/auto-instrumentations-node/register"

# Run the application
exec "$@"
