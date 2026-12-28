#!/usr/bin/env bash

cd "$(dirname "${BASH_SOURCE[0]}")/.."
set -euxo pipefail

cd docker-compose 
docker-compose -f docker-compose.yaml config -q

# Jaeger has no authentication and traces can hold sensitive data, so the
# Jaeger override file may publish ports only on the loopback interface of the
# host. A published port is a list entry such as '127.0.0.1:16686:16686'.
if grep -E "^ +- '[0-9.:]+'" jaeger/docker-compose.yaml | grep -v "'127\.0\.0\.1:"; then
  echo "jaeger/docker-compose.yaml must publish the ports above on 127.0.0.1 only"
  exit 1
fi
