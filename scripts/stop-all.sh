#!/bin/bash

echo "🛑 Stopping Notification Platform Services..."

# Stop Spring Boot services
if [ -f .pids ]; then
    echo "Stopping Spring Boot services..."
    while read pid; do
        if kill -0 $pid 2>/dev/null; then
            echo "Stopping process $pid"
            kill $pid
        fi
    done < .pids
    rm .pids
fi

# Stop Docker services
echo "Stopping infrastructure services..."
docker-compose down

echo "✅ All services stopped!"