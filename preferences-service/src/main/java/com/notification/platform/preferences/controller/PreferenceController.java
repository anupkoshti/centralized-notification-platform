package com.notification.platform.preferences.controller;

import com.notification.platform.common.model.NotificationPreference;
import com.notification.platform.preferences.service.PreferenceService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/preferences")
public class PreferenceController {
    
    @Autowired
    private PreferenceService preferenceService;
    
    @GetMapping("/{userId}/{eventType}")
    public ResponseEntity<NotificationPreference> getPreference(
            @PathVariable Long userId, 
            @PathVariable String eventType) {
        
        NotificationPreference preference = preferenceService.getPreference(userId, eventType);
        if (preference != null) {
            return ResponseEntity.ok(preference);
        }
        return ResponseEntity.notFound().build();
    }
    
    @GetMapping("/{userId}")
    public ResponseEntity<List<NotificationPreference>> getUserPreferences(@PathVariable Long userId) {
        List<NotificationPreference> preferences = preferenceService.getUserPreferences(userId);
        return ResponseEntity.ok(preferences);
    }
    
    @PostMapping
    public ResponseEntity<NotificationPreference> createPreference(@RequestBody NotificationPreference preference) {
        NotificationPreference created = preferenceService.savePreference(preference);
        return ResponseEntity.ok(created);
    }
    
    @PutMapping("/{userId}/{eventType}")
    public ResponseEntity<NotificationPreference> updatePreference(
            @PathVariable Long userId,
            @PathVariable String eventType,
            @RequestBody NotificationPreference preference) {
        
        preference.setUserId(userId);
        preference.setEventType(eventType);
        NotificationPreference updated = preferenceService.savePreference(preference);
        return ResponseEntity.ok(updated);
    }
    
    @DeleteMapping("/{userId}/{eventType}")
    public ResponseEntity<Void> deletePreference(@PathVariable Long userId, @PathVariable String eventType) {
        preferenceService.deletePreference(userId, eventType);
        return ResponseEntity.noContent().build();
    }
}