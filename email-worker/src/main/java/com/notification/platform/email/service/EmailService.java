package com.notification.platform.email.service;

import com.notification.platform.common.events.ChannelNotification;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.mail.SimpleMailMessage;
import org.springframework.mail.javamail.JavaMailSender;
import org.springframework.stereotype.Service;

@Service
public class EmailService {
    
    private static final Logger logger = LoggerFactory.getLogger(EmailService.class);
    
    @Autowired
    private JavaMailSender mailSender;
    
    @Value("${notification.email.from:noreply@notification-platform.com}")
    private String fromEmail;
    
    @Value("${notification.email.enabled:true}")
    private boolean emailEnabled;
    
    public boolean sendEmail(ChannelNotification notification) {
        if (!emailEnabled) {
            logger.info("Email sending is disabled, skipping notification {}", notification.getEventId());
            return true; // Consider as success for testing
        }
        
        try {
            SimpleMailMessage message = new SimpleMailMessage();
            message.setFrom(fromEmail);
            message.setTo(notification.getRecipient());
            message.setSubject(notification.getSubject());
            message.setText(notification.getContent());
            
            mailSender.send(message);
            
            logger.info("Email sent successfully to {} with subject '{}'", 
                notification.getRecipient(), notification.getSubject());
            
            return true;
            
        } catch (Exception e) {
            logger.error("Failed to send email to {}: {}", 
                notification.getRecipient(), e.getMessage(), e);
            return false;
        }
    }
}