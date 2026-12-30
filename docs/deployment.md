# Deployment

## Overview

Prepare PostgreSQL, RabbitMQ, and the Auth, Product and Cart dependencies. See [Local Development](development.md) for infrastructure setup and the Docker environment variables.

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

## Kubernetes Deployment

If deployed to Kubernetes, use a Deployment and a Service targeting container port `5004`. Use ConfigMaps for non-sensitive settings and Secrets for sensitive settings. Configure resource requests, limits and probes appropriate to the implementation.

These examples assume namespace `shopivo` and Deployment name `shopivo-order-service`; substitute the actual names from your manifests.

```bash
kubectl get pods,svc -n shopivo
kubectl logs -f deployment/shopivo-order-service -n shopivo
```

Use immutable image tags for releases. Manage image/configuration updates in your GitOps repository if Argo CD manages the deployment.

## Security Notes

- Never commit `.env` files or real credentials.
- Replace example passwords and use dedicated least-privilege accounts in production.
- Avoid publicly exposing PostgreSQL, AMQP or RabbitMQ management ports.
- Use a secrets manager and encrypted connections in production.
- Do not enable Uvicorn reload in production.
