package com.charging.entity;

import lombok.Data;

import java.io.Serializable;

/**
 * 维修人员实体
 */
@Data
public class Employee implements Serializable {
    private Long id;
    private String name;
    private String skills;           // 技能，逗号分隔 如 "电气维修,机械维修"
    private Double longitude;        // 当前经度
    private Double latitude;         // 当前纬度
    private String status;           // 状态：空闲/忙碌
}
