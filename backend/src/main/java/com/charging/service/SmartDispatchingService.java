package com.charging.service;

import com.charging.dto.DispatchResultDTO;
import com.charging.dto.EmployeeDTO;
import com.charging.entity.Employee;
import com.charging.entity.MaintenanceTask;
import com.charging.mapper.EmployeeMapper;
import com.charging.mapper.MaintenanceTaskMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.cache.annotation.CacheEvict;
import org.springframework.cache.annotation.Cacheable;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.Duration;
import java.time.LocalDateTime;
import java.util.Comparator;
import java.util.List;
import java.util.stream.Collectors;

/**
 * 维修任务智能派单服务
 * 基于：故障等级、时间衰减因子、GPS距离、员工技能匹配
 */
@Service
@RequiredArgsConstructor
public class SmartDispatchingService {

    private final MaintenanceTaskMapper taskMapper;
    private final EmployeeMapper employeeMapper;

    @Cacheable(value = "employeeLocations", key = "#taskId")
    public List<DispatchResultDTO> getRecommendedEmployees(Long taskId) {
        MaintenanceTask task = taskMapper.selectById(taskId);
        if (task == null) return List.of();

        List<Employee> employees = employeeMapper.selectAllIdle();
        LocalDateTime now = LocalDateTime.now();
        LocalDateTime createTime = task.getCreateTime() != null ? task.getCreateTime() : now;

        return employees.stream()
                .map(emp -> calculateScore(emp, task, createTime, now))
                .sorted(Comparator.comparing(DispatchResultDTO::getScore).reversed())
                .collect(Collectors.toList());
    }

    private DispatchResultDTO calculateScore(Employee emp, MaintenanceTask task,
                                             LocalDateTime createTime, LocalDateTime now) {
        DispatchResultDTO dto = new DispatchResultDTO();
        dto.setEmployeeId(emp.getId());
        dto.setEmployeeName(emp.getName());
        dto.setSkills(emp.getSkills());

        // 1. 技能匹配分 (0-40分)
        double skillScore = calcSkillScore(emp.getSkills(), task.getFaultType());
        dto.setSkillMatchScore(skillScore);

        // 2. 距离分 (0-30分) - 越近越高
        double distance = calcDistance(
                task.getLatitude(), task.getLongitude(),
                emp.getLatitude(), emp.getLongitude()
        );
        double distanceScore = Math.max(0, 30 - distance * 2);
        dto.setDistanceKm(BigDecimal.valueOf(distance).setScale(2, RoundingMode.HALF_UP).doubleValue());
        dto.setDistanceScore(distanceScore);

        // 3. 时间衰减因子 (0-20分) - 任务越久越紧急
        long hours = Duration.between(createTime, now).toHours();
        double timeDecayScore = Math.min(20, hours * 2);
        dto.setTimeDecayScore(timeDecayScore);

        // 4. 故障等级加权 (0-10分)
        int level = task.getFaultLevel() != null ? task.getFaultLevel() : 1;
        double levelScore = level * 3.33;
        dto.setFaultLevelScore(levelScore);

        double total = skillScore + distanceScore + timeDecayScore + levelScore;
        dto.setScore(BigDecimal.valueOf(total).setScale(2, RoundingMode.HALF_UP).doubleValue());

        return dto;
    }

    private double calcSkillScore(String skills, String faultType) {
        if (skills == null || faultType == null) return 20;
        if (skills.contains(faultType)) return 40;
        return 15;
    }

    private double calcDistance(Double lat1, Double lng1, Double lat2, Double lng2) {
        if (lat1 == null || lng1 == null || lat2 == null || lng2 == null) return 999;
        double R = 6371;
        double dLat = Math.toRadians(lat2 - lat1);
        double dLng = Math.toRadians(lng2 - lng1);
        double a = Math.sin(dLat / 2) * Math.sin(dLat / 2) +
                Math.cos(Math.toRadians(lat1)) * Math.cos(Math.toRadians(lat2)) *
                        Math.sin(dLng / 2) * Math.sin(dLng / 2);
        double c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
        return R * c;
    }

    /** 对外接口：推荐员工列表 */
    public List<DispatchResultDTO> recommendEmployees(Long taskId) {
        return getRecommendedEmployees(taskId);
    }

    /** 执行派单 */
    @CacheEvict(value = "taskList", allEntries = true)
    public void assignTask(Long taskId, Long employeeId) {
        Employee emp = employeeMapper.selectById(employeeId);
        if (emp == null) return;
        taskMapper.updateAssign(taskId, employeeId, emp.getName());
    }
}
