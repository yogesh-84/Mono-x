# Mono-x

Mono-x is a small observability demo stack for microservice-style applications. It collects traces, metrics, and logs with OpenTelemetry, forwards telemetry through an OpenTelemetry Collector to RabbitMQ, processes the stream with Bytewax, and displays live/analyzed results in a FastAPI + React dashboard.

## What this repository contains

- **`microservices/`** – Sample services that generate telemetry:
  - `api-gateway` (Node.js/Express): proxies requests to the quote service.
  - `quote-service` (Python/FastAPI): provides normal, slow, N+1-style, and PII/logging endpoints for demo scenarios.
- **`instrumentation/`** – Wrapper scripts for running services with OpenTelemetry auto-instrumentation.
- **`infra/otel-collector/`** – OpenTelemetry Collector configuration and Docker Compose setup.
- **`stream-processor/`** – Bytewax-based telemetry consumer/processor.
- **`dashboard/`** – Real-time dashboard:
  - `backend` (FastAPI + SQLite + WebSocket): stores and serves alerts/metrics.
  - `frontend` (React + Vite): visualizes telemetry and analysis.
- **`docs-auto-instrumentation/`** – Notes and reference material for auto-instrumentation.
- **`formats/`** – Sample telemetry payloads/formats.

## Architecture (high level)

```text
Microservices (API Gateway / Quote Service)
        |
        |  OTLP (traces, metrics, logs)
        v
OpenTelemetry Collector
        |
        |  OTLP JSON messages
        v
RabbitMQ (otel-telemetry stream/queue)
        |
        v
Bytewax stream processor
        |
        v
Dashboard backend (FastAPI / WebSocket / SQLite)
        |
        v
Dashboard frontend (React)
```

> The exact flow depends on local configuration. Review the component configs before running in your environment.

## Prerequisites

Use the versions required by each component. In practice you will need:

- Docker + Docker Compose (for the OpenTelemetry Collector)
- Python 3.10+ (backend, stream processor, Python service/instrumentation)
- Node.js 18+ (API gateway and frontend)
- RabbitMQ (with the stream plugin enabled if you use stream queues)

## Local setup

### 1. Clone the repository

```bash
git clone https://github.com/yogesh-84/Mono-x.git
cd Mono-x
```

### 2. Configure environment

The repository includes local-development defaults, but you should review them before running:

- `infra/otel-collector/config.yaml` – collector receivers/exporters and RabbitMQ connection.
- `infra/otel-collector/docker-compose.yaml` – collector container ports.
- `dashboard/backend/.env.example` – backend environment variables (copy to `.env` if needed).

Do not commit secrets, credentials, or local databases.

### 3. Start the OpenTelemetry Collector

```bash
cd infra/otel-collector
docker compose up -d
```

The collector listens on:

- `4317` (OTLP gRPC)
- `4318` (OTLP HTTP)

### 4. Start the dashboard backend

```bash
cd dashboard/backend
python -m venv .venv
# Activate the virtual environment for your shell
pip install fastapi uvicorn aiosqlite python-dotenv google-generativeai
python main.py
```

Backend default: `http://localhost:8000` (API docs at `/docs`).

### 5. Start the dashboard frontend

```bash
cd dashboard/frontend
npm install
npm run dev
```

Frontend default: `http://localhost:5173`.

### 6. Start the sample microservices (instrumented)

API gateway:

```bash
cd microservices/api-gateway
npm install
OTEL_SERVICE_NAME=api-gateway ../../instrumentation/node-wrapper/run_instrumented.sh node index.js
```

Quote service:

```bash
cd microservices/quote-service
python -m venv .venv
# Activate the virtual environment for your shell
pip install -r requirements.txt
OTEL_SERVICE_NAME=quote-service ../../instrumentation/python-wrapper/run_instrumented.sh python main.py
```

### 7. Start the stream processor

```bash
cd stream-processor
python -m venv .venv
# Activate the virtual environment for your shell
pip install -r requirements.txt
python -m bytewax.run dataflow:flow
```

## Demo endpoints

API gateway (default `http://localhost:3001`):

- `GET /api/health`
- `GET /api/proxy-quote`
- `GET /api/proxy-slow-quote`
- `GET /api/proxy-n-plus-1`
- `GET /api/proxy-pii?email=test@example.com`

Quote service (default `http://localhost:5000`):

- `GET /api/health`
- `GET /api/quote`
- `GET /api/slow-quote`
- `GET /api/n-plus-1`
- `GET /api/pii?email=test@example.com`

## Notes

- `start.sh` is provided as a convenience script for a local Linux setup; review and adapt paths/commands before using it.
- The dashboard backend stores local state in `telemetry.db` (SQLite). Database files are ignored by Git.
- Sample telemetry/log artifacts should not be committed.

## Security

- Do not hardcode real credentials in source control.
- Use environment variables or a local `.env` file for secrets.
- Review collector/exporter settings before exposing services outside a local machine.

## Maintainer

**Yogesh Kamble**  
GitHub: [@yogesh-84](https://github.com/yogesh-84)
