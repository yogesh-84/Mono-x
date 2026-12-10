# Auto-instrumentation notes

This folder contains local notes and reference material used while wiring OpenTelemetry auto-instrumentation for the sample services.

## What to use from this repo

- `instrumentation/node-wrapper/run_instrumented.sh` – runs a Node.js app with the OpenTelemetry Node auto-instrumentation hook.
- `instrumentation/python-wrapper/run_instrumented.sh` – runs a Python app with `opentelemetry-instrument`.

## Local collector defaults

The wrappers default to:

- OTLP HTTP endpoint: `http://localhost:4318`
- Service name: set via `OTEL_SERVICE_NAME` (falls back to a generic name)

## Example

```bash
# Node.js (from microservices/api-gateway)
OTEL_SERVICE_NAME=api-gateway ../../instrumentation/node-wrapper/run_instrumented.sh node index.js

# Python (from microservices/quote-service)
OTEL_SERVICE_NAME=quote-service ../../instrumentation/python-wrapper/run_instrumented.sh python main.py
```

For production or shared environments, review exporter endpoints, sampling, and PII/log redaction settings before enabling telemetry.
