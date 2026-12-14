#!/usr/bin/env bash
set -Eeuo pipefail

: "${MINIO_ROOT_USER:?MINIO_ROOT_USER is required}"
: "${MINIO_ROOT_PASSWORD:?MINIO_ROOT_PASSWORD is required}"

mc alias set myminio http://minio:9000 "$MINIO_ROOT_USER" "$MINIO_ROOT_PASSWORD"

attempt=0
until mc ls myminio >/dev/null 2>&1; do
  attempt=$((attempt + 1))
  if [ "$attempt" -ge 30 ]; then
    echo "MinIO did not become ready after 60 seconds" >&2
    exit 1
  fi
  sleep 2
done

mc mb --ignore-existing myminio/bronze
mc mb --ignore-existing myminio/silver
mc mb --ignore-existing myminio/gold
mc cp --recursive /seed/ myminio/bronze/arcap_sample/
mc ls myminio/bronze/arcap_sample/
