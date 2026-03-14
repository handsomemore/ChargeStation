package com.charging.dto;

import lombok.Data;
import java.io.Serializable;
import java.time.LocalDateTime;

/**
 * 维修任务 DTO
 */
@Data
public class MaintenanceTaskDTO implements Serializable {
    private Long id;
    private String taskNo;
    private String stationId;
    private String stationName;
    private String faultType;
    private Integer faultLevel;      // 故障等级 1-5
    private String faultDesc;
    private Double latitude;
    private Double longitude;
    private String status;           // PENDING/DISPATCHED/PROCESSING/COMPLETED
    private Long assigneeId;
    private String assigneeName;
    private LocalDateTime createTime;
}
