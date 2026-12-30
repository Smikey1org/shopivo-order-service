# Troubleshooting

## PostgreSQL Connection Failure

Check `DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_USER`, and credentials. Verify the database and role exist and that migrations or initialization have run if necessary.

```bash
docker logs shopivo-postgres
docker exec -it shopivo-postgres psql -U order_user -d order
```

## RabbitMQ Connection Failure

Check hostname, AMQP port, account and permissions. The default guest account cannot connect remotely under default RabbitMQ settings. Confirm publishers and consumers use compatible virtual hosts and messaging configuration.

```bash
docker logs shopivo-rabbitmq
docker exec shopivo-rabbitmq rabbitmq-diagnostics ping
```

## Dependency or API Unavailable

Check `AUTH_SERVICE_URL`, `PRODUCT_SERVICE_URL` and `CART_SERVICE_URL`. For host development use published localhost ports. For Docker use the container DNS names.

```bash
curl -i http://localhost:5004/
```

If Uvicorn listens on 8000 instead, start it with `--port 5004`. In a container ensure it binds to `0.0.0.0`.

## Container or Pod Not Running

```bash
docker ps -a
docker logs shopivo-order
docker network inspect shopivo-network
```

Check the container exit code, environment configuration, dependency availability and published ports. On macOS, use `lsof -i :5004` to check for a host port conflict.

For Kubernetes, substitute your actual namespace and pod name:

```bash
kubectl get pods -n shopivo
kubectl describe pod <pod-name> -n shopivo
kubectl logs <pod-name> -n shopivo
kubectl logs <pod-name> -n shopivo --previous
```

For image pull failures, check image repository, tag, registry access and platform compatibility.

## Getting Support

Include the application version or image tag, environment, relevant sanitized logs, steps to reproduce and Kubernetes events if relevant. Do not share passwords, tokens or environment files.
