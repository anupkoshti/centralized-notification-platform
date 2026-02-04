#!/usr/bin/env python3

import json
import time
from kafka import KafkaProducer

# Create Kafka producer
producer = KafkaProducer(
    bootstrap_servers=['localhost:9092'],
    value_serializer=lambda v: json.dumps(v).encode('utf-8'),
    key_serializer=lambda k: k.encode('utf-8') if k else None
)

# Test notification events
test_events = [
    {
        "eventType": "ORDER_SHIPPED",
        "userId": 1,
        "payload": {
            "orderId": "ORD-12345",
            "userName": "John Doe",
            "deliveryDate": "2024-02-10"
        },
        "source": "order-service",
        "eventId": "evt-001",
        "timestamp": "2024-02-03T12:00:00Z"
    },
    {
        "eventType": "PAYMENT_FAILED", 
        "userId": 2,
        "payload": {
            "orderId": "ORD-67890",
            "userName": "Jane Smith",
            "amount": "$99.99"
        },
        "source": "payment-service",
        "eventId": "evt-002",
        "timestamp": "2024-02-03T12:01:00Z"
    },
    {
        "eventType": "USER_REGISTERED",
        "userId": 3,
        "payload": {
            "userName": "Alice Johnson",
            "email": "alice@example.com"
        },
        "source": "user-service",
        "eventId": "evt-003", 
        "timestamp": "2024-02-03T12:02:00Z"
    }
]

print("🧪 Sending test notification events...")

for i, event in enumerate(test_events, 1):
    try:
        # Send event with userId as key for partitioning
        future = producer.send(
            'notification-events',
            key=str(event['userId']),
            value=event
        )
        
        # Wait for send to complete
        record_metadata = future.get(timeout=10)
        
        print(f"✅ Event {i} sent successfully:")
        print(f"   Topic: {record_metadata.topic}")
        print(f"   Partition: {record_metadata.partition}")
        print(f"   Offset: {record_metadata.offset}")
        print(f"   Event: {event['eventType']} for user {event['userId']}")
        print()
        
        time.sleep(2)  # Wait between events
        
    except Exception as e:
        print(f"❌ Failed to send event {i}: {e}")

producer.close()
print("🎉 Test completed! Check MailHog at http://localhost:8025 for emails")