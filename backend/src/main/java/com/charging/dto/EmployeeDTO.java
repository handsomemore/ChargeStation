package com.charging.dto;

import lombok.Data;
import java.io.Serializable;

/**
 * 员工 DTO（含位置信息）
 */
@Data
public class EmployeeDTO implements Serializable {
    private Long id;
    private String name;
    private String skills;           // 技能，逗号分隔
    private Double latitude;
    private Double longitude;
    private Integer currentTaskCount;
}
