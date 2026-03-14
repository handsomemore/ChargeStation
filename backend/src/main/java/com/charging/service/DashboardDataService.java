package com.charging.service;

import com.charging.mapper.MaintenanceTaskMapper;
import com.charging.mapper.EmployeeMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * 可视化大屏数据接口服务
 */
@Service
@RequiredArgsConstructor
public class DashboardDataService {

    private final MaintenanceTaskMapper taskMapper;
    private final EmployeeMapper employeeMapper;

    public Map<String, Object> getOverviewStats() {
        Map<String, Object> result = new HashMap<>();
        result.put("totalTasks", taskMapper.countByCondition(null, null));
        result.put("pendingTasks", taskMapper.countByCondition("PENDING", null));
        result.put("processingTasks", taskMapper.countByCondition("PROCESSING", null));
        result.put("completedTasks", taskMapper.countByCondition("COMPLETED", null));
        result.put("idleEmployees", employeeMapper.countByStatus("IDLE"));
        result.put("busyEmployees", employeeMapper.countByStatus("BUSY"));
        return result;
    }

    public Map<String, Object> getTaskStatusDistribution() {
        Map<String, Object> result = new HashMap<>();
        result.put("data", taskMapper.countGroupByStatus());
        return result;
    }

    public Map<String, Object> getFaultLevelDistribution() {
        Map<String, Object> result = new HashMap<>();
        result.put("data", taskMapper.countGroupByFaultLevel());
        return result;
    }

    public Map<String, Object> getStationTaskRanking() {
        Map<String, Object> result = new HashMap<>();
        result.put("data", taskMapper.selectStationTaskRanking());
        return result;
    }

    public Map<String, Object> getTaskTrend() {
        Map<String, Object> result = new HashMap<>();
        result.put("data", taskMapper.selectTaskTrend());
        return result;
    }
}
