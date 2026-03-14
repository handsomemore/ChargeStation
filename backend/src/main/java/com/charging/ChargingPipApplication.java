package com.charging;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.cache.annotation.EnableCaching;

@SpringBootApplication
@EnableCaching
public class ChargingPipApplication {

    public static void main(String[] args) {
        SpringApplication.run(ChargingPipApplication.class, args);
    }
}
