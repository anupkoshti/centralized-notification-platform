package com.notification.platform.sms;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.kafka.annotation.EnableKafka;

@SpringBootApplication
@EnableKafka
public class SmsWorkerApplication {
    public static void main(String[] args) {
        SpringApplication.run(SmsWorkerApplication.class, args);
    }
}