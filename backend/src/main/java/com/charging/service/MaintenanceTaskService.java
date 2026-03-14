package com.charging.service;

import com.charging.dto.MaintenanceTaskDTO;
import com.charging.dto.PageResult;
import com.charging.entity.MaintenanceTask;
import com.charging.mapper.MaintenanceTaskMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.cache.annotation.CacheEvict;
import org.springframework.cache.annotation.Cacheable;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.stream.Collectors;

/**
 * 维修任务服务 - 使用 Redis 缓存任务列表
 */
@Service
@RequiredArgsConstructor
public class MaintenanceTaskService {

    private final MaintenanceTaskMapper taskMapper;

    @Cacheable(value = "taskList", key = "#page + '-' + #size + '-' + #status + '-' + #faultLevel")
    public PageResult<MaintenanceTaskDTO> listTasks(int page, int size, String status, Integer faultLevel) {
        int offset = (page - 1) * size;
        List<MaintenanceTask> tasks = taskMapper.selectByCondition(status, faultLevel, offset, size);
        long total = taskMapper.countByCondition(status, faultLevel);

        List<MaintenanceTaskDTO> list = tasks.stream()
                .map(this::toDTO)
                .collect(Collectors.toList());

        return new PageResult<>(list, total, page, size);
    }

    @CacheEvict(value = "taskList", allEntries = true)
    public MaintenanceTaskDTO create(MaintenanceTaskDTO dto) {
        MaintenanceTask task = toEntity(dto);
        task.setTaskNo("MT" + System.currentTimeMillis());
        task.setStatus("PENDING");
        taskMapper.insert(task);
        return toDTO(task);
    }

    @CacheEvict(value = "taskList", allEntries = true)
    public MaintenanceTaskDTO update(Long id, MaintenanceTaskDTO dto) {
        MaintenanceTask task = taskMapper.selectById(id);
        if (task == null) return null;
        task.setStationId(dto.getStationId());
        task.setStationName(dto.getStationName());
        task.setFaultType(dto.getFaultType());
        task.setFaultLevel(dto.getFaultLevel());
        task.setFaultDesc(dto.getFaultDesc());
        task.setStatus(dto.getStatus());
        task.setLongitude(dto.getLongitude());
        task.setLatitude(dto.getLatitude());
        taskMapper.update(task);
        return toDTO(task);
    }

    @CacheEvict(value = "taskList", allEntries = true)
    public void delete(Long id) {
        taskMapper.deleteById(id);
    }

    public MaintenanceTaskDTO getById(Long id) {
        MaintenanceTask task = taskMapper.selectById(id);
        return task == null ? null : toDTO(task);
    }

    @CacheEvict(value = "taskList", allEntries = true)
    public void refreshCache() {
        // 清除缓存，下次查询时重新加载
    }

    private MaintenanceTaskDTO toDTO(MaintenanceTask t) {
        MaintenanceTaskDTO dto = new MaintenanceTaskDTO();
        dto.setId(t.getId());
        dto.setTaskNo(t.getTaskNo());
        dto.setStationId(t.getStationId());
        dto.setStationName(t.getStationName());
        dto.setFaultType(t.getFaultType());
        dto.setFaultLevel(t.getFaultLevel());
        dto.setFaultDesc(t.getFaultDesc());
        dto.setLongitude(t.getLongitude());
        dto.setLatitude(t.getLatitude());
        dto.setStatus(t.getStatus());
        dto.setAssigneeId(t.getAssigneeId());
        dto.setAssigneeName(t.getAssigneeName());
        dto.setCreateTime(t.getCreateTime());
        return dto;
    }

    private MaintenanceTask toEntity(MaintenanceTaskDTO dto) {
        MaintenanceTask t = new MaintenanceTask();
        t.setStationId(dto.getStationId());
        t.setStationName(dto.getStationName());
        t.setFaultType(dto.getFaultType());
        t.setFaultLevel(dto.getFaultLevel() != null ? dto.getFaultLevel() : 1);
        t.setFaultDesc(dto.getFaultDesc());
        t.setLongitude(dto.getLongitude());
        t.setLatitude(dto.getLatitude());
        return t;
    }
}
