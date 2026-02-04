# 🧪 Comprehensive Testing Scenarios

## 1. **Basic Notification Flow Testing**

### A. Happy Path Testing
```bash
# Test 1: E-commerce Order Flow
echo '{"eventType":"ORDER_PLACED","userId":101,"payload":{"orderId":"ORD-001","amount":"$299.99","items":["Laptop","Mouse"]}}' | docker exec -i centralizednotificationplatform-kafka-1 kafka-console-producer --bootstrap-server localhost:9092 --topic notification-events

echo '{"eventType":"ORDER_SHIPPED","userId":101,"payload":{"orderId":"ORD-001","trackingNumber":"TRK123","estimatedDelivery":"2024-02-10"}}' | docker exec -i centralizednotificationplatform-kafka-1 kafka-console-producer --bootstrap-server localhost:9092 --topic notification-events

echo '{"eventType":"ORDER_DELIVERED","userId":101,"payload":{"orderId":"ORD-001","deliveredAt":"2024-02-09 14:30"}}' | docker exec -i centralizednotificationplatform-kafka-1 kafka-console-producer --bootstrap-server localhost:9092 --topic notification-events
```

### B. Financial Services Flow
```bash
# Test 2: Banking/Fintech Scenarios
echo '{"eventType":"PAYMENT_PROCESSED","userId":201,"payload":{"transactionId":"TXN-001","amount":"$1500.00","merchant":"Amazon"}}' | docker exec -i centralizednotificationplatform-kafka-1 kafka-console-producer --bootstrap-server localhost:9092 --topic notification-events

echo '{"eventType":"SUSPICIOUS_ACTIVITY","userId":201,"payload":{"location":"New York","amount":"$5000.00","blocked":true}}' | docker exec -i centralizednotificationplatform-kafka-1 kafka-console-producer --bootstrap-server localhost:9092 --topic notification-events

echo '{"eventType":"ACCOUNT_LOCKED","userId":201,"payload":{"reason":"Multiple failed login attempts","unlockTime":"24 hours"}}' | docker exec -i centralizednotificationplatform-kafka-1 kafka-console-producer --bootstrap-server localhost:9092 --topic notification-events
```

### C. SaaS Platform Flow
```bash
# Test 3: SaaS/Subscription Scenarios
echo '{"eventType":"SUBSCRIPTION_EXPIRED","userId":301,"payload":{"plan":"Premium","expiryDate":"2024-02-01","gracePeriod":"7 days"}}' | docker exec -i centralizednotificationplatform-kafka-1 kafka-console-producer --bootstrap-server localhost:9092 --topic notification-events

echo '{"eventType":"USAGE_LIMIT_REACHED","userId":301,"payload":{"feature":"API Calls","limit":"10000","current":"9950"}}' | docker exec -i centralizednotificationplatform-kafka-1 kafka-console-producer --bootstrap-server localhost:9092 --topic notification-events

echo '{"eventType":"SECURITY_ALERT","userId":301,"payload":{"event":"New device login","device":"iPhone 15","location":"San Francisco"}}' | docker exec -i centralizednotificationplatform-kafka-1 kafka-console-producer --bootstrap-server localhost:9092 --topic notification-events
```

## 2. **User Preference Testing**

### A. Create Different Preference Profiles
```bash
# User with only email enabled
curl -X POST http://localhost:8082/preferences \
  -H "Content-Type: application/json" \
  -d '{"userId": 1001, "eventType": "ORDER_SHIPPED", "emailEnabled": true, "smsEnabled": false, "pushEnabled": false}'

# User with all channels enabled
curl -X POST http://localhost:8082/preferences \
  -H "Content-Type: application/json" \
  -d '{"userId": 1002, "eventType": "PAYMENT_FAILED", "emailEnabled": true, "smsEnabled": true, "pushEnabled": true}'

# User with only SMS and Push
curl -X POST http://localhost:8082/preferences \
  -H "Content-Type: application/json" \
  -d '{"userId": 1003, "eventType": "SECURITY_ALERT", "emailEnabled": false, "smsEnabled": true, "pushEnabled": true}'
```

