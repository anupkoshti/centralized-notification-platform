package com.notification.platform.preferences.service;

import com.notification.platform.common.model.NotificationPreference;
import com.notification.platform.preferences.entity.UserPreference;
import com.notification.platform.preferences.repository.UserPreferenceRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.Optional;
import java.util.stream.Collectors;

@Service
public class PreferenceService {
    
    @Autowired
    private UserPreferenceRepository repository;
    
    public NotificationPreference getPreference(Long userId, String eventType) {
        Optional<UserPreference> entity = repository.findByUserIdAndEventType(userId, eventType);
        return entity.map(this::toDto).orElse(null);
    }
    
    public List<NotificationPreference> getUserPreferences(Long userId) {
        List<UserPreference> entities = repository.findByUserId(userId);
        return entities.stream().map(this::toDto).collect(Collectors.toList());
    }
    
    public NotificationPreference savePreference(NotificationPreference preference) {
        UserPreference entity = toEntity(preference);
        
        // Check if preference already exists
        Optional<UserPreference> existing = repository.findByUserIdAndEventType(
            preference.getUserId(), preference.getEventType());
        
        if (existing.isPresent()) {
            entity.setId(existing.get().getId());
            entity.setCreatedAt(existing.get().getCreatedAt());
        }
        
        UserPreference saved = repository.save(entity);
        return toDto(saved);
    }
    
    public void deletePreference(Long userId, String eventType) {
        Optional<UserPreference> entity = repository.findByUserIdAndEventType(userId, eventType);
        entity.ifPresent(repository::delete);
    }
    
    private NotificationPreference toDto(UserPreference entity) {
        NotificationPreference dto = new NotificationPreference();
        dto.setUserId(entity.getUserId());
        dto.setEventType(entity.getEventType());
        dto.setEmailEnabled(entity.isEmailEnabled());
        dto.setSmsEnabled(entity.isSmsEnabled());
        dto.setPushEnabled(entity.isPushEnabled());
        dto.setQuietHoursStart(entity.getQuietHoursStart());
        dto.setQuietHoursEnd(entity.getQuietHoursEnd());
        dto.setTimezone(entity.getTimezone());
        return dto;
    }
    
    private UserPreference toEntity(NotificationPreference dto) {
        UserPreference entity = new UserPreference();
        entity.setUserId(dto.getUserId());
        entity.setEventType(dto.getEventType());
        entity.setEmailEnabled(dto.isEmailEnabled());
        entity.setSmsEnabled(dto.isSmsEnabled());
        entity.setPushEnabled(dto.isPushEnabled());
        entity.setQuietHoursStart(dto.getQuietHoursStart());
        entity.setQuietHoursEnd(dto.getQuietHoursEnd());
        entity.setTimezone(dto.getTimezone());
        return entity;
    }
}