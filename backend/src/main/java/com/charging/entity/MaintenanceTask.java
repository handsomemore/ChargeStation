package com.charging.entity;

import lombok.Data;

import java.io.Serializable;
import java.time.LocalDateTime;

/**
 * 维修任务实体
 */
@Data
public class MaintenanceTask implements Serializable {
    private Long id;
    private String taskNo;           // 任务编号
    private String stationId;        // 充电站ID
    private String stationName;       // 充电站名称
    private String pileId;           // 充电桩ID
    private String faultType;        // 故障类型
    private Integer faultLevel;      // 故障等级 1-5，5最高
    private String faultDesc;        // 故障描述
    private String status;           // 状态：待派单/已派单/维修中/已完成
    private Long assigneeId;         // 派单人员ID
    private String assigneeName;     // 派单人员姓名
    private Double longitude;        // 经度
    private Double latitude;        // 纬度
    private LocalDateTime createTime;
}
