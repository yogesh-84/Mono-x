#!/usr/bin/env bash
set -euo pipefail

# Default Collector Endpoint (HTTP/protobuf for Python auto-instrumentation)
COLLECTOR_ENDPOINT=${OTEL_EXPORTER_OTLP_ENDPOINT:-"http://localhost:4318"}
SERVICE_NAME=${OTEL_SERVICE_NAME:-"python-service"}

echo "Starting Python service with OpenTelemetry auto-instrumentation..."
echo "Service name: $SERVICE_NAME"
echo "Collector:    $COLLECTOR_ENDPOINT"

# Enable log auto-instrumentation and correlation
export OTEL_PYTHON_LOGGING_AUTO_INSTRUMENTATION_ENABLED=true
export OTEL_PYTHON_LOG_CORRELATION=true

# Export standard OTel vars
export OTEL_SERVICE_NAME="$SERVICE_NAME"
export OTEL_EXPORTER_OTLP_ENDPOINT="$COLLECTOR_ENDPOINT"
export OTEL_EXPORTER_OTLP_PROTOCOL="http/protobuf"

# Run the application with auto-instrumentation
exec opentelemetry-instrument "$@"
