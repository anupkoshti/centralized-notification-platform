package com.notification.platform.common.events;

import com.fasterxml.jackson.annotation.JsonProperty;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;

import java.time.Instant;
import java.util.Map;

public class ChannelNotification {
    
    @NotNull
    @JsonProperty("userId")
    private Long userId;
    
    @NotBlank
    @JsonProperty("channel")
    private String channel; // EMAIL, SMS, PUSH
    
    @NotBlank
    @JsonProperty("recipient")
    private String recipient; // email address, phone number, device token
    
    @NotBlank
    @JsonProperty("subject")
    private String subject;
    
    @NotBlank
    @JsonProperty("content")
    private String content;
    
    @JsonProperty("metadata")
    private Map<String, Object> metadata;
    
    @JsonProperty("timestamp")
    private Instant timestamp;
    
    @JsonProperty("eventId")
    private String eventId;
    
    @JsonProperty("priority")
    private String priority = "NORMAL"; // HIGH, NORMAL, LOW
    
    public ChannelNotification() {
        this.timestamp = Instant.now();
    }
    
    public ChannelNotification(Long userId, String channel, String recipient, 
                              String subject, String content) {
        this();
        this.userId = userId;
        this.channel = channel;
        this.recipient = recipient;
        this.subject = subject;
        this.content = content;
    }
    
    // Getters and setters
    public Long getUserId() { return userId; }
    public void setUserId(Long userId) { this.userId = userId; }
    
    public String getChannel() { return channel; }
    public void setChannel(String channel) { this.channel = channel; }
    
    public String getRecipient() { return recipient; }
    public void setRecipient(String recipient) { this.recipient = recipient; }
    
    public String getSubject() { return subject; }
    public void setSubject(String subject) { this.subject = subject; }
    
    public String getContent() { return content; }
    public void setContent(String content) { this.content = content; }
    
    public Map<String, Object> getMetadata() { return metadata; }
    public void setMetadata(Map<String, Object> metadata) { this.metadata = metadata; }
    
    public Instant getTimestamp() { return timestamp; }
    public void setTimestamp(Instant timestamp) { this.timestamp = timestamp; }
    
    public String getEventId() { return eventId; }
    public void setEventId(String eventId) { this.eventId = eventId; }
    
    public String getPriority() { return priority; }
    public void setPriority(String priority) { this.priority = priority; }
}