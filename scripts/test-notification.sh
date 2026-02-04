#!/bin/bash

# Test script to send sample notifications

echo "🧪 Testing Notification Platform..."

# Build and run the test producer
echo "Building test producer..."
cd test-producer
mvn clean compile exec:java -Dexec.mainClass="com.notification.platform.test.TestProducerApplication" -q

echo ""
echo "✅ Test notifications sent!"
echo "📧 Check MailHog at http://localhost:8025 to see emails"
echo "📊 Check Kafka UI at http://localhost:8080 to see message flow"
echo ""
echo "To check emails via API:"
echo "curl -s http://localhost:8025/api/v1/messages | python3 -m json.tool"