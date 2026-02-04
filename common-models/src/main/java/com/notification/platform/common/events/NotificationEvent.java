package com.notification.platform.common.events;

import com.fasterxml.jackson.annotation.JsonProperty;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;

import java.time.Instant;
import java.util.Map;

public class NotificationEvent {
    
    @NotBlank
    @JsonProperty("eventType")
    private String eventType;
    
    @NotNull
    @JsonProperty("userId")
    private Long userId;
    
    @JsonProperty("payload")
    private Map<String, Object> payload;
    
    @JsonProperty("timestamp")
    private Instant timestamp;
    
    @JsonProperty("eventId")
    private String eventId;
    
    @JsonProperty("source")
    private String source;
    
    public NotificationEvent() {
        this.timestamp = Instant.now();
    }
    
    public NotificationEvent(String eventType, Long userId, Map<String, Object> payload) {
        this();
        this.eventType = eventType;
        this.userId = userId;
        this.payload = payload;
    }
    
    // Getters and setters
    public String getEventType() { return eventType; }
    public void setEventType(String eventType) { this.eventType = eventType; }
    
    public Long getUserId() { return userId; }
    public void setUserId(Long userId) { this.userId = userId; }
    
    public Map<String, Object> getPayload() { return payload; }
    public void setPayload(Map<String, Object> payload) { this.payload = payload; }
    
    public Instant getTimestamp() { return timestamp; }
    public void setTimestamp(Instant timestamp) { this.timestamp = timestamp; }
    
    public String getEventId() { return eventId; }
    public void setEventId(String eventId) { this.eventId = eventId; }
    
    public String getSource() { return source; }
    public void setSource(String source) { this.source = source; }
}