# Shopivo Order Service

Order management microservice for the **Shopivo** platform, built with Python, FastAPI, PostgreSQL and RabbitMQ.

## Overview

| Property | Value |
| --- | --- |
| Service Name | `shopivo-order-service` |
| Language | Python |
| Framework | FastAPI |
| Database | PostgreSQL |
| Message Broker | RabbitMQ |
| Port | `5004` |
| Docker Image | `order-service:latest` |

### Welcome Message

```json
{
  "service": "shopivo-order-service",
  "message": "Welcome to Shopivo Order API",
  "database": "Postgres SQL",
  "language": "Python",
  "framework": "FastAPI"
}
```

## Prerequisites

- Python 3 and pip
- PostgreSQL
- RabbitMQ
- Docker
- Auth, Product and Cart services

## Infrastructure Setup

Create the shared Docker network if it does not already exist:

```bash
docker network create shopivo-network
```

### PostgreSQL Container

Skip container creation if `shopivo-postgres` is already running. The following is an example for a new development instance:

```bash
docker run -d \
  --name shopivo-postgres \
  --network shopivo-network \
  -e POSTGRES_PASSWORD=dev_postgres_password \
  -v shopivo-postgres-data:/var/lib/postgresql/data \
  -p 127.0.0.1:5432:5432 \
  postgres:16
```

Connect to PostgreSQL:

```bash
docker exec -it shopivo-postgres psql -U postgres
```

Create the order database and user:

```sql
CREATE USER order_user WITH PASSWORD 'order_123';
CREATE DATABASE "order" OWNER order_user;
ALTER ROLE order_user CREATEDB;
```

The `CREATEDB` grant is optional; omit it unless your development workflow requires it. Run the SQL only once. Use the project's migration or initialization process if required.

### RabbitMQ Container

RabbitMQ's default `guest` account is restricted to loopback connections. Use a dedicated development account for communication between containers.

```bash
docker run -d \
  --name shopivo-rabbitmq \
  --network shopivo-network \
  -e RABBITMQ_DEFAULT_USER=order_mq_user \
  -e RABBITMQ_DEFAULT_PASS=order_mq_dev_password \
  -v shopivo-rabbitmq-data:/var/lib/rabbitmq \
  -p 127.0.0.1:5672:5672 \
  -p 127.0.0.1:15672:15672 \
  rabbitmq:4-management
```

If an existing broker is shared by other services, reuse it and provision an appropriate account rather than creating another container. Ensure publishers and consumers use compatible virtual hosts and messaging configuration.

Verify RabbitMQ:

```bash
docker exec shopivo-rabbitmq rabbitmq-diagnostics ping
```

Management dashboard: http://localhost:15672

## Environment Variables

| Variable | Description | Docker example |
| --- | --- | --- |
| `SERVER_PORT` | API port | `5004` |
| `DB_HOST` | PostgreSQL hostname | `shopivo-postgres` |
| `DB_PORT` | PostgreSQL port | `5432` |
| `DB_NAME` | Database name | `order` |
| `DB_USER` | Database user | `order_user` |
| `DB_PASSWORD` | Database password | `order_123` |
| `RABBITMQ_USER` | Broker user | `order_mq_user` |
| `RABBITMQ_PASSWORD` | Broker password | `order_mq_dev_password` |
| `RABBITMQ_HOST` | Broker hostname | `shopivo-rabbitmq` |
| `RABBITMQ_PORT` | AMQP port | `5672` |
| `AUTH_SERVICE_URL` | Auth API | `http://shopivo-auth:5001` |
| `PRODUCT_SERVICE_URL` | Product API | `http://shopivo-product:5002` |
| `CART_SERVICE_URL` | Cart API | `http://shopivo-cart:5003` |

### Docker Environment (.env)

```dotenv
SERVER_PORT=5004
DB_HOST=shopivo-postgres
DB_PORT=5432
DB_NAME=order
DB_USER=order_user
DB_PASSWORD=order_123
RABBITMQ_USER=order_mq_user
RABBITMQ_PASSWORD=order_mq_dev_password
RABBITMQ_HOST=shopivo-rabbitmq
RABBITMQ_PORT=5672
AUTH_SERVICE_URL=http://shopivo-auth:5001
PRODUCT_SERVICE_URL=http://shopivo-product:5002
CART_SERVICE_URL=http://shopivo-cart:5003
```

### Local Environment (.env)

