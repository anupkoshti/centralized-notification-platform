package com.notification.platform.sms.service;

import com.notification.platform.common.events.ChannelNotification;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;

@Service
public class SmsService {
    private static final Logger logger = LoggerFactory.getLogger(SmsService.class);

    public void sendSms(ChannelNotification notification) {
        try {
            // Mock SMS sending - in production, integrate with Twilio, AWS SNS, etc.
            logger.info("📱 SMS SENT SUCCESSFULLY!");
            logger.info("   To: {}", notification.getRecipient());
            logger.info("   Message: {}", notification.getContent());
            logger.info("   Subject: {}", notification.getSubject());
            logger.info("   User ID: {}", notification.getUserId());
            logger.info("   Channel: {}", notification.getChannel());
            
            // Simulate processing time
            Thread.sleep(100);
            
            logger.info("✅ SMS delivery confirmed for user {}", notification.getUserId());
            
        } catch (Exception e) {
            logger.error("❌ Failed to send SMS to {}: {}", notification.getRecipient(), e.getMessage());
            throw new RuntimeException("SMS sending failed", e);
        }
    }
}