### B. Test Preference-Based Routing
```bash
# Send same event to different users with different preferences
echo '{"eventType":"ORDER_SHIPPED","userId":1001,"payload":{"orderId":"ORD-1001"}}' | docker exec -i centralizednotificationplatform-kafka-1 kafka-console-producer --bootstrap-server localhost:9092 --topic notification-events

echo '{"eventType":"PAYMENT_FAILED","userId":1002,"payload":{"orderId":"ORD-1002","reason":"Insufficient funds"}}' | docker exec -i centralizednotificationplatform-kafka-1 kafka-console-producer --bootstrap-server localhost:9092 --topic notification-events

echo '{"eventType":"SECURITY_ALERT","userId":1003,"payload":{"event":"Suspicious login"}}' | docker exec -i centralizednotificationplatform-kafka-1 kafka-console-producer --bootstrap-server localhost:9092 --topic notification-events
```

## 3. **Load Testing**

### A. High Volume Testing
```bash
# Send 100 notifications rapidly
for i in {1..100}; do
  echo '{"eventType":"HIGH_VOLUME_TEST","userId":'$i',"payload":{"testId":"'$i'","timestamp":"'$(date -u +%Y-%m-%dT%H:%M:%SZ)'"}}' | docker exec -i centralizednotificationplatform-kafka-1 kafka-console-producer --bootstrap-server localhost:9092 --topic notification-events
  sleep 0.1
done
```

### B. Concurrent User Testing
```bash
# Simulate multiple users getting notifications simultaneously
for userId in {2001..2010}; do
  echo '{"eventType":"CONCURRENT_TEST","userId":'$userId',"payload":{"message":"Concurrent notification test"}}' | docker exec -i centralizednotificationplatform-kafka-1 kafka-console-producer --bootstrap-server localhost:9092 --topic notification-events &
done
wait
```

## 4. **Error Handling & Resilience Testing**

### A. Invalid Message Testing
```bash
# Send malformed JSON
echo '{"eventType":"INVALID_JSON","userId":999,"payload":{"incomplete":' | docker exec -i centralizednotificationplatform-kafka-1 kafka-console-producer --bootstrap-server localhost:9092 --topic notification-events

# Send message with missing required fields
echo '{"eventType":"MISSING_FIELDS","payload":{"data":"test"}}' | docker exec -i centralizednotificationplatform-kafka-1 kafka-console-producer --bootstrap-server localhost:9092 --topic notification-events
```

### B. Service Resilience Testing
```bash
# Test with one worker down (stop SMS worker, send SMS-enabled notifications)
# Test with database connection issues
# Test with Kafka broker restart
```

## 5. **Multi-Channel Verification**

### A. Check All Channels
```bash
# Send notification that should trigger all channels
curl -X POST http://localhost:8082/preferences \
  -H "Content-Type: application/json" \
  -d '{"userId": 5000, "eventType": "MULTI_CHANNEL_TEST", "emailEnabled": true, "smsEnabled": true, "pushEnabled": true}'

echo '{"eventType":"MULTI_CHANNEL_TEST","userId":5000,"payload":{"message":"Testing all notification channels"}}' | docker exec -i centralizednotificationplatform-kafka-1 kafka-console-producer --bootstrap-server localhost:9092 --topic notification-events
```

### B. Verify Results
- **Email**: Check MailHog at http://localhost:8025
- **SMS**: Check SMS worker logs for delivery confirmation
- **Push**: Check Push worker logs for delivery confirmation
- **Kafka**: Check Kafka UI at http://localhost:8080 for message flow

## 6. **Business Logic Testing**

