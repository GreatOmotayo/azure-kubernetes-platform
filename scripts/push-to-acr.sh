
#!/usr/bin/env bash

set -euo pipefail

ACR_LOGIN_SERVER="acrakskubernetesdev.azurecr.io"

IMAGE_TAG="1.0.2"

SERVICES=(
  "product-service"
  "order-service"
  "cart-service"
  "payment-service"
  "checkout-service"
)

for SERVICE in "${SERVICES[@]}"; do
  echo "Processing ${SERVICE}:${IMAGE_TAG}..."

  docker build --platform linux/amd64 -t "${SERVICE}:${IMAGE_TAG}" \
         "./microservices/${SERVICE}"

  docker tag "${SERVICE}:${IMAGE_TAG}" \
    "${ACR_LOGIN_SERVER}/${SERVICE}:${IMAGE_TAG}"

  docker push "${ACR_LOGIN_SERVER}/${SERVICE}:${IMAGE_TAG}"

  echo "Successfully pushed ${SERVICE}:${IMAGE_TAG}"
done

echo "All service images pushed successfully to ${ACR_LOGIN_SERVER}"
