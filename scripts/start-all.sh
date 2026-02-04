#!/bin/bash

# Start all notification platform services

echo "🚀 Starting Notification Platform Services..."

# Start infrastructure first
echo "📦 Starting infrastructure services..."
docker-compose up -d

# Wait for services to be ready
echo "⏳ Waiting for infrastructure to be ready..."
sleep 30

# Start Spring Boot services
echo "🌱 Starting Spring Boot services..."

# Start preferences service first (others depend on it)
echo "Starting preferences-service..."
cd preferences-service && mvn spring-boot:run &
PREF_PID=$!

sleep 10

# Start template service
echo "Starting template-service..."
cd ../template-service && mvn spring-boot:run &
TEMPLATE_PID=$!

sleep 10

# Start router service (depends on preferences and template services)
echo "Starting router-service..."
cd ../router-service && mvn spring-boot:run &
ROUTER_PID=$!

sleep 10

# Start worker services
echo "Starting email-worker..."
cd ../email-worker && mvn spring-boot:run &
EMAIL_PID=$!

echo "Starting sms-worker..."
cd ../sms-worker && mvn spring-boot:run &
SMS_PID=$!

echo "Starting push-worker..."
cd ../push-worker && mvn spring-boot:run &
PUSH_PID=$!

# Store PIDs for cleanup
echo $PREF_PID > .pids
echo $TEMPLATE_PID >> .pids
echo $ROUTER_PID >> .pids
echo $EMAIL_PID >> .pids
echo $SMS_PID >> .pids
echo $PUSH_PID >> .pids

echo "✅ All services started!"
echo ""
echo "🔗 Service URLs:"
echo "  Router Service:      http://localhost:8081"
echo "  Preferences Service: http://localhost:8082"
echo "  Template Service:    http://localhost:8083"
echo "  Email Worker:        http://localhost:8084"
echo "  SMS Worker:          http://localhost:8085"
echo "  Push Worker:         http://localhost:8086"
echo ""
echo "🔧 Infrastructure URLs:"
echo "  Kafka UI:            http://localhost:8080"
echo "  MailHog:             http://localhost:8025"
echo "  Grafana:             http://localhost:3000"
echo "  Prometheus:          http://localhost:9090"
echo "  Zipkin:              http://localhost:9411"
echo ""
echo "To stop all services, run: ./scripts/stop-all.sh"