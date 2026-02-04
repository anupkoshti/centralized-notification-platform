package com.notification.platform.email.listener;

import com.notification.platform.common.events.ChannelNotification;
import com.notification.platform.email.service.EmailService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.kafka.annotation.KafkaListener;
import org.springframework.kafka.annotation.RetryableTopic;
import org.springframework.kafka.retrytopic.TopicSuffixingStrategy;
import org.springframework.kafka.support.Acknowledgment;
import org.springframework.kafka.support.KafkaHeaders;
import org.springframework.messaging.handler.annotation.Header;
import org.springframework.messaging.handler.annotation.Payload;
import org.springframework.retry.annotation.Backoff;
import org.springframework.stereotype.Component;

@Component
public class EmailNotificationListener {
    
    private static final Logger logger = LoggerFactory.getLogger(EmailNotificationListener.class);
    
    @Autowired
    private EmailService emailService;
    
    @RetryableTopic(
        attempts = "3",
        backoff = @Backoff(delay = 1000, multiplier = 2.0),
        dltStrategy = org.springframework.kafka.retrytopic.DltStrategy.FAIL_ON_ERROR,
        topicSuffixingStrategy = TopicSuffixingStrategy.SUFFIX_WITH_INDEX_VALUE
    )
    @KafkaListener(topics = "email-notifications", groupId = "email-worker")
    public void handleEmailNotification(
            @Payload ChannelNotification notification,
            @Header(KafkaHeaders.RECEIVED_TOPIC) String topic,
            @Header(KafkaHeaders.RECEIVED_PARTITION) int partition,
            @Header(KafkaHeaders.OFFSET) long offset,
            Acknowledgment acknowledgment) {
        
        logger.info("Processing email notification for user {} from topic {} partition {} offset {}", 
            notification.getUserId(), topic, partition, offset);
        
        try {
            boolean sent = emailService.sendEmail(notification);
            
            if (sent) {
                logger.info("Email sent successfully to {} for event {}", 
                    notification.getRecipient(), notification.getEventId());
                acknowledgment.acknowledge();
            } else {
                throw new RuntimeException("Failed to send email");
            }
            
        } catch (Exception e) {
            logger.error("Error processing email notification for user {}: {}", 
                notification.getUserId(), e.getMessage(), e);
            throw e; // Let retry mechanism handle it
        }
    }
}