### A. Template Rendering
```bash
# Test different event types to see template variations
echo '{"eventType":"WELCOME_EMAIL","userId":6001,"payload":{"userName":"John Doe","activationLink":"https://app.com/activate/123"}}' | docker exec -i centralizednotificationplatform-kafka-1 kafka-console-producer --bootstrap-server localhost:9092 --topic notification-events

echo '{"eventType":"PASSWORD_RESET","userId":6002,"payload":{"userName":"Jane Smith","resetLink":"https://app.com/reset/456","expiryTime":"1 hour"}}' | docker exec -i centralizednotificationplatform-kafka-1 kafka-console-producer --bootstrap-server localhost:9092 --topic notification-events
```

## 7. **Monitoring & Observability Testing**

### A. Health Checks
```bash
# Check all service health endpoints
curl http://localhost:8081/actuator/health  # Email Worker
curl http://localhost:8082/actuator/health  # Preferences Service
curl http://localhost:8083/actuator/health  # Router Service
curl http://localhost:8087/actuator/health  # SMS Worker
curl http://localhost:8085/actuator/health  # Push Worker
```

### B. Metrics Verification
- **Prometheus**: http://localhost:9090
- **Grafana**: http://localhost:3000
- **Kafka UI**: http://localhost:8080

## 8. **Integration Testing**

### A. End-to-End Flow Verification
1. Create user preference
2. Send notification event
3. Verify router processing
4. Verify worker processing
5. Verify delivery (email in MailHog, logs for SMS/Push)
6. Check metrics and monitoring

### B. Cross-Service Communication
- Test preference service integration with router
- Test template service integration
- Test Kafka message serialization/deserialization

## 9. **Performance Testing**

### A. Throughput Testing
```bash
# Measure messages per second
time for i in {1..1000}; do
  echo '{"eventType":"THROUGHPUT_TEST","userId":'$i',"payload":{"testRun":"performance"}}' | docker exec -i centralizednotificationplatform-kafka-1 kafka-console-producer --bootstrap-server localhost:9092 --topic notification-events
done
```

### B. Latency Testing
- Measure time from event production to notification delivery
- Check processing time in each service
- Monitor queue depths and processing delays

## 10. **Real-World Scenario Testing**

### A. E-commerce Complete Flow
```bash
# Simulate complete customer journey
echo '{"eventType":"USER_REGISTERED","userId":7001,"payload":{"userName":"Alice Cooper","email":"alice@example.com"}}' | docker exec -i centralizednotificationplatform-kafka-1 kafka-console-producer --bootstrap-server localhost:9092 --topic notification-events

sleep 2

echo '{"eventType":"ORDER_PLACED","userId":7001,"payload":{"orderId":"ORD-7001","amount":"$199.99"}}' | docker exec -i centralizednotificationplatform-kafka-1 kafka-console-producer --bootstrap-server localhost:9092 --topic notification-events

sleep 2

echo '{"eventType":"PAYMENT_PROCESSED","userId":7001,"payload":{"orderId":"ORD-7001","paymentMethod":"Credit Card"}}' | docker exec -i centralizednotificationplatform-kafka-1 kafka-console-producer --bootstrap-server localhost:9092 --topic notification-events

sleep 2

echo '{"eventType":"ORDER_SHIPPED","userId":7001,"payload":{"orderId":"ORD-7001","trackingNumber":"TRK7001"}}' | docker exec -i centralizednotificationplatform-kafka-1 kafka-console-producer --bootstrap-server localhost:9092 --topic notification-events
```

## 📊 **Verification Methods**

1. **Logs**: Check service logs for processing confirmation
2. **MailHog**: Verify email delivery at http://localhost:8025
3. **Kafka UI**: Monitor message flow at http://localhost:8080
4. **Health Endpoints**: Verify service status
5. **Database**: Check preference storage
6. **Metrics**: Monitor performance in Grafana/Prometheus

## 🎯 **Success Criteria**

- ✅ Messages routed to correct channels based on preferences
- ✅ All enabled channels receive notifications
- ✅ Disabled channels don't receive notifications
- ✅ Templates render correctly with dynamic data
- ✅ Services handle errors gracefully
- ✅ High throughput without message loss
- ✅ Monitoring shows healthy metrics