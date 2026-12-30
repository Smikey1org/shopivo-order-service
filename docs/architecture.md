# Architecture

## Overview

FastAPI exposes the HTTP interface; PostgreSQL provides persistence and RabbitMQ provides messaging infrastructure.

## High-Level Architecture

```mermaid
flowchart TD
    Web[Shopivo Web] --> Gateway[NGINX Gateway]
    Gateway --> Order["Order Service :5004"]
    Order --> Auth["Auth Service :5001"]
    Order --> Product["Product Service :5002"]
    Order --> Cart["Cart Service :5003"]
    Order --> DB[("PostgreSQL :5432")]
    Order --- MQ["RabbitMQ :5672"]
```

The RabbitMQ connection is shown without assuming a publisher or consumer role.

## Logical Application Layers

| Layer | Responsibility |
|---|---|
| HTTP | FastAPI API served by Uvicorn |
| Application | Order-related business logic |
| Persistence | PostgreSQL database |
| Messaging | RabbitMQ integration |
| HTTP integration | Auth, Product and Cart service access |

The table describes conceptual responsibilities, not confirmed source packages.

## Database and Message Broker

| Property | Value |
|---|---|
| Database | `order` |
| Database user | `order_user` |
| PostgreSQL hostname | `shopivo-postgres` |
| RabbitMQ hostname | `shopivo-rabbitmq` |
| AMQP port | 5672 |
| Local management port | 15672 |

Use shared Docker network `shopivo-network` for local container-to-container communication. The README does not specify exchanges, routing keys, queues, event payloads or retry semantics; document them from the implemented code.
