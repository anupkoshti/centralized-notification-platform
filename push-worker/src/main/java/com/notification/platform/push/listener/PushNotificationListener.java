package com.notification.platform.push.listener;

import com.notification.platform.common.events.ChannelNotification;
import com.notification.platform.push.service.PushService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.kafka.annotation.KafkaListener;
import org.springframework.kafka.support.Acknowledgment;
import org.springframework.kafka.support.KafkaHeaders;
import org.springframework.messaging.handler.annotation.Header;
import org.springframework.messaging.handler.annotation.Payload;
import org.springframework.stereotype.Component;

@Component
public class PushNotificationListener {
    private static final Logger logger = LoggerFactory.getLogger(PushNotificationListener.class);
    
    @Autowired
    private PushService pushService;

    @KafkaListener(topics = "push-notifications", groupId = "push-worker-group")
    public void handlePushNotification(
            @Payload ChannelNotification notification,
            @Header(KafkaHeaders.RECEIVED_TOPIC) String topic,
            @Header(KafkaHeaders.RECEIVED_PARTITION) int partition,
            @Header(KafkaHeaders.OFFSET) long offset,
            Acknowledgment acknowledgment) {
        
        logger.info("🔔 Received push notification from topic: {}, partition: {}, offset: {}", topic, partition, offset);
        logger.info("Push notification for user: {}", notification.getUserId());
        
        try {
            pushService.sendPushNotification(notification);
            
            // Acknowledge the message after successful processing
            acknowledgment.acknowledge();
            logger.info("✅ Push notification processed and acknowledged");
            
        } catch (Exception e) {
            logger.error("❌ Failed to process push notification: {}", e.getMessage(), e);
            // In production, you might want to send to DLQ instead of acknowledging
            acknowledgment.acknowledge();
        }
    }
}