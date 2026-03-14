package com.charging.controller;

import com.charging.dto.MaintenanceTaskDTO;
import com.charging.dto.PageResult;
import com.charging.service.MaintenanceTaskService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;


import java.util.List;

/**
 * 维修任务清单管理接口
 */
@RestController
@RequestMapping("/api/maintenance/tasks")
@RequiredArgsConstructor
@CrossOrigin
public class MaintenanceTaskController {

    private final MaintenanceTaskService maintenanceTaskService;

    /**
     * 分页查询维修任务列表（Redis 缓存）
     */
    @GetMapping
    public PageResult<MaintenanceTaskDTO> list(
            @RequestParam(defaultValue = "1") Integer page,
            @RequestParam(defaultValue = "10") Integer size,
            @RequestParam(required = false) String status,
            @RequestParam(required = false) String faultLevel) {
        String statusTrim = (status != null && !status.isEmpty()) ? status.trim() : null;
        Integer level = null;
        if (faultLevel != null && !faultLevel.isEmpty()) {
            try {
                level = Integer.parseInt(faultLevel.trim());
            } catch (NumberFormatException ignored) { }
        }
        return maintenanceTaskService.listTasks(page, size, statusTrim, level);
    }

    /**
     * 根据ID获取任务详情
     */
    @GetMapping("/{id}")
    public MaintenanceTaskDTO getById(@PathVariable Long id) {
        return maintenanceTaskService.getById(id);
    }

    /**
     * 新增维修任务
     */
    @PostMapping
    public MaintenanceTaskDTO create(@Valid @RequestBody MaintenanceTaskDTO dto) {
        return maintenanceTaskService.create(dto);
    }

    /**
     * 更新维修任务
     */
    @PutMapping("/{id}")
    public MaintenanceTaskDTO update(@PathVariable Long id, @Valid @RequestBody MaintenanceTaskDTO dto) {
        return maintenanceTaskService.update(id, dto);
    }

    /**
     * 删除维修任务
     */
    @DeleteMapping("/{id}")
    public void delete(@PathVariable Long id) {
        maintenanceTaskService.delete(id);
    }

    /**
     * 刷新任务列表缓存
     */
    @PostMapping("/cache/refresh")
    public void refreshCache() {
        maintenanceTaskService.refreshCache();
    }
}
