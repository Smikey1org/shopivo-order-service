# API Reference

## Overview

Local base URL: `http://localhost:5004`.

## Root Endpoint

### GET /

Returns basic service information.

```bash
curl -i http://localhost:5004/
```

Expected response body:

```json
{
  "service": "shopivo-order-service",
  "message": "Welcome to Shopivo Order API",
  "database": "Postgres SQL",
  "language": "Python",
  "framework": "FastAPI"
}
```

## Interactive API Documentation

| Endpoint | URL |
| --- | --- |
| Root API | http://localhost:5004 |
| Swagger UI (FastAPI default) | http://localhost:5004/docs |
| ReDoc (FastAPI default) | http://localhost:5004/redoc |
| OpenAPI (FastAPI default) | http://localhost:5004/openapi.json |

```bash
curl http://localhost:5004/
```

The Swagger UI, ReDoc and OpenAPI paths are FastAPI defaults and may be disabled or changed by application configuration.

## Gateway Routing

The gateway forwards the `/orders` prefix to `shopivo-order:5004`, preserving the original request URI.

## Order Operations and Messaging

Only the root endpoint is explicitly documented. Consult the running application's OpenAPI schema for actual order operations. Document authentication, error responses, exchanges, queues, routing keys and event payloads from the implementation rather than assuming them.