When running Python on the host, use published ports instead of Docker DNS names:

```dotenv
SERVER_PORT=5004
DB_HOST=localhost
DB_PORT=5432
DB_NAME=order
DB_USER=order_user
DB_PASSWORD=order_123
RABBITMQ_USER=order_mq_user
RABBITMQ_PASSWORD=order_mq_dev_password
RABBITMQ_HOST=localhost
RABBITMQ_PORT=5672
AUTH_SERVICE_URL=http://localhost:5001
PRODUCT_SERVICE_URL=http://localhost:5002
CART_SERVICE_URL=http://localhost:5003
```

Ensure dependencies are running and accessible. These credentials are development examples only.

## Installation & Local Development

```bash
git clone <repository-url>
cd shopivo-order-service
python -m venv .venv
```

Activate the virtual environment on macOS/Linux:

```bash
source .venv/bin/activate
```

On Windows PowerShell:

```powershell
.venv\Scripts\Activate.ps1
```

Install dependencies:

```bash
pip install -r requirements.txt
```

Create the local `.env` file using the configuration above. Start the server:

```bash
python -m uvicorn src.app:app --reload --port 5004
```

The explicit port is necessary because Uvicorn defaults to 8000 and does not automatically use `SERVER_PORT`.

## Docker Deployment

### Build Docker Image

```bash
docker build -t order-service:latest .
```

### Run Order Service

```bash
docker run -dit \
  --name shopivo-order \
  --network shopivo-network \
  -e SERVER_PORT=5004 \
  -e DB_HOST=shopivo-postgres \
  -e DB_PORT=5432 \
  -e DB_USER=order_user \
  -e DB_PASSWORD=order_123 \
  -e DB_NAME=order \
  -e RABBITMQ_USER=order_mq_user \
  -e RABBITMQ_PASSWORD=order_mq_dev_password \
  -e RABBITMQ_HOST=shopivo-rabbitmq \
  -e RABBITMQ_PORT=5672 \
  -e AUTH_SERVICE_URL=http://shopivo-auth:5001 \
  -e PRODUCT_SERVICE_URL=http://shopivo-product:5002 \
  -e CART_SERVICE_URL=http://shopivo-cart:5003 \
  -p 5004:5004 \
  order-service:latest
```

Alternatively, use the Docker environment file:

```bash
docker run -d --name shopivo-order --network shopivo-network \
  --env-file .env -p 5004:5004 order-service:latest
```

Use only one of the two run commands. The Dockerfile must start Uvicorn on `0.0.0.0:5004`, for example:

```dockerfile
CMD ["python", "-m", "uvicorn", "src.app:app", "--host", "0.0.0.0", "--port", "5004"]
```

### Container Management

```bash
docker ps
docker logs -f shopivo-order
docker stop shopivo-order
docker start shopivo-order
```

To remove the stopped container:

```bash
docker rm shopivo-order
```

## Service Availability

| Endpoint | URL |
| --- | --- |
| Root API | http://localhost:5004 |
| Swagger UI (FastAPI default) | http://localhost:5004/docs |
| ReDoc (FastAPI default) | http://localhost:5004/redoc |
| OpenAPI (FastAPI default) | http://localhost:5004/openapi.json |

```bash
curl http://localhost:5004/
```

## Project Architecture

```text
                    SHOPIVO ECOSYSTEM
                            |
                    Order Service :5004
                     Python / FastAPI
                            |
        +---------+---------+---------+---------+
        |         |         |         |         |
      Auth     Product     Cart   PostgreSQL  RabbitMQ
      :5001     :5002     :5003     :5432      :5672
                                    order
```

## Development Commands

| Command | Description |
| --- | --- |
| `python -m venv .venv` | Create virtual environment |
| `pip install -r requirements.txt` | Install dependencies |
| `python -m uvicorn src.app:app --reload --port 5004` | Start development server |
| `docker build -t order-service:latest .` | Build Docker image |
| `docker logs -f shopivo-order` | View service logs |
| `deactivate` | Exit virtual environment |

## Security Notes

- Never commit `.env` files or real credentials.
- Replace example passwords and use dedicated least-privilege accounts in production.
- Avoid publicly exposing PostgreSQL, AMQP or RabbitMQ management ports.
- Use a secrets manager and encrypted connections in production.
- Do not enable Uvicorn reload in production.

## License

This project is part of the **Shopivo** platform.
