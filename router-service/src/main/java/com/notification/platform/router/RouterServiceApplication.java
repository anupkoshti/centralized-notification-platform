package com.notification.platform.router;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.kafka.annotation.EnableKafka;
import org.springframework.kafka.annotation.EnableKafkaStreams;

@SpringBootApplication
@EnableKafka
public class RouterServiceApplication {
    
    public static void main(String[] args) {
        SpringApplication.run(RouterServiceApplication.class, args);
    }
}