#!/bin/sh
set -eu

if [ -n "${ECS_CONTAINER_METADATA_URI_V4:-}" ]; then
    TASK_METADATA=$(curl -fsS "${ECS_CONTAINER_METADATA_URI_V4}/task")

    EUREKA_INSTANCE_IP_ADDRESS=$(printf '%s' "$TASK_METADATA" | jq -r '[.Containers[].Networks[]?.IPv4Addresses[]?] | first // empty')

    if [ -z "$EUREKA_INSTANCE_IP_ADDRESS" ]; then
        echo "ERROR: Could not determine ECS task private IP."
        exit 1
    fi

    export EUREKA_INSTANCE_IP_ADDRESS
fi

exec java -javaagent:/otel/opentelemetry-javaagent.jar -jar app.jar
