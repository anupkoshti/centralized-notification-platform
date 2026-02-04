package com.notification.platform.preferences.repository;

import com.notification.platform.preferences.entity.UserPreference;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface UserPreferenceRepository extends JpaRepository<UserPreference, Long> {
    
    Optional<UserPreference> findByUserIdAndEventType(Long userId, String eventType);
    
    List<UserPreference> findByUserId(Long userId);
    
    List<UserPreference> findByEventType(String eventType);
}