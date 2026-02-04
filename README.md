# 🔔 Centralized Notification Platform

A production-ready, event-driven notification system that handles company-wide notifications across multiple channels (email, SMS, push) with reliability, scalability, and observability.

## 🎯 What This System Does

Instead of each microservice handling notifications directly, they simply publish events:
- `UserRegistered`
- `PaymentFailed` 
- `OrderShipped`
- `PasswordReset`
- `FraudDetected`

Our platform handles:
- ✅ Who to notify
- ✅ Which channel (email/SMS/push)
- ✅ Retries with exponential backoff
- ✅ Templates and personalization
- ✅ Rate limiting and throttling
- ✅ Delivery tracking and observability

## 🏗️ Architecture

```
All Microservices
       |
       v
    Kafka (notification-events)
       |
       v
┌─────────────────────────────────────┐
│     Notification Platform           │
│  ┌─────────────────────────────────┐ │
│  │ Router Service (Kafka Streams)  │ │
│  │ Preferences Service             │ │
│  │ Template Service                │ │
│  │ Channel Workers                 │ │
│  │ Retry & DLQ Handler             │ │
│  └─────────────────────────────────┘ │
└─────────────────────────────────────┘
       |
       v
External Providers
(SendGrid/Twilio/FCM)
```

## 🛠️ Tech Stack

- **Core**: Java 17+, Spring Boot 3, Spring Kafka
- **Messaging**: Apache Kafka, Kafka Streams, Schema Registry (Avro)
- **Storage**: PostgreSQL, Redis
- **Channels**: SendGrid (Email), Twilio (SMS), Firebase (Push)
- **Observability**: Prometheus, Grafana, Zipkin
- **Development**: Docker Compose, MailHog, Kafka UI

## 🚀 Quick Start

```bash
# Start infrastructure
docker-compose up -d

# Build all services
mvn clean install

# Run services
./scripts/start-all.sh
```

## 📊 Key Features

- **Event-Driven**: Kafka-based messaging with exactly-once semantics
- **Multi-Channel**: Email, SMS, and Push notifications
- **Reliable**: Retry mechanisms, dead letter queues, idempotency
- **Scalable**: Microservices architecture with independent scaling
- **Observable**: Comprehensive metrics and distributed tracing
- **User-Centric**: Preference management and opt-out capabilities

## 🧪 Testing

```bash
# Functional tests
mvn test

# Load testing
k6 run scripts/load-test.js

# End-to-end testing
./scripts/e2e-test.sh
```

## 📈 Monitoring

- **Grafana Dashboard**: http://localhost:3000
- **Kafka UI**: http://localhost:8080
- **Zipkin**: http://localhost:9411
