package com.notification.platform.router.stream;

import com.notification.platform.common.events.ChannelNotification;
import com.notification.platform.common.events.NotificationEvent;
import com.notification.platform.common.model.NotificationPreference;
import com.notification.platform.router.service.PreferenceService;
import com.notification.platform.router.service.TemplateService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.kafka.annotation.KafkaListener;
import org.springframework.kafka.core.KafkaTemplate;
import org.springframework.kafka.support.Acknowledgment;
import org.springframework.kafka.support.KafkaHeaders;
import org.springframework.messaging.handler.annotation.Header;
import org.springframework.messaging.handler.annotation.Payload;
import org.springframework.stereotype.Component;

import java.util.UUID;

@Component
public class NotificationRouterStream {
    
    private static final Logger logger = LoggerFactory.getLogger(NotificationRouterStream.class);
    
    @Autowired
    private PreferenceService preferenceService;
    
    @Autowired
    private TemplateService templateService;
    
    @Autowired
    private KafkaTemplate<String, ChannelNotification> channelNotificationKafkaTemplate;
    
    @KafkaListener(topics = "notification-events", groupId = "notification-router")
    public void processNotificationEvent(
            @Payload NotificationEvent event,
            @Header(KafkaHeaders.RECEIVED_TOPIC) String topic,
            @Header(KafkaHeaders.RECEIVED_PARTITION) int partition,
            @Header(KafkaHeaders.OFFSET) long offset,
            Acknowledgment acknowledgment) {
        
        logger.info("Processing notification event {} for user {} from topic {} partition {} offset {}", 
            event.getEventType(), event.getUserId(), topic, partition, offset);
        
        try {
            routeToChannels(event);
            acknowledgment.acknowledge();
            logger.info("Successfully processed notification event {} for user {}", 
                event.getEventType(), event.getUserId());
        } catch (Exception e) {
            logger.error("Error processing notification event {} for user {}: {}", 
                event.getEventType(), event.getUserId(), e.getMessage(), e);
            // Don't acknowledge - let it retry
        }
    }
    
    private void routeToChannels(NotificationEvent event) {
        try {
            // Get user preferences
            NotificationPreference preference = preferenceService.getPreference(
                event.getUserId(), event.getEventType());
            
            if (preference == null) {
                // Default preferences if none found
                preference = new NotificationPreference(event.getUserId(), event.getEventType());
            }
            
            // Generate content from template
            String subject = templateService.renderSubject(event.getEventType(), event.getPayload());
            String content = templateService.renderContent(event.getEventType(), event.getPayload());
            
            // Route to enabled channels
            if (preference.isEmailEnabled()) {
                String email = getUserEmail(event.getUserId());
                if (email != null) {
                    ChannelNotification emailNotification = new ChannelNotification(
                        event.getUserId(), "email", email, subject, content);
                    emailNotification.setEventId(UUID.randomUUID().toString());
                    
                    channelNotificationKafkaTemplate.send("email-notifications", 
                        String.valueOf(event.getUserId()), emailNotification);
                    logger.info("Routed email notification for user {} to {}", event.getUserId(), email);
                }
            }
            
            if (preference.isSmsEnabled()) {
                String phone = getUserPhone(event.getUserId());
                if (phone != null) {
                    ChannelNotification smsNotification = new ChannelNotification(
                        event.getUserId(), "sms", phone, subject, content);
                    smsNotification.setEventId(UUID.randomUUID().toString());
                    
                    channelNotificationKafkaTemplate.send("sms-notifications", 
                        String.valueOf(event.getUserId()), smsNotification);
                    logger.info("Routed SMS notification for user {} to {}", event.getUserId(), phone);
                }
            }
            
            if (preference.isPushEnabled()) {
                String deviceToken = getUserDeviceToken(event.getUserId());
                if (deviceToken != null) {
                    ChannelNotification pushNotification = new ChannelNotification(
                        event.getUserId(), "push", deviceToken, subject, content);
                    pushNotification.setEventId(UUID.randomUUID().toString());
                    
                    channelNotificationKafkaTemplate.send("push-notifications", 
                        String.valueOf(event.getUserId()), pushNotification);
                    logger.info("Routed push notification for user {} to {}", event.getUserId(), deviceToken);
                }
            }
            
        } catch (Exception e) {
            logger.error("Error routing notification for user {}: {}", 
                event.getUserId(), e.getMessage(), e);
            throw e;
        }
    }
    
    // Mock methods - in real implementation, these would call user service
    private String getUserEmail(Long userId) {
        return "user" + userId + "@example.com";
    }
    
    private String getUserPhone(Long userId) {
        return "+1555000" + String.format("%04d", userId);
    }
    
    private String getUserDeviceToken(Long userId) {
        return "device_token_" + userId;
    }
}