package com.notification.platform.test;

import com.notification.platform.common.events.NotificationEvent;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.kafka.core.KafkaTemplate;

import java.util.HashMap;
import java.util.Map;
import java.util.UUID;

@SpringBootApplication
public class TestProducerApplication {
    
    @Autowired
    private KafkaTemplate<String, NotificationEvent> kafkaTemplate;
    
    public static void main(String[] args) {
        SpringApplication.run(TestProducerApplication.class, args);
        System.out.println("🧪 Test Producer Application started");
        System.out.println("📧 Check MailHog at http://localhost:8025");
        System.out.println("📊 Check Kafka UI at http://localhost:8080");
        System.out.println("💡 Use the methods below to send test notifications manually");
    }
    
    // Manual test methods - call these when you want to send test messages
    public void sendOrderShippedNotification() {
        Map<String, Object> payload = new HashMap<>();
        payload.put("orderId", "ORD-12345");
        payload.put("userName", "John Doe");
        payload.put("deliveryDate", "2024-02-10");
        
        NotificationEvent event = new NotificationEvent("ORDER_SHIPPED", 1L, payload);
        event.setEventId(UUID.randomUUID().toString());
        event.setSource("order-service");
        
        kafkaTemplate.send("notification-events", String.valueOf(event.getUserId()), event);
        System.out.println("� Sent ORDER_SHIPPED notification for user 1");
    }
    
    public void sendPaymentFailedNotification() {
        Map<String, Object> payload = new HashMap<>();
        payload.put("orderId", "ORD-67890");
        payload.put("userName", "Jane Smith");
        payload.put("amount", "$99.99");
        
        NotificationEvent event = new NotificationEvent("PAYMENT_FAILED", 2L, payload);
        event.setEventId(UUID.randomUUID().toString());
        event.setSource("payment-service");
        
        kafkaTemplate.send("notification-events", String.valueOf(event.getUserId()), event);
        System.out.println("� Sent PAYMENT_FAILED notification for user 2");
    }
    
    public void sendUserRegisteredNotification() {
        Map<String, Object> payload = new HashMap<>();
        payload.put("userName", "Alice Johnson");
        payload.put("email", "alice@example.com");
        
        NotificationEvent event = new NotificationEvent("USER_REGISTERED", 3L, payload);
        event.setEventId(UUID.randomUUID().toString());
        event.setSource("user-service");
        
        kafkaTemplate.send("notification-events", String.valueOf(event.getUserId()), event);
        System.out.println("👤 Sent USER_REGISTERED notification for user 3");
    }
}