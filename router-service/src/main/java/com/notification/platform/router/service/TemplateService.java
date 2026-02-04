package com.notification.platform.router.service;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.redis.core.RedisTemplate;
import org.springframework.stereotype.Service;
import org.springframework.web.client.RestTemplate;

import java.util.Map;
import java.util.concurrent.TimeUnit;

@Service
public class TemplateService {
    
    @Autowired
    private RedisTemplate<String, Object> redisTemplate;
    
    private final RestTemplate restTemplate = new RestTemplate();
    private final String templateServiceUrl = "http://localhost:8083";
    
    public String renderSubject(String eventType, Map<String, Object> payload) {
        String template = getTemplate(eventType, "subject");
        return renderTemplate(template, payload);
    }
    
    public String renderContent(String eventType, Map<String, Object> payload) {
        String template = getTemplate(eventType, "content");
        return renderTemplate(template, payload);
    }
    
    private String getTemplate(String eventType, String type) {
        String cacheKey = "template:" + eventType + ":" + type;
        
        // Try cache first
        String cached = (String) redisTemplate.opsForValue().get(cacheKey);
        if (cached != null) {
            return cached;
        }
        
        // Fallback to template service
        try {
            String url = templateServiceUrl + "/templates/" + eventType + "/" + type;
            String template = restTemplate.getForObject(url, String.class);
            
            if (template != null) {
                // Cache for 10 minutes
                redisTemplate.opsForValue().set(cacheKey, template, 10, TimeUnit.MINUTES);
                return template;
            }
        } catch (Exception e) {
            // Return default template
        }
        
        return getDefaultTemplate(eventType, type);
    }
    
    private String renderTemplate(String template, Map<String, Object> payload) {
        String result = template;
        
        if (payload != null) {
            for (Map.Entry<String, Object> entry : payload.entrySet()) {
                String placeholder = "{{" + entry.getKey() + "}}";
                result = result.replace(placeholder, String.valueOf(entry.getValue()));
            }
        }
        
        return result;
    }
    
    private String getDefaultTemplate(String eventType, String type) {
        if ("subject".equals(type)) {
            return switch (eventType) {
                case "ORDER_SHIPPED" -> "Your order {{orderId}} has been shipped";
                case "PAYMENT_FAILED" -> "Payment failed for order {{orderId}}";
                case "USER_REGISTERED" -> "Welcome to our platform!";
                default -> "Notification: " + eventType;
            };
        } else {
            return switch (eventType) {
                case "ORDER_SHIPPED" -> "Hi {{userName}}, your order {{orderId}} is on its way!";
                case "PAYMENT_FAILED" -> "Hi {{userName}}, we couldn't process payment for order {{orderId}}. Please update your payment method.";
                case "USER_REGISTERED" -> "Welcome {{userName}}! Thanks for joining us.";
                default -> "You have a new notification: " + eventType;
            };
        }
    }
}