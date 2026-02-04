package com.notification.platform.common.model;

import com.fasterxml.jackson.annotation.JsonProperty;

public class NotificationPreference {
    
    @JsonProperty("userId")
    private Long userId;
    
    @JsonProperty("eventType")
    private String eventType;
    
    @JsonProperty("emailEnabled")
    private boolean emailEnabled = true;
    
    @JsonProperty("smsEnabled")
    private boolean smsEnabled = false;
    
    @JsonProperty("pushEnabled")
    private boolean pushEnabled = true;
    
    @JsonProperty("quietHoursStart")
    private String quietHoursStart; // HH:mm format
    
    @JsonProperty("quietHoursEnd")
    private String quietHoursEnd; // HH:mm format
    
    @JsonProperty("timezone")
    private String timezone = "UTC";
    
    public NotificationPreference() {}
    
    public NotificationPreference(Long userId, String eventType) {
        this.userId = userId;
        this.eventType = eventType;
    }
    
    // Getters and setters
    public Long getUserId() { return userId; }
    public void setUserId(Long userId) { this.userId = userId; }
    
    public String getEventType() { return eventType; }
    public void setEventType(String eventType) { this.eventType = eventType; }
    
    public boolean isEmailEnabled() { return emailEnabled; }
    public void setEmailEnabled(boolean emailEnabled) { this.emailEnabled = emailEnabled; }
    
    public boolean isSmsEnabled() { return smsEnabled; }
    public void setSmsEnabled(boolean smsEnabled) { this.smsEnabled = smsEnabled; }
    
    public boolean isPushEnabled() { return pushEnabled; }
    public void setPushEnabled(boolean pushEnabled) { this.pushEnabled = pushEnabled; }
    
    public String getQuietHoursStart() { return quietHoursStart; }
    public void setQuietHoursStart(String quietHoursStart) { this.quietHoursStart = quietHoursStart; }
    
    public String getQuietHoursEnd() { return quietHoursEnd; }
    public void setQuietHoursEnd(String quietHoursEnd) { this.quietHoursEnd = quietHoursEnd; }
    
    public String getTimezone() { return timezone; }
    public void setTimezone(String timezone) { this.timezone = timezone; }
}