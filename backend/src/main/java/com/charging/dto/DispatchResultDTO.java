package com.charging.dto;

import lombok.Data;
import java.io.Serializable;

/**
 * 智能派单结果 DTO
 */
@Data
public class DispatchResultDTO implements Serializable {
    private Long employeeId;
    private String employeeName;
    private String skills;
    private Double score;            // 综合匹配得分
    private Double skillMatchScore;  // 技能匹配分
    private Double distanceScore;    // 距离分
    private Double distanceKm;       // 距离(公里)
    private Double timeDecayScore;   // 时间衰减分
    private Double faultLevelScore;  // 故障等级分
}
