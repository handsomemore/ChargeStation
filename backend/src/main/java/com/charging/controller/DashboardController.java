package com.charging.controller;

import com.charging.service.DashboardDataService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

/**
 * 可视化大屏数据接口
 */
@RestController
@RequestMapping("/api/dashboard")
@RequiredArgsConstructor
@CrossOrigin
public class DashboardController {

    private final DashboardDataService dashboardDataService;

    /**
     * 大屏概览统计数据
     */
    @GetMapping("/overview")
    public Map<String, Object> getOverview() {
        return dashboardDataService.getOverviewStats();
    }

    /**
     * 任务状态分布
     */
    @GetMapping("/task-status-distribution")
    public Map<String, Object> getTaskStatusDistribution() {
        return dashboardDataService.getTaskStatusDistribution();
    }

    /**
     * 故障等级分布
     */
    @GetMapping("/fault-level-distribution")
    public Map<String, Object> getFaultLevelDistribution() {
        return dashboardDataService.getFaultLevelDistribution();
    }

    /**
     * 站点任务排行（按站点统计待处理任务数）
     */
    @GetMapping("/station-task-ranking")
    public Map<String, Object> getStationTaskRanking() {
        return dashboardDataService.getStationTaskRanking();
    }

    /**
     * 近7天任务趋势
     */
    @GetMapping("/task-trend")
    public Map<String, Object> getTaskTrend() {
        return dashboardDataService.getTaskTrend();
    }
}
