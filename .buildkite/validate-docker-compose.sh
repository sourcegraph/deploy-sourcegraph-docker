#!/usr/bin/env bash

cd "$(dirname "${BASH_SOURCE[0]}")/.."
set -euxo pipefail

cd docker-compose 
docker-compose -f docker-compose.yaml config -q

# Jaeger has no authentication and traces can hold sensitive data, so the
# Jaeger override file may publish ports only on the loopback interface of the
# host.
awk '
  /^[[:space:]]*ports:/ { in_ports = 1; next }
  in_ports && /^[[:space:]]*#/ { next }
  in_ports && /^[[:space:]]*- / {
    if ($0 !~ /- .127\.0\.0\.1:/) {
      print "jaeger/docker-compose.yaml must publish ports on 127.0.0.1 only:" $0
      failed = 1
    }
    next
  }
  { in_ports = 0 }
  END { exit failed }
' jaeger/docker-compose.yaml
