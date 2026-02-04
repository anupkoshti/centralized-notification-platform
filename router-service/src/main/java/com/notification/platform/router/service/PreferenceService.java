package com.notification.platform.router.service;

import com.notification.platform.common.model.NotificationPreference;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.redis.core.RedisTemplate;
import org.springframework.stereotype.Service;
import org.springframework.web.client.RestTemplate;

import java.util.concurrent.TimeUnit;

@Service
public class PreferenceService {
    
    @Autowired
    private RedisTemplate<String, Object> redisTemplate;
    
    private final RestTemplate restTemplate = new RestTemplate();
    private final String preferencesServiceUrl = "http://localhost:8082";
    
    public NotificationPreference getPreference(Long userId, String eventType) {
        String cacheKey = "preference:" + userId + ":" + eventType;
        
        // Try cache first
        NotificationPreference cached = (NotificationPreference) redisTemplate.opsForValue().get(cacheKey);
        if (cached != null) {
            return cached;
        }
        
        // Fallback to preferences service
        try {
            String url = preferencesServiceUrl + "/preferences/" + userId + "/" + eventType;
            NotificationPreference preference = restTemplate.getForObject(url, NotificationPreference.class);
            
            if (preference != null) {
                // Cache for 5 minutes
                redisTemplate.opsForValue().set(cacheKey, preference, 5, TimeUnit.MINUTES);
            }
            
            return preference;
        } catch (Exception e) {
            // Return default if service is down
            return new NotificationPreference(userId, eventType);
        }
    }
}