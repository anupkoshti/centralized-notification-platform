# 🧪 Manual Testing Guide - Notification Platform

## 🌐 All UI Endpoints & Services

### **Infrastructure UIs**
- **MailHog (Email Testing)**: http://localhost:8025
- **Kafka UI (Message Monitoring)**: http://localhost:8080  
- **Grafana (Metrics Dashboard)**: http://localhost:3000 (admin/admin)
- **Prometheus (Metrics)**: http://localhost:9090
- **Zipkin (Distributed Tracing)**: http://localhost:9411

### **Service Health Endpoints**
- **Router Service**: http://localhost:8081/actuator/health
- **Preferences Service**: http://localhost:8082/actuator/health  
- **Template Service**: http://localhost:8083/actuator/health
- **Email Worker**: http://localhost:8084/actuator/health
- **SMS Worker**: http://localhost:8085/actuator/health
- **Push Worker**: http://localhost:8086/actuator/health

### **Service Metrics**
- **Router Metrics**: http://localhost:8081/actuator/prometheus
- **Preferences Metrics**: http://localhost:8082/actuator/prometheus
- **Email Worker Metrics**: http://localhost:8084/actuator/prometheus

## 🔧 **Step-by-Step Manual Testing**

### **Step 1: Check Infrastructure Status**

```bash
# Check all Docker services
docker-compose ps

# Check Kafka topics
docker exec centralizednotificationplatform-kafka-1 kafka-topics --bootstrap-server localhost:9092 --list

# Check if Kafka UI is accessible
curl -s http://localhost:8080/api/clusters | jq '.[0].status'
```

### **Step 2: Verify Service Health**

```bash
# Check all services are running
curl -s http://localhost:8081/actuator/health | jq '.status'  # Router
curl -s http://localhost:8082/actuator/health | jq '.status'  # Preferences  
curl -s http://localhost:8084/actuator/health | jq '.status'  # Email Worker
```

### **Step 3: Test User Preferences API**

```bash
# Get user preferences (should return 404 for new user)
curl -s http://localhost:8082/preferences/999/ORDER_SHIPPED

# Create user preferences
curl -X POST http://localhost:8082/preferences \
  -H "Content-Type: application/json" \
  -d '{
    "userId": 999,
    "eventType": "ORDER_SHIPPED", 
    "emailEnabled": true,
    "smsEnabled": false,
    "pushEnabled": true
  }'

# Verify preferences were created
curl -s http://localhost:8082/preferences/999/ORDER_SHIPPED | jq '.'
```

### **Step 4: Send Test Notification Event**

Create a simple test script:

```bash
# Create test-single-event.sh
cat > test-single-event.sh << 'EOF'
#!/bin/bash
echo "🧪 Sending single ORDER_SHIPPED notification..."

# Send to Kafka using kafka-console-producer
docker exec -i centralizednotificationplatform-kafka-1 kafka-console-producer \
  --bootstrap-server localhost:9092 \
  --topic notification-events << 'JSON'
{
  "eventType": "ORDER_SHIPPED",
  "userId": 999,
  "payload": {
    "orderId": "TEST-12345",
    "userName": "Manual Tester",
    "deliveryDate": "2024-02-10"
  },
  "timestamp": "2024-02-03T12:00:00Z",
  "eventId": "manual-test-001",
  "source": "manual-test"
}
JSON

echo "✅ Event sent! Check the logs and MailHog."
EOF

chmod +x test-single-event.sh
```

### **Step 5: Monitor the Flow**

**5a. Watch Router Service Logs:**
```bash
# In router-service directory
mvn spring-boot:run
# Watch for: "Processing notification event ORDER_SHIPPED for user 999"
```

**5b. Watch Email Worker Logs:**
```bash  
# In email-worker directory
mvn spring-boot:run
# Watch for: "Email sent successfully to user999@example.com"
```

**5c. Check Kafka Messages:**
- Go to http://localhost:8080
- Navigate to Topics → `notification-events` → Messages
- You should see your test message

**5d. Check Email Delivery:**
- Go to http://localhost:8025
- You should see the email with subject "Your order TEST-12345 has been shipped"

### **Step 6: Test Different Event Types**

```bash
# Test PAYMENT_FAILED
docker exec -i centralizednotificationplatform-kafka-1 kafka-console-producer \
  --bootstrap-server localhost:9092 \
  --topic notification-events << 'JSON'
{
  "eventType": "PAYMENT_FAILED", 
  "userId": 999,
  "payload": {
    "orderId": "TEST-67890",
    "userName": "Manual Tester",
    "amount": "$99.99"
  },
  "timestamp": "2024-02-03T12:05:00Z",
  "eventId": "manual-test-002",
  "source": "manual-test"
}
JSON

# Test USER_REGISTERED  
docker exec -i centralizednotificationplatform-kafka-1 kafka-console-producer \
  --bootstrap-server localhost:9092 \
  --topic notification-events << 'JSON'
{
  "eventType": "USER_REGISTERED",
  "userId": 999, 
  "payload": {
    "userName": "Manual Tester",
    "email": "manual@example.com"
  },
  "timestamp": "2024-02-03T12:10:00Z",
  "eventId": "manual-test-003",
  "source": "manual-test"
}
JSON
```

### **Step 7: Verify End-to-End Results**

```bash
# Check total emails received
curl -s http://localhost:8025/api/v1/messages | jq 'length'

# Get latest email details
curl -s http://localhost:8025/api/v1/messages | jq '.[0] | {
  to: .To[0].Mailbox + "@" + .To[0].Domain,
  subject: .Content.Headers.Subject[0], 
  body: .Content.Body
}'

# Check Kafka consumer lag
# Go to http://localhost:8080 → Consumers → email-worker
```

## 🔍 **Debugging Commands**

```bash
# Check Kafka consumer groups
docker exec centralizednotificationplatform-kafka-1 kafka-consumer-groups \
  --bootstrap-server localhost:9092 --list

# Check consumer lag  
docker exec centralizednotificationplatform-kafka-1 kafka-consumer-groups \
  --bootstrap-server localhost:9092 --describe --group email-worker

# View topic messages
docker exec centralizednotificationplatform-kafka-1 kafka-console-consumer \
  --bootstrap-server localhost:9092 \
  --topic email-notifications \
  --from-beginning --max-messages 5

# Check service logs
docker logs centralizednotificationplatform-kafka-1 --tail 20
docker logs centralizednotificationplatform-postgres-1 --tail 20
```

## 🎯 **Expected Results**

After sending a test notification, you should see:

1. **Router Service Log**: "Processing notification event ORDER_SHIPPED for user 999"
2. **Router Service Log**: "Routed email notification for user 999 to user999@example.com"  
3. **Email Worker Log**: "Email sent successfully to user999@example.com"
4. **MailHog UI**: New email with rendered template content
5. **Kafka UI**: Messages flowing through topics

## 🚨 **Troubleshooting**

**If emails aren't appearing:**
- Check MailHog: http://localhost:8025
- Verify email worker is consuming: Check Kafka UI consumers
- Check email worker logs for errors

**If router isn't processing:**
- Verify Kafka connection: Check router service logs
- Check if topics exist: `docker exec kafka kafka-topics --list`
- Verify JSON format is valid

**If preferences aren't working:**
- Check PostgreSQL connection: `curl http://localhost:8082/actuator/health`
- Verify database tables: Connect to PostgreSQL and check tables

This gives you complete control to test each component individually and trace the entire notification flow step by step!