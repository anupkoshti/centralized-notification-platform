package com.notification.platform.sms.listener;

import com.notification.platform.common.events.ChannelNotification;
import com.notification.platform.sms.service.SmsService;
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
public class SmsNotificationListener {
    private static final Logger logger = LoggerFactory.getLogger(SmsNotificationListener.class);
    
    @Autowired
    private SmsService smsService;

    @KafkaListener(topics = "sms-notifications", groupId = "sms-worker-group")
    public void handleSmsNotification(
            @Payload ChannelNotification notification,
            @Header(KafkaHeaders.RECEIVED_TOPIC) String topic,
            @Header(KafkaHeaders.RECEIVED_PARTITION) int partition,
            @Header(KafkaHeaders.OFFSET) long offset,
            Acknowledgment acknowledgment) {
        
        logger.info("📱 Received SMS notification from topic: {}, partition: {}, offset: {}", topic, partition, offset);
        logger.info("SMS notification for user: {}", notification.getUserId());
        
        try {
            smsService.sendSms(notification);
            
            // Acknowledge the message after successful processing
            acknowledgment.acknowledge();
            logger.info("✅ SMS notification processed and acknowledged");
            
        } catch (Exception e) {
            logger.error("❌ Failed to process SMS notification: {}", e.getMessage(), e);
            // In production, you might want to send to DLQ instead of acknowledging
            acknowledgment.acknowledge();
        }
    }
}