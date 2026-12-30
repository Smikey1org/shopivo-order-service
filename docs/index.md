# Shopivo Order Service

## Overview

The Order Service handles order-related operations in the Shopivo ecosystem using FastAPI, PostgreSQL and RabbitMQ.

## Service Information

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

## Responsibilities

- Provide an independent HTTP API for order-related operations.
- Persist order data in PostgreSQL.
- Integrate with RabbitMQ for messaging.
- Communicate with the Auth, Product and Cart services.

Specific order workflows and messaging contracts are not documented in the supplied README.

## Prerequisites

- Python 3 and pip
- PostgreSQL
- RabbitMQ
- Docker
- Auth, Product and Cart services

## Related Documentation

- [Architecture](architecture.md)
- [Local Development](development.md)
- [API Reference](api-reference.md)
- [Deployment](deployment.md)
- [Troubleshooting](troubleshooting.md)
